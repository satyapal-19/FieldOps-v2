import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { checkLocationAtOffice, parseOfficePremises } from '../../modules/offices/offices.policy';
import { TEST_HEAD_OFFICE } from './test-head-office';

describe('Test Head Office (WCE Sangli campus)', () => {
  const premises = parseOfficePremises(TEST_HEAD_OFFICE.premises);
  const accepted = (latitude: number, longitude: number) =>
    checkLocationAtOffice(premises, { latitude, longitude }, TEST_HEAD_OFFICE.bufferMeters).withinTolerance;

  it.each([
    ['the middle of the campus', 16.845, 74.6011],
    ['the west side buildings', 16.8449, 74.6002],
    ['the library', 16.8444, 74.6014],
    ['just inside the front gate', 16.8454, 74.6022],
  ])('accepts %s', (_place, lat, lng) => {
    expect(accepted(lat, lng)).toBe(true);
  });

  it.each([
    ['the college grounds west of the campus', 16.845, 74.5993],
    ['the cricket ground to the south', 16.843, 74.601],
    ['the polytechnic wing to the east', 16.8443, 74.6029],
    ['the highway to the north', 16.8466, 74.6015],
    ['the municipal head office', 16.8529, 74.582],
  ])('refuses %s', (_place, lat, lng) => {
    expect(accepted(lat, lng)).toBe(false);
  });

  it('matches the GeoJSON file for the web page', () => {
    const file = JSON.parse(readFileSync(join(__dirname, '../../../../deploy/test-head-office.geojson'), 'utf8')) as {
      geometry: unknown;
    };
    expect(file.geometry).toEqual(TEST_HEAD_OFFICE.premises);
  });
});
