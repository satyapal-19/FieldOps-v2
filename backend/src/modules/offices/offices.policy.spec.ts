import { checkLocationAtOffice, normalizeOfficeCode, parseOfficePremises } from './offices.policy';

// Roughly a 110 m x 110 m block around SMKMC head office, Sangli.
const premises = parseOfficePremises({
  type: 'Polygon',
  coordinates: [
    [
      [74.5823, 16.8547],
      [74.5833, 16.8547],
      [74.5833, 16.8557],
      [74.5823, 16.8557],
      [74.5823, 16.8547],
    ],
  ],
});

describe('offices.policy', () => {
  it('normalizes codes', () => {
    expect(normalizeOfficeCode(' ho-sangli ')).toBe('HO-SANGLI');
    expect(() => normalizeOfficeCode('x')).toThrow();
  });

  it('accepts a point inside the premises', () => {
    expect(checkLocationAtOffice(premises, { latitude: 16.8552, longitude: 74.5828 })).toMatchObject({
      inside: true,
      withinTolerance: true,
    });
  });

  it('rejects a point just outside', () => {
    const r = checkLocationAtOffice(premises, { latitude: 16.85572, longitude: 74.5828 });
    expect(r).toMatchObject({ inside: false, withinTolerance: false });
  });

  it('honours a custom buffer', () => {
    const p = { latitude: 16.85625, longitude: 74.5828 };
    expect(checkLocationAtOffice(premises, p, 25).withinTolerance).toBe(false);
    expect(checkLocationAtOffice(premises, p, 100).withinTolerance).toBe(true);
  });
});
