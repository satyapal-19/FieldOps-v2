#!/usr/bin/env python3
"""Build the offline SMKMC map tile pack from OpenStreetMap data.

The pack is what the backend serves from TILE_DIR: <out>/<z>/<x>/<y>.png + <out>/manifest.json.
Tiles are drawn here from an OSM extract, never downloaded from openstreetmap.org (its tile usage
policy forbids bulk downloads).

    1. Get the extract (covers Maharashtra, about 220 MB):
       https://download.geofabrik.de/asia/india/western-zone-latest.osm.pbf
    2. python -m venv .venv && .venv/Scripts/pip install osmium pillow
    3. .venv/Scripts/python scripts/build-tile-pack.py --pbf western-zone-latest.osm.pbf \
           --out backend/storage/tiles

Map data (c) OpenStreetMap contributors, ODbL: any map using the pack must show that credit.
"""
from __future__ import annotations

import argparse
import math
import multiprocessing as mp
import json
import pickle
import shutil
import sys
import time
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path

import osmium
from PIL import Image, ImageDraw, ImageFont

# The pilot ward grid (backend/src/database/seed/pilot-data.ts) plus a margin: west, south, east, north.
DEFAULT_BBOX = (74.50, 16.76, 74.72, 16.93)
DEFAULT_FONT = 'C:/Windows/Fonts/Nirmala.ttc'  # Latin + Devanagari; any such font works.
TILE = 256
SS = 3  # Drawn at 3x and box-filtered down, which leaves no seams between tiles.
INDEX_ZOOM = 14

COLOURS = {
    'land': (244, 241, 234), 'residential': (235, 232, 226), 'green': (205, 229, 190),
    'farm': (237, 240, 214), 'industrial': (232, 225, 232), 'civic': (243, 233, 222),
    'water': (167, 208, 232), 'building': (220, 212, 203), 'building_line': (190, 180, 170),
    'casing': (160, 155, 150), 'road': (255, 255, 255), 'path': (170, 150, 130),
    'rail': (120, 120, 125), 'text': (50, 50, 55), 'water_text': (40, 90, 140), 'poi': (170, 70, 60),
}
# Road class -> first zoom shown, width in tile pixels at z16, fill, casing.
ROADS = {
    'motorway': (6, 9.0, (233, 144, 160), (190, 90, 110)),
    'trunk': (7, 8.0, (249, 178, 156), (200, 120, 95)),
    'primary': (8, 7.5, (252, 214, 164), (200, 150, 90)),
    'secondary': (10, 7.0, (247, 250, 191), (170, 165, 100)),
    'tertiary': (11, 6.5, COLOURS['road'], COLOURS['casing']),
    'minor': (13, 5.0, COLOURS['road'], COLOURS['casing']),
    'service': (15, 3.0, COLOURS['road'], COLOURS['casing']),
    'path': (15, 1.2, COLOURS['path'], None),
}
ROAD_ORDER = ['path', 'service', 'minor', 'tertiary', 'secondary', 'primary', 'trunk', 'motorway']
ROAD_CLASS = {
    'motorway': 'motorway', 'motorway_link': 'motorway', 'trunk': 'trunk', 'trunk_link': 'trunk',
    'primary': 'primary', 'primary_link': 'primary', 'secondary': 'secondary',
    'secondary_link': 'secondary', 'tertiary': 'tertiary', 'tertiary_link': 'tertiary',
    'residential': 'minor', 'unclassified': 'minor', 'living_street': 'minor', 'road': 'minor',
    'service': 'service', 'track': 'path', 'path': 'path', 'footway': 'path', 'pedestrian': 'path',
    'cycleway': 'path', 'steps': 'path',
}
AREA_ZOOM = {'farm': 12, 'residential': 11, 'industrial': 12, 'civic': 13, 'green': 11, 'water': 9, 'building': 14}
AREA_ORDER = ['farm', 'residential', 'industrial', 'civic', 'green', 'water', 'building']
WATERWAYS = {'river': (9, 6.0), 'canal': (11, 3.5), 'stream': (13, 1.8), 'drain': (15, 1.2), 'ditch': (15, 1.0)}
PLACE_ZOOM = {'city': 0, 'town': 0, 'suburb': 13, 'village': 12, 'neighbourhood': 15, 'quarter': 14, 'hamlet': 14}
PLACE_SIZE = {'city': 20, 'town': 17, 'suburb': 14, 'village': 13, 'quarter': 12, 'neighbourhood': 11, 'hamlet': 11}
POI_AMENITIES = {
    'hospital', 'clinic', 'school', 'college', 'university', 'police', 'townhall', 'fire_station',
    'bus_station', 'place_of_worship', 'marketplace', 'post_office', 'bank', 'pharmacy',
}


