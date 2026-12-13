'use client';

import 'leaflet/dist/leaflet.css';
import L, { type LatLngTuple } from 'leaflet';
import { useEffect, useMemo } from 'react';
import { textContent, useLeafletMap } from './use-leaflet-map';

export interface MapPoint {
  latitude: number;
  longitude: number;
  label: string;
  /** Mocked or out-of-ward fixes are drawn in warning colours. */
  isMocked?: boolean;
  inWard?: boolean | null;
}

const SANGLI: LatLngTuple = [16.8524, 74.5815];

function color(p: MapPoint): string {
  if (p.isMocked) return '#b91c1c';
  if (p.inWard === false) return '#d97706';
  return '#1F3864';
}

/**
 * A day's route on OpenStreetMap: the ward boundary, the path through trusted points, every
 * point as a dot, and the playback cursor. Loaded only in the browser (Leaflet needs window).
 */
export default function RouteMap({
  points,
  pathPoints,
  boundary,
  cursor,
}: {
  points: readonly MapPoint[];
  /** Points that count for distance (no mocked / inaccurate fixes). */
  pathPoints: readonly MapPoint[];
  boundary: LatLngTuple[] | null;
  cursor: number | null;
}) {
  const { element, map } = useLeafletMap(SANGLI, 14);
  const bounds = useMemo(() => {
    const all: LatLngTuple[] = [...points.map((p): LatLngTuple => [p.latitude, p.longitude]), ...(boundary ?? [])];
    return all.length > 0 ? L.latLngBounds(all) : null;
  }, [points, boundary]);
  const at = cursor !== null ? points[cursor] : undefined;

  useEffect(() => {
    if (map && bounds) map.fitBounds(bounds, { padding: [24, 24], maxZoom: 17 });
  }, [map, bounds]);

  useEffect(() => {
    if (!map) return;
    const layers: L.Layer[] = [
      L.polyline(pathPoints.map((p): LatLngTuple => [p.latitude, p.longitude]), { color: '#1F3864', weight: 3 }),
      ...points.map((p) =>
        L.circleMarker([p.latitude, p.longitude], {
          radius: 4,
          color: color(p),
          fillColor: color(p),
          fillOpacity: 0.8,
          weight: 1,
        }).bindTooltip(textContent(p.label)),
      ),
    ];
    if (boundary) layers.unshift(L.polygon(boundary, { color: '#2E5597', weight: 2, fillOpacity: 0.05 }));
    const layer = L.layerGroup(layers).addTo(map);
    return () => {
      layer.remove();
    };
  }, [map, points, pathPoints, boundary]);

  useEffect(() => {
    if (!map || !at) return;
    const marker = L.circleMarker([at.latitude, at.longitude], {
      radius: 9,
      color: '#16a34a',
      fillColor: '#22c55e',
      fillOpacity: 0.9,
      weight: 2,
    })
      .bindTooltip(textContent(at.label), { permanent: true, direction: 'top' })
      .addTo(map);
    return () => {
      marker.remove();
    };
  }, [map, at]);

  return <div ref={element} className="h-[420px] w-full rounded-lg border border-slate-200" />;
}
