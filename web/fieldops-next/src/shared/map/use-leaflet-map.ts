'use client';

import L from 'leaflet';
import { useEffect, useRef, useState } from 'react';
import { TILE_ATTRIBUTION, TILE_OPTIONS, TILE_URL } from './tiles';

/** Creates a Leaflet map with our tile layer in the returned element; removed on unmount. */
export function useLeafletMap(center: L.LatLngTuple, zoom: number) {
  const element = useRef<HTMLDivElement>(null);
  const [map, setMap] = useState<L.Map | null>(null);
  const start = useRef({ center, zoom });

  useEffect(() => {
    if (!element.current) return;
    const created = L.map(element.current, { scrollWheelZoom: true }).setView(start.current.center, start.current.zoom);
    L.tileLayer(TILE_URL, { ...TILE_OPTIONS, attribution: TILE_ATTRIBUTION }).addTo(created);
    setMap(created);
    return () => {
      setMap(null);
      created.remove();
    };
  }, []);

  return { element, map };
}

/** Text for a tooltip or popup. Always a DOM node: Leaflet reads plain strings as HTML. */
export function textContent(text: string): HTMLElement {
  const el = document.createElement('span');
  el.textContent = text;
  return el;
}
