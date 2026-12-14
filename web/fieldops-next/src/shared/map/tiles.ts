/**
 * Map tiles: OpenStreetMap only (SMKC rule). NEXT_PUBLIC_TILE_URL points at the offline SMKMC
 * tile pack served by our backend (see .env.example); unset, the public OSM server.
 */
export const TILE_URL = process.env.NEXT_PUBLIC_TILE_URL ?? 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/**
 * Our pack holds zoom 12 to 18. Further out (the whole city) its tiles are shown smaller, and
 * further in larger, instead of a grey map. The public server has every zoom.
 */
export const TILE_OPTIONS = process.env.NEXT_PUBLIC_TILE_URL
  ? { minZoom: 10, minNativeZoom: 12, maxNativeZoom: 18 }
  : {};

export const TILE_ATTRIBUTION =
  '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors';

/** A GeoJSON Polygon's outer ring as Leaflet [lat, lng] pairs; null for anything else. */
export function polygonRing(geo: unknown): [number, number][] | null {
  const g = geo as { type?: string; coordinates?: number[][][] } | null;
  if (!g || g.type !== 'Polygon' || !Array.isArray(g.coordinates?.[0])) return null;
  return g.coordinates[0].map(([lng, lat]) => [lat, lng]);
}
