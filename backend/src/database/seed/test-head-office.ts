import type { CreateOfficeDto, OfficeDto } from '../../modules/offices/dto/office.dto';
import type { OfficesService } from '../../modules/offices/offices.service';

/**
 * "Test Head Office": the Walchand College of Engineering (WCE) campus in Sangli, used to try
 * office attendance on real phones. The edge follows the roads around the campus buildings
 * (© OpenStreetMap contributors, ODbL), clockwise from the south-west corner.
 * `deploy/test-head-office.geojson` is the same shape for the web "Wards and offices" page.
 */
const EDGE: [number, number][] = [
  [74.5997949, 16.8442066], // Parking Lot1 Road meets College Grounds Road
  [74.6001509, 16.8455905], // Back Gate Road
  [74.6003205, 16.8461745], // Parking-Backgate Road
  [74.6013397, 16.8459146], // Front Parking Road
  [74.6024664, 16.8455526], // front gate
  [74.6024134, 16.8453932],
  [74.6023186, 16.8451077], // Main Gate Road
  [74.6022128, 16.8446456],
  [74.602027, 16.8438344], // Boys Hostel Road
  [74.6014679, 16.8438902], // Library Road, then College Grounds Road back west
  [74.6011725, 16.8439659],
  [74.6007124, 16.8440607],
  [74.6002807, 16.8440743],
  [74.6000542, 16.8440878],
  [74.5998347, 16.844203],
  [74.5997949, 16.8442066],
];

export const TEST_HEAD_OFFICE: CreateOfficeDto = {
  code: 'TEST-HO',
  name: 'Test Head Office',
  nameMr: 'चाचणी मुख्य कार्यालय',
  zone: 'SANGLI',
  premises: { type: 'Polygon', coordinates: [EDGE] },
  bufferMeters: 0, // Only inside the campus counts.
};

/** Creates the office, or puts its name, shape and buffer back if it is already there. */
export async function upsertTestHeadOffice(offices: OfficesService): Promise<OfficeDto> {
  const { code, ...fields } = TEST_HEAD_OFFICE;
  const existing = (await offices.list()).find((o) => o.code === code);
  if (!existing) return offices.create(TEST_HEAD_OFFICE);
  return offices.update(existing.id, { ...fields, isActive: true, expectedVersion: existing.version });
}
