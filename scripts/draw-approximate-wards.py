#!/usr/bin/env python3
"""Draws the approximate SMKMC prabhags used until the official boundaries arrive.

NOT official limits. The outline was traced by eye on our OpenStreetMap tile pack: the Krishna river
on the west and south (Sangliwadi lies across it), leaving out the neighbouring villages of
Madhavnagar, Ankali, Haripur and Tanang. Inside it, each ward is the land nearest to one known
locality, so wards share their edges exactly, with no gaps and no overlaps. 20 is the number of
prabhags in SMKMC's 2025 ward notification; which localities form one is our guess.

    python scripts/draw-approximate-wards.py            # rewrites backend/src/database/seed/smkmc-wards-data.ts
    python scripts/draw-approximate-wards.py --map x.png  # also draws them over the tile pack

Real boundaries replace these on the Wards and offices page (Load boundaries from GeoJSON).
"""
import argparse
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'backend' / 'src' / 'database' / 'seed' / 'smkmc-wards-data.ts'

# lng, lat; clockwise from the river bank north of Sangli.
OUTLINE = [
    (74.5530, 16.8780), (74.5640, 16.8805), (74.5760, 16.8800), (74.5830, 16.8845), (74.5920, 16.8850),
    (74.6000, 16.8870), (74.6110, 16.8895), (74.6220, 16.8930), (74.6330, 16.8925), (74.6410, 16.8885),
    (74.6480, 16.8830), (74.6500, 16.8730), (74.6530, 16.8680), (74.6620, 16.8675), (74.6720, 16.8645),
    (74.6790, 16.8560), (74.6850, 16.8460), (74.6860, 16.8370), (74.6810, 16.8260), (74.6740, 16.8130),
    (74.6650, 16.8030), (74.6550, 16.7970), (74.6440, 16.7930), (74.6340, 16.7900), (74.6270, 16.7930),
    (74.6200, 16.7980), (74.6170, 16.8060), (74.6080, 16.8135), (74.5950, 16.8180), (74.5820, 16.8225),
    (74.5680, 16.8240), (74.5530, 16.8275), (74.5470, 16.8345), (74.5430, 16.8420), (74.5420, 16.8495),
    (74.5350, 16.8560), (74.5300, 16.8590), (74.5310, 16.8660), (74.5400, 16.8720), (74.5500, 16.8730),
]

# Locality, Marathi, zone, lng, lat. Wards are numbered in this order.
PLACES = [
    ('Sangliwadi', 'सांगलीवाडी', 'SANGLI', 74.5440, 16.8620),
    ('Gaonbhag', 'गावभाग', 'SANGLI', 74.5640, 16.8560),
    ('Khanbhag', 'खणभाग', 'SANGLI', 74.5770, 16.8565),
    ('Sangli North', 'सांगली उत्तर', 'SANGLI', 74.5670, 16.8710),
    ('Industrial Estate', 'औद्योगिक वसाहत', 'SANGLI', 74.5860, 16.8740),
    ('Sanjaynagar', 'संजयनगर', 'SANGLI', 74.6000, 16.8735),
    ('Vishrambag', 'विश्रामबाग', 'SANGLI', 74.5950, 16.8520),
    ('Shamraonagar', 'शामरावनगर', 'SANGLI', 74.5800, 16.8390),
    ('Kolhapur Road', 'कोल्हापूर रोड', 'SANGLI', 74.5610, 16.8390),
    ('Kupwad', 'कुपवाड', 'KUPWAD', 74.6170, 16.8720),
    ('Kupwad North', 'कुपवाड उत्तर', 'KUPWAD', 74.6240, 16.8850),
    ('Kupwad MIDC', 'कुपवाड एमआयडीसी', 'KUPWAD', 74.6380, 16.8740),
    ('Kupwad South', 'कुपवाड दक्षिण', 'KUPWAD', 74.6140, 16.8560),
    ('Miraj MIDC', 'मिरज एमआयडीसी', 'MIRAJ', 74.6360, 16.8530),
    ('Wanlesswadi', 'वानलेसवाडी', 'MIRAJ', 74.6110, 16.8360),
    ('Miraj Station', 'मिरज स्टेशन', 'MIRAJ', 74.6330, 16.8220),
    ('Miraj Town', 'मिरज शहर', 'MIRAJ', 74.6500, 16.8270),
    ('Miraj North-East', 'मिरज ईशान्य', 'MIRAJ', 74.6620, 16.8500),
    ('Miraj East', 'मिरज पूर्व', 'MIRAJ', 74.6690, 16.8260),
    ('Krishna Ghat', 'कृष्णा घाट', 'MIRAJ', 74.6420, 16.8040),
]
KM_LAT = 110.65
KM_LNG = 111.32 * math.cos(math.radians(16.85))
DIGITS = '०१२३४५६७८९'


