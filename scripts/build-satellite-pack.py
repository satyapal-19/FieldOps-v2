#!/usr/bin/env python3
"""Builds the satellite tiles bundled inside the mobile app (assets/satellite).

Source: Copernicus Sentinel-2 Level-2A true-colour images, 10 m per pixel, from the public archive
on AWS (Element 84 Earth Search). The Copernicus licence allows copying, changing and
redistributing them, also inside an app, as long as the notice "Contains modified Copernicus
Sentinel data <year>" is shown. Google and Esri imagery is sharper, but their terms forbid keeping
it offline, so it is not used.

10 m means roads, fields, the river and built-up blocks are clear; single houses are not.

    python -m venv .venv && .venv/Scripts/pip install rasterio pillow numpy
    .venv/Scripts/python scripts/build-satellite-pack.py

Only the windows needed are read (a few MB), never the whole scenes. To refresh, change SCENES to
newer cloud-free ones (https://earth-search.aws.element84.com/v1, collection sentinel-2-l2a).
"""
import json
import math
import shutil
from pathlib import Path

import numpy as np
import rasterio
from PIL import Image, ImageEnhance, ImageFilter
from rasterio.enums import Resampling
from rasterio.transform import from_bounds
from rasterio.vrt import WarpedVRT

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'mobile' / 'fieldops_mobile' / 'assets' / 'satellite'
COGS = 'https://sentinel-cogs.s3.us-west-2.amazonaws.com/sentinel-s2-l2a-cogs/43/Q'
TAKEN = '2026-12-09'
# Area name -> scene, and west, south, east, north. The first matches the offline OpenStreetMap pack.
SCENES = {
    'smkmc': (f'{COGS}/DU/2026/12/S2C_43QDU_20261209_0_L2A/TCI.tif', (74.50, 16.76, 74.72, 16.93)),
    # The field-test ward around Chincholi Bhose.
    'test-ward': (f'{COGS}/EV/2026/12/S2C_43QEV_20261209_0_L2A/TCI.tif', (75.27, 17.66, 75.35, 17.74)),
}
MIN_ZOOM = 11
MAX_ZOOM = 15  # 4.6 m a pixel: past this the app enlarges, as the picture holds no more detail.
TILE = 256
WORLD = 20037508.342789244


def column(lng, z):
    return int((lng + 180) / 360 * 2 ** z)


def row(lat, z):
    return int((1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * 2 ** z)


def picture(scene, z, x0, y0, x1, y1):
    """The tiles x0..x1, y0..y1 of a zoom as one picture in web-map projection."""
    size = 2 * WORLD / 2 ** z
    west, north = -WORLD + x0 * size, WORLD - y0 * size
    east, south = -WORLD + (x1 + 1) * size, WORLD - (y1 + 1) * size
    width, height = (x1 - x0 + 1) * TILE, (y1 - y0 + 1) * TILE
    with rasterio.open(scene) as src, WarpedVRT(
        src, crs='EPSG:3857', transform=from_bounds(west, south, east, north, width, height),
        width=width, height=height, resampling=Resampling.cubic,
    ) as vrt:
        return np.moveaxis(vrt.read([1, 2, 3]), 0, 2)


def stretch(levels, pixels):
    low, high = levels
    scaled = np.clip((pixels.astype('float32') - low) / (high - low), 0, 1) ** 0.72
    image = Image.fromarray((scaled * 255).astype('uint8'))
    image = ImageEnhance.Color(image).enhance(1.15)
    return image.filter(ImageFilter.UnsharpMask(radius=2, percent=45, threshold=2))


def main():
    if OUT.exists():
        shutil.rmtree(OUT)
    OUT.mkdir(parents=True)
    areas = []
    count = 0
    with rasterio.Env(GDAL_DISABLE_READDIR_ON_OPEN='EMPTY_DIR', CPL_VSIL_CURL_ALLOWED_EXTENSIONS='.tif',
                      AWS_NO_SIGN_REQUEST='YES'):
        for name, (url, (west, south, east, north)) in SCENES.items():
            levels = None
            for z in range(MAX_ZOOM, MIN_ZOOM - 1, -1):
                x0, x1 = column(west, z), column(east, z)
                y0, y1 = row(north, z), row(south, z)
                pixels = picture(f'/vsicurl/{url}', z, x0, y0, x1, y1)
                if levels is None:  # One stretch per area, so zooming does not change the colours.
                    seen = pixels[pixels.sum(axis=2) > 0]
                    levels = np.percentile(seen, 0.3, axis=0), np.percentile(seen, 99.6, axis=0)
                image = stretch(levels, pixels)
                for x in range(x0, x1 + 1):
                    for y in range(y0, y1 + 1):
                        left, top = (x - x0) * TILE, (y - y0) * TILE
                        tile = image.crop((left, top, left + TILE, top + TILE))
                        tile.save(OUT / f'{z}_{x}_{y}.webp', 'WEBP', quality=72, method=6)
                        count += 1
            areas.append({'name': name, 'bounds': [west, south, east, north]})
            print(f'{name}: done')
    (OUT / 'manifest.json').write_text(json.dumps({
        'minZoom': MIN_ZOOM, 'maxZoom': MAX_ZOOM, 'taken': TAKEN, 'areas': areas,
        'attribution': f'Contains modified Copernicus Sentinel data {TAKEN[:4]}',
    }, indent=1) + '\n', encoding='utf8')
    total = sum(f.stat().st_size for f in OUT.iterdir())
    print(f'{count} tiles, {total / 1e6:.1f} MB in {OUT}')


if __name__ == '__main__':
    main()
