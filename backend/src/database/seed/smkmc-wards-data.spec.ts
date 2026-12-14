import { checkLocationInWard, parseWardBoundary } from '../../modules/wards/wards.policy';
import { approximatePrabhags } from './smkmc-wards-data';

describe('approximate prabhags', () => {
  const wards = approximatePrabhags();
  const shapes = wards.map((w) => ({ ...w, shape: parseWardBoundary(w.boundary) }));
  const wardsAt = (latitude: number, longitude: number) =>
    shapes.filter((w) => checkLocationInWard(w.shape, { latitude, longitude }, 0).inside);

  it('has 20 valid wards with unique codes in all three zones', () => {
    expect(new Set(wards.map((w) => w.code)).size).toBe(20);
    expect(new Set(wards.map((w) => w.zone))).toEqual(new Set(['SANGLI', 'MIRAJ', 'KUPWAD']));
  });

  it.each([
    ['Sangli', 16.853, 74.583, 'SANGLI'],
    ['Sangliwadi, across the river', 16.862, 74.548, 'SANGLI'],
    ['Kupwad', 16.872, 74.619, 'KUPWAD'],
    ['Miraj', 16.826, 74.648, 'MIRAJ'],
  ])('%s falls in exactly one ward of its zone', (_town, lat, lng, zone) => {
    expect(wardsAt(lat, lng).map((w) => w.zone)).toEqual([zone]);
  });

  it.each([
    ['Ankali', 16.81, 74.57],
    ['Madhavnagar', 16.893, 74.588],
    ['Jaysingpur', 16.779, 74.556],
  ])('%s lies outside', (_village, lat, lng) => {
    expect(wardsAt(lat, lng)).toEqual([]);
  });

  it('wards touch without overlapping: no place belongs to two of them', () => {
    let covered = 0;
    for (let lat = 16.785; lat < 16.9; lat += 0.0031) {
      for (let lng = 74.525; lng < 74.69; lng += 0.0031) {
        const n = wardsAt(lat, lng).length;
        expect(n).toBeLessThanOrEqual(1);
        covered += n;
      }
    }
    expect(covered).toBeGreaterThan(900);
  });
});
