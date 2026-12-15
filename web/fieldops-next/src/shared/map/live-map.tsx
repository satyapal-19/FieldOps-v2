'use client';

import 'leaflet/dist/leaflet.css';
import L, { type LatLngTuple } from 'leaflet';
import { useEffect, useMemo } from 'react';
import { textContent, useLeafletMap } from './use-leaflet-map';

export interface LiveMarker {
  id: string;
  latitude: number;
  longitude: number;
  label: string;
  detail: string;
  color: string;
  href?: string;
}

export interface WardShape {
  id: string;
  label: string;
  ring: LatLngTuple[];
  /** A corporation office, drawn in its own colour. */
  office?: boolean;
}

const SANGLI: LatLngTuple = [16.8524, 74.5815];

function popupOf(m: LiveMarker): HTMLElement {
  const box = document.createElement('div');
  const title = document.createElement('strong');
  title.textContent = m.label;
  box.append(title, document.createElement('br'), textContent(m.detail));
  if (m.href) {
    const link = document.createElement('a');
    link.href = m.href;
    link.textContent = 'Route ›';
    box.append(document.createElement('br'), link);
  }
  return box;
}

/** Field staff on duty over ward and office boundaries on OpenStreetMap. Browser only (Leaflet needs window). */
export default function LiveMap({ markers, wards }: { markers: readonly LiveMarker[]; wards: readonly WardShape[] }) {
  const { element, map } = useLeafletMap(SANGLI, 13);
  const bounds = useMemo(() => {
    const points = wards.flatMap((w) => w.ring);
    return points.length > 0 ? L.latLngBounds(points) : null;
  }, [wards]);

  // Fit when the set of wards changes, not on every 30-second refresh of the markers.
  useEffect(() => {
    if (map && bounds) map.fitBounds(bounds, { padding: [24, 24], maxZoom: 16 });
  }, [map, bounds]);

  useEffect(() => {
    if (!map) return;
    const layer = L.layerGroup(
      wards.map((w) =>
        L.polygon(w.ring, { color: w.office ? '#b45309' : '#2E5597', weight: 2, fillOpacity: w.office ? 0.15 : 0.04 }).bindTooltip(textContent(w.label), { sticky: true }),
      ),
    ).addTo(map);
    return () => {
      layer.remove();
    };
  }, [map, wards]);

  useEffect(() => {
    if (!map) return;
    const layer = L.layerGroup(
      markers.map((m) =>
        L.circleMarker([m.latitude, m.longitude], { radius: 7, color: '#ffffff', weight: 2, fillColor: m.color, fillOpacity: 0.95 })
          .bindTooltip(textContent(m.label))
          .bindPopup(popupOf(m)),
      ),
    ).addTo(map);
    return () => {
      layer.remove();
    };
  }, [map, markers]);

  return <div ref={element} className="h-[520px] w-full rounded-lg border border-slate-200" />;
}