def nearer(polygon, a, b):
    """The part of the polygon nearer to a than to b (clipped by their mid-line, in km)."""
    mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    nx, ny = (a[0] - b[0]) * KM_LNG ** 2, (a[1] - b[1]) * KM_LAT ** 2

    def side(p):
        return (p[0] - mx) * nx + (p[1] - my) * ny

    out = []
    for i, p in enumerate(polygon):
        q = polygon[(i + 1) % len(polygon)]
        sp, sq = side(p), side(q)
        if sp >= 0:
            out.append(p)
        if (sp > 0 > sq) or (sp < 0 < sq):
            t = sp / (sp - sq)
            out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
    return out


def area_km2(ring):
    s = sum(p[0] * q[1] - q[0] * p[1] for p, q in zip(ring, ring[1:] + ring[:1]))
    return abs(s) / 2 * KM_LNG * KM_LAT


def tidy(ring):
    out = []
    for p in ring:
        r = (round(p[0], 5), round(p[1], 5))
        if not out or out[-1] != r:
            out.append(r)
    return out[:-1] if len(out) > 1 and out[0] == out[-1] else out


def wards():
    rows = []
    for i, (name, mr, zone, lng, lat) in enumerate(PLACES):
        ring = OUTLINE
        for j, other in enumerate(PLACES):
            if j != i:
                ring = nearer(ring, (lng, lat), other[3:5])
        n = i + 1
        rows.append({
            'code': f'W{n:02d}', 'name': f'Prabhag {n} ({name})',
            'nameMr': f"प्रभाग {''.join(DIGITS[int(d)] for d in str(n))} ({mr})",
            'zone': zone, 'ring': tidy(ring)})
    return rows


def write(rows):
    body = []
    for w in rows:
        ring = w['ring'] + w['ring'][:1]
        points = ', '.join(f'[{x:.5f}, {y:.5f}]' for x, y in ring)
        body.append(
            '  {\n'
            f"    code: '{w['code']}',\n    name: '{w['name']}',\n    nameMr: '{w['nameMr']}',\n"
            f"    zone: '{w['zone']}',\n    // prettier-ignore\n    ring: [{points}],\n  }},\n")
    OUT.write_text(
        '/**\n * Approximate SMKMC prabhags, NOT official limits: written by scripts/draw-approximate-wards.py\n'
        ' * (which says how they were drawn). Replaced when SMKMC supplies its boundaries.\n */\n'
        "import type { Zone } from '../../modules/wards/wards.policy';\n\n"
        'const PRABHAGS: {\n  code: string;\n  name: string;\n  nameMr: string;\n  zone: Zone;\n'
        '  /** Closed ring of [longitude, latitude]. */\n  ring: [number, number][];\n}[] = [\n'
        + ''.join(body) + '];\n\n'
        '/** The 20 approximate wards, as the ward service takes them. */\n'
        'export function approximatePrabhags(): {\n  code: string;\n  name: string;\n  nameMr: string;\n'
        '  zone: Zone;\n  boundary: Record<string, unknown>;\n}[] {\n'
        '  return PRABHAGS.map(({ ring, ...ward }) => ({\n    ...ward,\n'
        "    boundary: { type: 'Polygon', coordinates: [ring.map((p) => [...p])] },\n  }));\n}\n", encoding='utf8', newline='\n')


def draw(rows, path):
    from PIL import Image, ImageDraw, ImageFont
    z, tiles = 14, ROOT / 'backend' / 'storage' / 'tiles'

    def px(lng, lat):
        n = 2 ** z * 256
        return (lng + 180) / 360 * n, (1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * n

    x0, y0 = px(74.52, 16.90)
    x1, y1 = px(74.695, 16.78)
    im = Image.new('RGB', (int(x1 - x0), int(y1 - y0)), 'white')
    for tx in range(int(x0 // 256), int(x1 // 256) + 1):
        for ty in range(int(y0 // 256), int(y1 // 256) + 1):
            p = tiles / str(z) / str(tx) / f'{ty}.png'
            if p.exists():
                im.paste(Image.open(p).convert('RGB'), (int(tx * 256 - x0), int(ty * 256 - y0)))
    d = ImageDraw.Draw(im, 'RGBA')
    tint = {'SANGLI': (30, 100, 220), 'MIRAJ': (220, 90, 30), 'KUPWAD': (30, 150, 70)}
    font = ImageFont.truetype('arialbd.ttf', 26)
    for w in rows:
        pts = [(a - x0, b - y0) for a, b in (px(*p) for p in w['ring'])]
        d.polygon(pts, fill=(*tint[w['zone']], 45))
        d.line(pts + pts[:1], fill=(*tint[w['zone']], 255), width=4)
        cx, cy = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
        d.text((cx - 20, cy - 14), w['code'], fill=(0, 0, 0, 255), font=font)
    im.save(path)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--map')
    args = parser.parse_args()
    all_wards = wards()
    write(all_wards)
    total = area_km2(OUTLINE)
    print(f'{len(all_wards)} wards, {sum(area_km2(w["ring"]) for w in all_wards):.1f} of {total:.1f} km2')
    print(', '.join(f"{w['code']} {area_km2(w['ring']):.1f}" for w in all_wards))
    if args.map:
        draw(all_wards, args.map)
