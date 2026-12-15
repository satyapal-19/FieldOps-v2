# python build.py [filter]  -> ../../Guides/<Language>/*.docx and *.pdf
# Needs python-docx, PyMuPDF, Node, Chrome or Edge, and Microsoft Word (for the PDFs). Build the brochures first.
import copy, json, os, re, subprocess, sys
import pymupdf
from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Mm, Pt, RGBColor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from content import G
from errors import FIX, PHONE

ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
IMG = os.path.join(HERE, 'img')
os.makedirs(IMG, exist_ok=True)
MSG = json.load(open(os.path.join(ROOT, '..', 'openapi', 'error-messages.json'), encoding='utf8'))['messages']
MSG = {**{k: (v['en'], v['mr']) for k, v in MSG.items()}, **PHONE}
assert set(MSG) == set(FIX), set(MSG) ^ set(FIX)
W = 174  # text width in mm
WHO = {'you': ('You', 'तुम्ही'), 'senior': ('Your senior', 'वरिष्ठ'), 'admin': ('Administrator', 'प्रशासक'), 'it': ('IT', 'IT')}
DIG = str.maketrans('0123456789', '०१२३४५६७८९')


class Guide:
    def __init__(self, g, L):
        self.g, self.L = g, L
        self.font = 'Segoe UI' if L == 0 else 'Nirmala UI'
        self.size = 10.5 if L == 0 else 11
        d = self.d = Document()
        s = d.sections[0]
        s.page_width, s.page_height = Mm(210), Mm(297)
        s.left_margin = s.right_margin = Mm(18)
        s.top_margin, s.bottom_margin = Mm(20), Mm(18)
        s.header_distance = s.footer_distance = Mm(9)
        s.different_first_page_header_footer = True
        self.width = W
        self.style('Normal', self.size, None, False, 0, 5, 1.12)
        self.style('Heading 1', 18, g['acc'], True, 18, 6)
        self.style('Heading 2', 13, '16213A', True, 12, 4)
        for n in ('List Number', 'List Bullet'):
            self.style(n, self.size, None, False, 0, 4, 1.12)
        for n in ('TOC 1', 'TOC 2'):
            try:
                self.style(n, self.size, None, False, 0, 3)
            except KeyError:
                st = d.styles.add_style(n, 1); st.base_style = d.styles['Normal']
                self.style(n, self.size, None, False, 0, 3)
        d.core_properties.title = 'FieldOps SMKMC: ' + self.t(g['t'])
        d.core_properties.author = 'FieldOps SMKMC'
        d.core_properties.language = ('en-IN', 'mr-IN')[L]

    def style(self, name, size, color, bold, before, after, line=None):
        st = self.d.styles[name]
        st.font.size, st.font.bold = Pt(size), bold
        if color: st.font.color.rgb = RGBColor.from_string(color)
        rpr = st.element.get_or_add_rPr()
        f = rpr.find(qn('w:rFonts'))
        if f is None: f = OxmlElement('w:rFonts'); rpr.insert(0, f)
        for a in list(f.attrib): del f.attrib[a]
        for a in ('ascii', 'hAnsi', 'cs', 'eastAsia'): f.set(qn('w:' + a), self.font)
        for tag, v in (('w:szCs', str(int(size * 2))),) + ((('w:bCs', '1'),) if bold else ()):
            e = rpr.find(qn(tag))
            if e is None: e = OxmlElement(tag); rpr.append(e)
            e.set(qn('w:val'), v)
        lang = rpr.find(qn('w:lang'))
        if lang is None: lang = OxmlElement('w:lang'); rpr.append(lang)
        lang.set(qn('w:val'), 'en-IN'); lang.set(qn('w:bidi'), 'mr-IN')
        pf = st.paragraph_format
        pf.space_before, pf.space_after = Pt(before), Pt(after)
        if line: pf.line_spacing = line
        if name.startswith('Heading'): pf.keep_with_next = True

    def t(self, pair):
        s = pair[self.L]
        if self.L:  # Devanagari digits, except in codes and Latin terms
            s = s.replace('अॅ', 'अ‍ॅ')
            s = re.sub(r'(?<![A-Za-z0-9\-])\d[\d:.]*(?![A-Za-z0-9])', lambda m: m[0] if re.match(r' (MB|kB)', s[m.end():]) or s[:m.start()].endswith('WGS ') else m[0].translate(DIG), s)
        return s

    def run(self, p, text, **k):
        for i, part in enumerate(re.split(r'\*\*', text)):
            if not part: continue
            r = p.add_run(part)
            b = k.get('bold') or i % 2 == 1
            if b: self.cs(r, 'w:bCs', '1'); r.bold = True
            if k.get('size'): r.font.size = Pt(k['size']); self.cs(r, 'w:szCs', str(int(k['size'] * 2)))
            if k.get('color'): r.font.color.rgb = RGBColor.from_string(k['color'])
            if k.get('mono'):
                r.font.name = 'Consolas'
            if self.L:
                # Word must treat Marathi as complex script, or it picks the wrong size and weight.
                if re.search('[ऀ-ॿ]', part): self.cs(r, 'w:cs', '1')
        return p

    @staticmethod
    def cs(r, tag, v):
        rpr = r._r.get_or_add_rPr()
        e = OxmlElement(tag); e.set(qn('w:val'), v)
        order = ['w:rStyle', 'w:rFonts', 'w:b', 'w:bCs', 'w:color', 'w:sz', 'w:szCs', 'w:cs', 'w:lang']
        rpr.append(e)
        rpr[:] = sorted(rpr, key=lambda x: next((i for i, o in enumerate(order) if qn(o) == x.tag), 9))

    def shade(self, cell, hexa):
        e = OxmlElement('w:shd'); e.set(qn('w:val'), 'clear'); e.set(qn('w:color'), 'auto'); e.set(qn('w:fill'), hexa)
        cell._tc.get_or_add_tcPr().append(e)

    def table(self, cols, rows, border='D5DBE6', pad=(60, 110)):
        tb = self.d.add_table(rows=rows, cols=len(cols))
        tb.alignment, tb.autofit = WD_TABLE_ALIGNMENT.LEFT, False
        pr = tb._tbl.tblPr
        b = OxmlElement('w:tblBorders')
        for side in ('top', 'bottom', 'insideH'):
            e = OxmlElement('w:' + side)
            for a, v in (('val', 'single' if border else 'nil'), ('sz', '4'), ('space', '0'), ('color', border or 'auto')): e.set(qn('w:' + a), v)
            b.append(e)
        ind = OxmlElement('w:tblInd'); ind.set(qn('w:w'), str(pad[1])); ind.set(qn('w:type'), 'dxa')
        lay = pr.find(qn('w:tblLayout'))
        for e in (ind, b): lay.addprevious(e)
        m = OxmlElement('w:tblCellMar')
        for side, v in (('top', pad[0]), ('left', pad[1]), ('bottom', pad[0]), ('right', pad[1])):
            e = OxmlElement('w:' + side); e.set(qn('w:w'), str(v)); e.set(qn('w:type'), 'dxa'); m.append(e)
        lay.addnext(m)
        tot = sum(cols)
        for i, c in enumerate(cols):
            w = Mm(W * c / tot)
            tb.columns[i].width = w
            for r in tb.rows: r.cells[i].width = w
        for r in tb.rows:
            e = OxmlElement('w:cantSplit'); r._tr.get_or_add_trPr().append(e)
        return tb

    def cell(self, c, text, **k):
        p = c.paragraphs[0] if not k.pop('more', False) else c.add_paragraph()
        p.paragraph_format.space_after = Pt(k.pop('after', 0))
        self.run(p, text, **k)
        return p

    def head_row(self, tb, heads):
        for c, h in zip(tb.rows[0].cells, heads):
            self.shade(c, self.g['acc'])
            p = self.cell(c, self.t(h), bold=True, color='FFFFFF'); p.paragraph_format.keep_with_next = True
        e = OxmlElement('w:tblHeader'); tb.rows[0]._tr.get_or_add_trPr().append(e)

    @staticmethod
    def hold(tb, all_rows=False):
        # No header or single row left alone at a page edge.
        rows = tb.rows[:-1] if all_rows or len(tb.rows) < 4 else [tb.rows[0], tb.rows[1], tb.rows[-2]]
        for r in rows:
            for c in r.cells:
                for p in c.paragraphs: p.paragraph_format.keep_with_next = True

    def gap(self, pt=4):
        p = self.d.add_paragraph(); p.paragraph_format.space_after = Pt(0); p.paragraph_format.line_spacing = Pt(pt)

    def field(self, p, code):
        for kind in ('begin', None, 'separate', 'text', 'end'):
            r = p.add_run()
            if kind is None:
                e = OxmlElement('w:instrText'); e.set(qn('xml:space'), 'preserve'); e.text = code
            elif kind == 'text':
                r.text = ' '; continue
            else:
                e = OxmlElement('w:fldChar'); e.set(qn('w:fldCharType'), kind)
            r._r.append(e)

    def picture(self, path, width, after=2, keep=False):
        p = self.d.add_paragraph(); p.paragraph_format.space_after = Pt(after); p.paragraph_format.keep_with_next = keep
        p.add_run().add_picture(path, width=Mm(width))

    def build(self):
        g, d, L = self.g, self.d, self.L
        self.picture(page_image(g['n'], 1, L), W, 10)
        p = d.add_paragraph(); self.run(p, self.t(g['t']), bold=True, size=30, color=g['acc']); p.paragraph_format.space_after = Pt(2)
        p = d.add_paragraph(); self.run(p, self.t(g['s']), size=14, color='5C6880'); p.paragraph_format.space_after = Pt(12)
        hf = d.sections[0]
        hp = hf.header.paragraphs[0]; self.run(hp, 'FieldOps SMKMC', size=9, bold=True, color='5C6880'); self.run(hp, '   ' + self.t(g['t']), size=9, color='5C6880')
        fp = hf.footer.paragraphs[0]; fp.alignment = WD_ALIGN_PARAGRAPH.RIGHT; self.field(fp, 'PAGE')
        for b, nxt in zip(g['b'], g['b'][1:] + [('',)]):
            getattr(self, 'b_' + b[0])(*b[1:])
            if b[0] == 'p' and nxt[0] in ('tbl', 'img', 'ul'): d.paragraphs[-1].paragraph_format.keep_with_next = True
            if b[0] == 'key' and g.get('toc'):
                p = d.add_paragraph(); p.add_run().add_break(WD_BREAK.PAGE)
                self.run(p, self.t(('Contents', 'अनुक्रमणिका')), bold=True, size=18, color=g['acc'])
                self.field(d.add_paragraph(), 'TOC \\o "1-2" \\h \\z \\u')
        lang = ('English', 'Marathi')[L]
        out = os.path.join(ROOT, 'Guides', lang); os.makedirs(out, exist_ok=True)
        path = os.path.join(out, f"FieldOps_Guide_{g['n']}_{g['key']}_{lang}.docx")
        d.save(path)
        return path

    def b_h1(self, x):
        self.run(self.d.add_heading(level=1), self.t(x))

    def b_sub(self, x):
        self.run(self.d.add_heading(level=2), self.t(x))

    def b_p(self, x):
        self.run(self.d.add_paragraph(), self.t(x))

    def b_ul(self, xs):
        for x in xs: self.run(self.d.add_paragraph(style='List Bullet'), self.t(x))

    def b_ol(self, xs):
        # Own numbering per list, so each one starts at 1.
        num = self.d.part.numbering_part.numbering_definitions._numbering
        base = self.d.styles['List Number'].element.pPr.numPr.numId.val
        abst = next(n for n in num.num_lst if n.numId == base).abstractNumId.val
        # A full copy of the definition: lists sharing one can restart after a page break in Word's PDF export.
        src = next(a for a in num.findall(qn('w:abstractNum')) if a.get(qn('w:abstractNumId')) == str(abst))
        new = copy.deepcopy(src); nid = max(int(a.get(qn('w:abstractNumId'))) for a in num.findall(qn('w:abstractNum'))) + 1
        new.set(qn('w:abstractNumId'), str(nid))
        for tag, size in (('w:nsid', 8), ('w:tmpl', 8)):
            e = new.find(qn(tag))
            if e is not None: e.set(qn('w:val'), f'{0x1A2B0000 + nid * 257:0{size}X}')
        for e in new.iter(qn('w:pStyle')): e.getparent().remove(e)
        src.addnext(new)
        n = num.add_num(nid)
        for x in xs:
            p = self.d.add_paragraph(style='List Number')
            pr = p._p.get_or_add_pPr().get_or_add_numPr(); pr.get_or_add_ilvl().val = 0; pr.get_or_add_numId().val = n.numId
            self.run(p, self.t(x))

    def b_key(self, xs):
        tb = self.table([1], 1, border=None, pad=(150, 200)); c = tb.rows[0].cells[0]; self.shade(c, self.g['tint'])
        self.cell(c, self.t(('Key points', 'महत्त्वाचे मुद्दे')), bold=True, size=14, color=self.g['acc'], after=4)
        for x in xs:
            p = c.add_paragraph(style='List Bullet'); p.paragraph_format.space_after = Pt(3); self.run(p, self.t(x))
        self.gap()

    def b_note(self, x):
        self.gap()
        tb = self.table([1], 1, border=None, pad=(100, 160)); c = tb.rows[0].cells[0]; self.shade(c, 'FFF4DC')
        p = self.cell(c, self.t(('Important: ', 'महत्त्वाचे: ')), bold=True, color='8A5200'); self.run(p, self.t(x))
        self.gap()

    def b_tbl(self, cols, heads, rows):
        tb = self.table(cols, len(rows) + 1); self.head_row(tb, heads)
        for r, row in zip(tb.rows[1:], rows):
            for i, (c, x) in enumerate(zip(r.cells, row)): self.cell(c, self.t(x), bold=i == 0)
        self.hold(tb)
        self.gap(8)

    def b_err(self, codes):
        tb = self.table([40, 60], len(codes) + 1); self.head_row(tb, [('Message on the screen', 'स्क्रीनवरील संदेश'), ('What to do', 'काय करावे')])
        for r, code in zip(tb.rows[1:], codes):
            self.cell(r.cells[0], MSG[code][self.L], bold=True); self.cell(r.cells[1], self.t(FIX[code][1:]))
        self.hold(tb)
        self.gap(8)

    def b_errfull(self, codes):
        tb = self.table([38, 46, 16], len(codes) + 1); self.head_row(tb, [('Message on the screen', 'स्क्रीनवरील संदेश'), ('What to do', 'काय करावे'), ('Who', 'कोण')])
        for r, code in zip(tb.rows[1:], codes):
            self.cell(r.cells[0], MSG[code][self.L], bold=True)
            self.cell(r.cells[0], code, more=True, size=7.5, color='5C6880', mono=True)
            self.cell(r.cells[1], self.t(FIX[code][1:])); self.cell(r.cells[2], self.t(WHO[FIX[code][0]]))
        self.hold(tb)
        self.gap(8)

    def b_fig(self, n, pg, cap):
        self.picture(page_image(n, pg, self.L), W, 2, keep=True)
        p = self.d.add_paragraph(); self.run(p, self.t(cap), size=9.5, color='5C6880'); p.paragraph_format.space_after = Pt(10)

    def b_img(self, name):
        self.picture(os.path.join(IMG, f'{name}-{("en", "mr")[self.L]}.png'), W, 8)

    def b_contact(self):
        rows = [(('Ward office or supervisor', 'प्रभाग कार्यालय किंवा वरिष्ठ'), ''), (('IT help desk', 'IT मदत कक्ष'), '')]
        if self.g['key'] == 'Citizen': rows = [(('Ward office', 'प्रभाग कार्यालय'), ''), (('Website address', 'वेबसाइटचा पत्ता'), '')]
        self.b_sub(('Contacts (fill in before printing)', 'संपर्क (छापण्यापूर्वी भरा)'))
        tb = self.table([40, 60], len(rows))
        for r, (a, _) in zip(tb.rows, rows): self.cell(r.cells[0], self.t(a), bold=True, after=10)
        self.hold(tb, True)
        self.gap()