def merc(lon: float, lat: float) -> tuple[float, float]:
    """WGS84 to Web Mercator on the unit square."""
    s = math.sin(math.radians(lat))
    return (lon + 180) / 360, 0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi)


def tile_range(bbox, z: int) -> tuple[int, int, int, int]:
    n = 2 ** z
    x0, y0 = merc(bbox[0], bbox[3])
    x1, y1 = merc(bbox[2], bbox[1])
    return int(x0 * n), int(y0 * n), int(x1 * n), int(y1 * n)


def road_class(tags) -> str | None:
    return ROAD_CLASS.get(tags.get('highway', ''))


def area_class(tags) -> str | None:
    if tags.get('building', 'no') != 'no':
        return 'building'
    natural, landuse = tags.get('natural'), tags.get('landuse')
    leisure, amenity = tags.get('leisure'), tags.get('amenity')
    if natural == 'water' or landuse in ('reservoir', 'basin') or tags.get('waterway') == 'riverbank':
        return 'water'
    if natural in ('wood', 'scrub', 'grassland') or leisure in ('park', 'garden', 'pitch', 'nature_reserve') \
            or landuse in ('forest', 'grass', 'meadow', 'recreation_ground', 'cemetery', 'orchard', 'village_green'):
        return 'green'
    if landuse in ('farmland', 'farmyard', 'plant_nursery', 'greenhouse_horticulture'):
        return 'farm'
    if landuse == 'residential':
        return 'residential'
    if landuse in ('industrial', 'commercial', 'retail', 'railway', 'garages'):
        return 'industrial'
    if amenity in ('school', 'college', 'university', 'hospital', 'clinic', 'townhall', 'police') or landuse == 'education':
        return 'civic'
    return None


class Extract(osmium.SimpleHandler):
    """Keeps the mapped features that touch the data box, already projected."""

    def __init__(self, box):
        super().__init__()
        self.box = box
        self.lines: list[dict] = []
        self.areas: list[dict] = []
        self.points: list[dict] = []

    def inside(self, coords) -> bool:
        w, s, e, n = self.box
        lons = [c[0] for c in coords]
        lats = [c[1] for c in coords]
        return min(lons) <= e and max(lons) >= w and min(lats) <= n and max(lats) >= s

    @staticmethod
    def name(tags) -> str | None:
        return tags.get('name') or tags.get('name:mr') or tags.get('name:en')

    def node(self, n):
        w, s, e, north = self.box
        if not n.location.valid() or not (w <= n.location.lon <= e and s <= n.location.lat <= north):
            return
        name = self.name(n.tags)
        if not name:
            return
        place, amenity = n.tags.get('place'), n.tags.get('amenity')
        if place in PLACE_ZOOM:
            self.points.append({'kind': 'place', 'sub': place, 'name': name, 'at': merc(n.location.lon, n.location.lat)})
        elif amenity in POI_AMENITIES:
            self.points.append({'kind': 'poi', 'sub': amenity, 'name': name, 'at': merc(n.location.lon, n.location.lat)})

    def way(self, w):
        tags = w.tags
        cls = road_class(tags)
        if cls:
            kind, sub = 'road', cls
        elif tags.get('railway') == 'rail':
            kind, sub = 'rail', 'rail'
        elif tags.get('waterway') in WATERWAYS:
            kind, sub = 'waterway', tags.get('waterway')
        else:
            return
        coords = [(n.lon, n.lat) for n in w.nodes if n.location.valid()]
        if len(coords) < 2 or not self.inside(coords):
            return
        self.lines.append({'kind': kind, 'sub': sub, 'name': self.name(tags), 'pts': [merc(*c) for c in coords]})

    def area(self, a):
        cls = area_class(a.tags)
        if not cls:
            return
        for outer in a.outer_rings():
            coords = [(n.lon, n.lat) for n in outer if n.location.valid()]
            if len(coords) < 3 or not self.inside(coords):
                continue
            holes = [[merc(n.lon, n.lat) for n in inner if n.location.valid()] for inner in a.inner_rings(outer)]
            self.areas.append({'sub': cls, 'pts': [merc(*c) for c in coords], 'holes': holes, 'name': self.name(a.tags)})


