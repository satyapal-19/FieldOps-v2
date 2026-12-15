# python index.py: rewrites ../index.html and the cover thumbnails in ../web/covers (needs PyMuPDF)
import glob,os,pymupdf
root=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..');os.makedirs(root+'/web/covers',exist_ok=True);cards=''
for f in sorted(glob.glob(root+'/FieldOps_Brochure_*.pdf')):
    n=os.path.basename(f)[:-4];d=pymupdf.open(f);d[0].get_pixmap(dpi=70).save(root+'/web/covers/'+n+'.png')
    cards+=f'<article><a href="{n}.pdf"><img src="web/covers/{n}.png" alt=""></a><h2>{n[21:].replace("_"," ")}</h2><p>{len(d)} pages <a href="{n}.pdf">PDF</a> <a href="web/{n}.html">Web page</a></p></article>'
NAMES={'00':('Master','मुख्य'),'01':('Field worker','कर्मचारी'),'02':('Inspector','निरीक्षक'),'03':('Ward inspector','प्रभाग निरीक्षक'),'04':('Office staff','कार्यालयीन कर्मचारी'),'05':('Administrator','प्रशासक'),'06':('Citizen','नागरिक')}
rows=''
for n,(en,mr) in NAMES.items():
    cell=lambda l:' '.join(f'<a href="Guides/{l}/{os.path.basename(f)}">{f[-4:].strip(".").upper().replace("DOCX","Word").replace("OCX","Word")}</a>' for f in sorted(glob.glob(f'{root}/Guides/{l}/FieldOps_Guide_{n}_*'),reverse=True) if f.endswith(('.pdf','.docx')) and '~$' not in f)
    rows+=f'<tr><th>{en} <span>{mr}</span></th><td>{cell("English")}</td><td>{cell("Marathi")}</td></tr>'
guides='<h1 class="g">Guides</h1><table><tr><td></td><td>English</td><td>मराठी</td></tr>'+rows+'</table>'
open(root+'/index.html','w',encoding='utf8').write('''<!DOCTYPE html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>FieldOps product documentation</title><style>
body{margin:0;padding:40px clamp(16px,5vw,72px) 64px;background:#EAF0FA;color:#16213A;font:16px/1.4 "Segoe UI",sans-serif}h1,h2{font-family:Bahnschrift,"Segoe UI",sans-serif}h1{font-size:40px;margin:0 0 28px}
main{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:32px 28px}img{width:100%;display:block;border-radius:10px;box-shadow:0 8px 24px rgba(20,40,77,.22)}h2{font-size:21px;margin:14px 0 2px}p{margin:0;color:#5C6880}p a{color:#2B62C4;margin-left:12px;font-weight:600}.g{margin-top:56px}table{border-collapse:collapse;background:#fff;border-radius:10px;width:100%;max-width:820px}td,th{text-align:left;padding:12px 18px;border-top:1px solid #DDE3EC}tr:first-child td{border:0;color:#5C6880}th span{font-weight:400;color:#5C6880;margin-left:8px}td a{color:#2B62C4;font-weight:600;margin-right:14px}</style><h1>Brochures</h1><main>'''+cards+'</main>'+guides+'</html>')