def page_image(n, pg, L):
    """A brochure page as a picture, without its footer line."""
    mr = os.path.join(IMG, f'mr-{n}.pdf')
    use_mr = L == 1 and os.path.exists(mr)
    out = os.path.join(IMG, f'brochure-{n}-{pg}{"-mr" if use_mr else ""}.jpg')
    src = next(os.path.join(ROOT, f) for f in os.listdir(ROOT) if f.startswith(f'FieldOps_Brochure_{n}_') and f.endswith('.pdf'))
    if use_mr: src = mr
    if not os.path.exists(out) or os.path.getmtime(out) < os.path.getmtime(src):
        p = pymupdf.open(src)[pg - 1]; r = p.rect
        if pg > 1: r = pymupdf.Rect(0, 0, r.width, r.height * 0.925)
        else: r = pymupdf.Rect(0, r.height * 0.02, r.width, r.height * 0.97)
        p.get_pixmap(dpi=170, clip=r).save(out, jpg_quality=88)
    return out


if __name__ == '__main__':
    want = sys.argv[1] if len(sys.argv) > 1 else ''
    for js in ('diagrams.js', 'mr-figures.js'): subprocess.run(['node', os.path.join(HERE, js)], check=True)
    files = [Guide(g, L).build() for g in G if want in g['n'] + g['key'] for L in (0, 1)]
    subprocess.run(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', os.path.join(HERE, 'to-pdf.ps1'), *files], check=True)
    for f in files: print(os.path.basename(f), len(pymupdf.open(f[:-5] + '.pdf')), 'pages')