def line_width(cls_width: float, z: int) -> float:
    """Roads get thinner by 1.45x per zoom below z16 and thicker above it."""
    return cls_width * 1.45 ** (z - 16)


# ---- Labels: placed once per zoom in world pixels, so a label crossing a tile edge lines up. ----

def world(pt, z: int) -> tuple[int, int]:
    size = TILE * SS * 2 ** z
    return round(pt[0] * size), round(pt[1] * size)


class Placer:
    def __init__(self, z: int, font_path: str):
        self.z, self.font_path = z, font_path
        self.boxes: dict[tuple[int, int], list] = defaultdict(list)
        self.labels: list[dict] = []
        self.fonts: dict[int, ImageFont.FreeTypeFont] = {}
        self.seen: dict[str, list[tuple[int, int]]] = defaultdict(list)

    def font(self, size: int):
        if size not in self.fonts:
            self.fonts[size] = ImageFont.truetype(self.font_path, size * SS)
        return self.fonts[size]

    def free(self, box) -> bool:
        pad = 8 * SS
        x0, y0, x1, y1 = box[0] - pad, box[1] - pad, box[2] + pad, box[3] + pad
        cell = 1024
        cells = [(i, j) for i in range(x0 // cell, x1 // cell + 1) for j in range(y0 // cell, y1 // cell + 1)]
        for c in cells:
            for b in self.boxes[c]:
                if x0 < b[2] and x1 > b[0] and y0 < b[3] and y1 > b[1]:
                    return False
        for c in cells:
            self.boxes[c].append(box)
        return True

    def repeat_ok(self, name: str, at, gap_tiles: float) -> bool:
        gap = gap_tiles * TILE * SS
        return all((at[0] - p[0]) ** 2 + (at[1] - p[1]) ** 2 > gap ** 2 for p in self.seen[name])

    def add(self, name, at, size, colour, angle=0.0, dot=None, gap_tiles=3.0) -> bool:
        if not self.repeat_ok(name, at, gap_tiles):
            return False
        font = self.font(size)
        x0, y0, x1, y1 = font.getbbox(name)
        w, h = x1 - x0, y1 - y0
        rad = math.radians(angle)
        bw = int(abs(w * math.cos(rad)) + abs(h * math.sin(rad))) + 1
        bh = int(abs(w * math.sin(rad)) + abs(h * math.cos(rad))) + 1
        box = (at[0] - bw // 2, at[1] - bh // 2, at[0] + bw // 2 + 1, at[1] + bh // 2 + 1)
        if not self.free(box):
            return False
        self.seen[name].append(at)
        self.labels.append({'name': name, 'at': at, 'size': size, 'colour': colour, 'angle': angle, 'box': box, 'dot': dot})
        return True


def place_labels(data, z: int, font_path: str) -> list[dict]:
    p = Placer(z, font_path)
    order = ['city', 'town', 'suburb', 'village', 'quarter', 'hamlet', 'neighbourhood']
    for sub in order:
        if z < PLACE_ZOOM[sub]:
            continue
        for pt in data['points']:
            if pt['kind'] == 'place' and pt['sub'] == sub:
                p.add(pt['name'], world(pt['at'], z), PLACE_SIZE[sub], COLOURS['text'], gap_tiles=4)

    def longest_segment(pts):
        best, best_len = None, 0.0
        for a, b in zip(pts, pts[1:]):
            length = math.hypot(b[0] - a[0], b[1] - a[1])
            if length > best_len:
                best, best_len = (a, b), length
        return best, best_len

    def along(line, size, colour):
        seg, length = longest_segment([world(q, z) for q in line['pts']])
        if not seg:
            return
        font = p.font(size)
        if font.getlength(line['name']) > length * 1.3:
            return
        (ax, ay), (bx, by) = seg
        angle = -math.degrees(math.atan2(by - ay, bx - ax))
        if angle > 90:
            angle -= 180
        elif angle < -90:
            angle += 180
        p.add(line['name'], ((ax + bx) // 2, (ay + by) // 2), size, colour, angle)

    named = [l for l in data['lines'] if l['name']]
    for cls, first, size in (('motorway', 12, 11), ('trunk', 12, 11), ('primary', 13, 11), ('secondary', 14, 11),
                             ('tertiary', 15, 11), ('minor', 16, 10), ('service', 18, 10)):
        if z >= first:
            for line in named:
                if line['kind'] == 'road' and line['sub'] == cls:
                    along(line, size, COLOURS['text'])
    if z >= 14:
        for line in named:
            if line['kind'] == 'waterway' and line['sub'] in ('river', 'canal'):
                along(line, 12, COLOURS['water_text'])
    if z >= 16:
        for pt in data['points']:
            if pt['kind'] == 'poi':
                x, y = world(pt['at'], z)
                p.add(pt['name'], (x, y - 10 * SS), 10, COLOURS['poi'], dot=(x, y))
        for a in data['areas']:
            if a['name'] and a['sub'] in ('civic', 'green', 'water'):
                xs, ys = [q[0] for q in a['pts']], [q[1] for q in a['pts']]
                centre = world(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2), z)
                colour = COLOURS['water_text'] if a['sub'] == 'water' else COLOURS['text']
                p.add(a['name'], centre, 10, colour)
    return p.labels


# ---- Tile drawing (runs in worker processes). ----

_data = None
_grid = None
_labels: dict[int, list] = {}
_font_path = None
_cache = None
_fonts: dict[int, ImageFont.FreeTypeFont] = {}


def bounds_of(pts):
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    return min(xs), min(ys), max(xs), max(ys)


def build_grid(data):
    """Feature ids per INDEX_ZOOM cell, so a tile only looks at what is near it."""
    n = 2 ** INDEX_ZOOM
    grid = {k: defaultdict(list) for k in ('lines', 'areas')}
    for kind in grid:
        for i, f in enumerate(data[kind]):
            x0, y0, x1, y1 = bounds_of(f['pts'])
            cx0, cx1 = int(x0 * n), int(x1 * n)
            cy0, cy1 = int(y0 * n), int(y1 * n)
            if (cx1 - cx0 + 1) * (cy1 - cy0 + 1) > 4000:  # Huge area: test it in every tile.
                grid[kind]['all'].append(i)
                continue
            for cx in range(cx0, cx1 + 1):
                for cy in range(cy0, cy1 + 1):
                    grid[kind][(cx, cy)].append(i)
    return grid


def worker_init(cache: str, font_path: str):
    global _data, _grid, _font_path, _cache
    _cache = Path(cache)
    _font_path = font_path
    with open(_cache / 'features.pkl', 'rb') as f:
        _data = pickle.load(f)
    _grid = build_grid(_data)


def nearby(kind: str, z: int, x: int, y: int) -> list[dict]:
    """Features of one kind near tile z/x/y, in file order (so drawing order is stable)."""
    if z >= INDEX_ZOOM:
        shift = z - INDEX_ZOOM
        cells = [(x >> shift, y >> shift)]
    else:
        scale = 2 ** (INDEX_ZOOM - z)
        cells = [(i, j) for i in range(x * scale, (x + 1) * scale) for j in range(y * scale, (y + 1) * scale)]
    ids = set(_grid[kind].get('all', ()))
    for c in cells:
        ids.update(_grid[kind].get(c, ()))
    return [_data[kind][i] for i in sorted(ids)]


def to_px(pts, z, x, y):
    scale = TILE * SS * 2 ** z
    ox, oy = x * TILE * SS, y * TILE * SS
    return [(p[0] * scale - ox, p[1] * scale - oy) for p in pts]


def draw_line(d: ImageDraw.ImageDraw, pts, width: int, colour, round_ends=False):
    d.line(pts, fill=colour, width=width, joint='curve')
    if round_ends and width >= 4:
        r = width / 2
        for px, py in (pts[0], pts[-1]):
            d.ellipse((px - r, py - r, px + r, py + r), fill=colour)


def draw_area(img: Image.Image, d: ImageDraw.ImageDraw, ring, holes, colour, outline=None, outline_w=1):
    if holes:
        mask = Image.new('L', img.size, 0)
        m = ImageDraw.Draw(mask)
        m.polygon(ring, fill=255)
        for h in holes:
            if len(h) >= 3:
                m.polygon(h, fill=0)
        img.paste(colour, (0, 0), mask)
    else:
        d.polygon(ring, fill=colour)
    if outline:
        d.line(ring + ring[:1], fill=outline, width=outline_w)


def label_font(size: int):
    if size not in _fonts:
        _fonts[size] = ImageFont.truetype(_font_path, size * SS)
    return _fonts[size]


def draw_label(img: Image.Image, label: dict, ox: int, oy: int):
    font = label_font(label['size'])
    stroke = 2 * SS
    if label['dot']:
        r = 3 * SS
        dx, dy = label['dot'][0] - ox, label['dot'][1] - oy
        ImageDraw.Draw(img).ellipse((dx - r, dy - r, dx + r, dy + r), fill=label['colour'], outline=(255, 255, 255), width=SS)
    if abs(label['angle']) < 1:
        ImageDraw.Draw(img).text((label['at'][0] - ox, label['at'][1] - oy), label['name'], font=font, anchor='mm',
                                 fill=label['colour'], stroke_width=stroke, stroke_fill=(255, 255, 255))
        return
    x0, y0, x1, y1 = font.getbbox(label['name'])
    w, h = x1 - x0 + 4 * stroke, y1 - y0 + 4 * stroke
    patch = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(patch).text((w / 2, h / 2), label['name'], font=font, anchor='mm', fill=label['colour'] + (255,),
                               stroke_width=stroke, stroke_fill=(255, 255, 255, 255))
    patch = patch.rotate(label['angle'], resample=Image.BICUBIC, expand=True)
    img.paste(patch, (label['at'][0] - ox - patch.width // 2, label['at'][1] - oy - patch.height // 2), patch)


def render_tile(job) -> int:
    z, x, y, out = job
    size = TILE * SS
    img = Image.new('RGB', (size, size), COLOURS['land'])
    d = ImageDraw.Draw(img)
    areas = nearby('areas', z, x, y)
    lines = nearby('lines', z, x, y)

    for cls in AREA_ORDER:
        if z < AREA_ZOOM[cls]:
            continue
        for a in areas:
            if a['sub'] != cls:
                continue
            ring = to_px(a['pts'], z, x, y)
            if cls == 'building':
                draw_area(img, d, ring, None, COLOURS['building'], COLOURS['building_line'] if z >= 15 else None, SS)
            else:
                draw_area(img, d, ring, [to_px(h, z, x, y) for h in a['holes']], COLOURS[cls])

    for line in lines:
        if line['kind'] == 'waterway' and z >= WATERWAYS[line['sub']][0]:
            width = max(1, round(max(line_width(WATERWAYS[line['sub']][1], z), 0.8) * SS))
            draw_line(d, to_px(line['pts'], z, x, y), width, COLOURS['water'])

    roads = [l for l in lines if l['kind'] == 'road' and z >= ROADS[l['sub']][0]]
    by_class = defaultdict(list)
    for r in roads:
        by_class[r['sub']].append(to_px(r['pts'], z, x, y))
    for cls in ROAD_ORDER:  # Casings first, under all fills of the same class.
        _, base, _, casing = ROADS[cls]
        if not casing or z < 13:
            continue
        width = max(1, round((line_width(base, z) + (1.2 if z < 15 else 2.0)) * SS))
        for pts in by_class[cls]:
            draw_line(d, pts, width, casing, round_ends=True)
    for cls in ROAD_ORDER:
        _, base, fill, _ = ROADS[cls]
        width = max(1, round(max(line_width(base, z), 0.7) * SS))
        for pts in by_class[cls]:
            draw_line(d, pts, width, fill, round_ends=True)

    if z >= 11:
        for line in lines:
            if line['kind'] == 'rail':
                pts = to_px(line['pts'], z, x, y)
                draw_line(d, pts, max(SS, round(line_width(3.0, z) * SS)), COLOURS['rail'])

    ox, oy = x * size, y * size
    for label in _zoom_labels(z):
        b = label['box']
        margin = 40 * SS
        if b[0] - margin < ox + size and b[2] + margin > ox and b[1] - margin < oy + size and b[3] + margin > oy:
            draw_label(img, label, ox, oy)

    path = Path(out) / str(z) / str(x)
    path.mkdir(parents=True, exist_ok=True)
    tile = img.reduce(SS).quantize(colors=128, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    tile.save(path / f'{y}.png', optimize=True)
    return 1


def _zoom_labels(z: int) -> list[dict]:
    if z not in _labels:
        with open(_cache / f'labels-{z}.pkl', 'rb') as f:
            _labels[z] = pickle.load(f)
    return _labels[z]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--pbf', required=True, type=Path, help='OSM extract (.osm.pbf)')
    ap.add_argument('--out', required=True, type=Path, help='Pack folder, for example backend/storage/tiles')
    ap.add_argument('--work', type=Path, help='Folder for intermediate files (default: <out>.work)')
    ap.add_argument('--bbox', type=float, nargs=4, default=DEFAULT_BBOX, metavar=('W', 'S', 'E', 'N'))
    ap.add_argument('--min-zoom', type=int, default=12)
    ap.add_argument('--max-zoom', type=int, default=18)
    ap.add_argument('--font', default=DEFAULT_FONT)
    ap.add_argument('--workers', type=int, default=min(8, max(1, (mp.cpu_count() or 2) - 1)))
    ap.add_argument('--reuse-features', action='store_true', help='Skip reading the extract again')
    ap.add_argument('--sample', action='store_true', help='Only render a small area in the middle (style check)')
    args = ap.parse_args()

    bbox = tuple(args.bbox)
    work = args.work or args.out.with_name(args.out.name + '.work')
    work.mkdir(parents=True, exist_ok=True)
    # Data for the whole of every tile touched at the lowest zoom, or low-zoom tiles would have blank edges.
    tx0, ty0, tx1, ty1 = tile_range(bbox, args.min_zoom)
    n = 2 ** args.min_zoom
    data_box = (
        tx0 / n * 360 - 180 - 0.01,
        math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * (ty1 + 1) / n)))) - 0.01,
        (tx1 + 1) / n * 360 - 180 + 0.01,
        math.degrees(math.atan(math.sinh(math.pi * (1 - 2 * ty0 / n)))) + 0.01,
    )
    features = work / 'features.pkl'
    started = time.time()
    if not (args.reuse_features and features.exists()):
        print(f'Reading {args.pbf} for {tuple(round(v, 3) for v in data_box)} ...', flush=True)
        handler = Extract(data_box)
        handler.apply_file(str(args.pbf), locations=True, idx='flex_mem',
                           filters=[osmium.filter.EmptyTagFilter()])
        data = {'lines': handler.lines, 'areas': handler.areas, 'points': handler.points}
        with open(features, 'wb') as f:
            pickle.dump(data, f, protocol=pickle.HIGHEST_PROTOCOL)
    else:
        with open(features, 'rb') as f:
            data = pickle.load(f)
    print(f"Features: {len(data['lines'])} lines, {len(data['areas'])} areas, {len(data['points'])} points "
          f'({time.time() - started:.0f}s)', flush=True)
    if not data['lines']:
        print('No map data in this area: is it the right extract?', file=sys.stderr)
        return 1

    if args.sample:
        cx, cy = (bbox[0] + bbox[2]) / 2, (bbox[1] + bbox[3]) / 2
        bbox = (cx - 0.004, cy - 0.003, cx + 0.004, cy + 0.003)
    jobs = []
    for z in range(args.min_zoom, args.max_zoom + 1):
        with open(work / f'labels-{z}.pkl', 'wb') as f:
            pickle.dump(place_labels(data, z, args.font), f, protocol=pickle.HIGHEST_PROTOCOL)
        x0, y0, x1, y1 = tile_range(bbox, z)
        jobs += [(z, x, y, str(args.out)) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)]
    print(f'Rendering {len(jobs)} tiles, zoom {args.min_zoom}-{args.max_zoom}, {args.workers} workers ...', flush=True)
    del data

    done = 0
    with mp.Pool(args.workers, worker_init, (str(work), args.font)) as pool:
        for _ in pool.imap_unordered(render_tile, jobs, chunksize=16):
            done += 1
            if done % 2000 == 0:
                print(f'  {done}/{len(jobs)} ({time.time() - started:.0f}s)', flush=True)

    if not args.sample:
        manifest = {
            'minZoom': args.min_zoom,
            'maxZoom': args.max_zoom,
            'bounds': list(bbox),
            'attribution': '© OpenStreetMap contributors',
            'builtAt': datetime.now(timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'),
            'source': args.pbf.name,
            'tiles': len(jobs),
        }
        (args.out / 'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
        shutil.rmtree(work, ignore_errors=True)
    size = sum(p.stat().st_size for p in args.out.rglob('*.png'))
    print(f'Done: {len(jobs)} tiles, {size / 1e6:.0f} MB in {args.out} ({time.time() - started:.0f}s)', flush=True)
    return 0


if __name__ == '__main__':
    sys.exit(main())
