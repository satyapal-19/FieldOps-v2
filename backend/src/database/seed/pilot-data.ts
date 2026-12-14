/**
 * Test data for trying the app in the field: approximate SMKMC prabhags, a test ward around a
 * chosen village, and one real tester with an inspector and ward inspector above them. Those two
 * are placeholders unless real people are named for them too.
 *
 * NOT official limits. The 20 prabhags are approximate (see smkmc-wards-data.ts),
 * replaced through PATCH /wards/:id when official GeoJSON arrives. Safe to run again: it updates
 * what exists. Never runs in production.
 */
import { readFileSync } from 'node:fs';
import type { INestApplicationContext } from '@nestjs/common';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Role, type StaffRole } from '../../shared/auth/roles';
import { Clock } from '../../shared/clock/clock';
import { AppConfig } from '../../shared/config/app-config';
import { FaceEnrolmentService } from '../../modules/face/face-enrolment.service';
import { ConsentRecords } from '../../modules/privacy/consent-records';
import { RostersService } from '../../modules/rosters/rosters.service';
import { StaffAdminService } from '../../modules/staff-admin/staff-admin.service';
import { StaffService } from '../../modules/staff/staff.service';
import type { Zone } from '../../modules/wards/wards.policy';
import { WardsService } from '../../modules/wards/wards.service';
import { approximatePrabhags } from './smkmc-wards-data';

export interface PilotPerson {
  name: string;
  phone: string;
}

export interface PilotOptions {
  testerName: string;
  testerPhone: string;
  /** Real people for the two supervisor roles; placeholders when absent. */
  inspector?: PilotPerson;
  wardInspector?: PilotPerson;
  /** JPEG to enrol for the tester; skipped when absent or the tester is already enrolled. */
  photoPath?: string;
}

/** Test ward: a square of about 4.3 km around Chincholi Bhose, Pandharpur taluka (OSM village point). */
const TEST_WARD = { code: '1919', lat: 17.7001, lng: 75.3114, halfSide: 0.02 };

const SHIFT = { shiftStart: '06:00', shiftEnd: '22:00' };
/** Placements are generated this many days ahead, within the roster rule's limit. */
const DAYS_AHEAD = 7;

function square(west: number, south: number, east: number, north: number): Record<string, unknown> {
  const ring = [
    [west, south],
    [east, south],
    [east, north],
    [west, north],
    [west, south],
  ];
  return { type: 'Polygon', coordinates: [ring] };
}

export async function seedPilotData(app: INestApplicationContext, options: PilotOptions): Promise<Record<string, unknown>> {
  const config = app.get(AppConfig);
  if (config.isProduction) throw new Error('The pilot seed never runs in production.');

  const wards = app.get(WardsService);
  const staff = app.get(StaffService);
  const staffAdmin = app.get(StaffAdminService);
  const rosters = app.get(RostersService);
  const enrolment = app.get(FaceEnrolmentService);
  const clock = app.get(Clock);

  const find = async (code: string) => {
    const [rows] = await staff.findPage({ search: code }, 0, 5);
    return rows.find((r) => r.employeeCode === code) ?? null;
  };
  const adminRow = await find('SMK-ADM-001');
  if (!adminRow) throw new Error('Run the sample seed first (npm run db:seed:dev): no administrator found.');
  const admin: AuthUser = { staffId: adminRow.id, role: Role.ADMIN, sessionId: 'seed', homeWardId: null, officeId: null };

  const upsertWard = async (def: { code: string; name: string; nameMr: string; zone: Zone; boundary: Record<string, unknown> }) => {
    const existing = (await wards.list(1, 200)).items.find((w) => w.code === def.code);
    if (!existing) return wards.create(def);
    return wards.update(existing.id, {
      name: def.name,
      nameMr: def.nameMr,
      zone: def.zone,
      boundary: def.boundary,
      expectedVersion: existing.version,
    });
  };
  const grid = approximatePrabhags();
  for (const def of grid) await upsertWard(def);

  const { lat, lng, halfSide } = TEST_WARD;
  const testWard = await upsertWard({
    code: TEST_WARD.code,
    name: 'Test Ward 1919 (Chincholi Bhose)',
    nameMr: 'चाचणी प्रभाग १९१९ (चिंचोली भोसे)',
    zone: 'SANGLI', // Every ward needs one of the three zones; this test ward lies outside them.
    boundary: square(lng - halfSide, lat - halfSide, lng + halfSide, lat + halfSide),
  });

  const upsertStaff = async (code: string, fullName: string, phone: string, role: StaffRole, reportsToId: string, password?: string) => {
    // The phone identifies a real person: they keep their record (face, consent, history) when
    // their role changes. Otherwise the record with this code is reused while it has this role.
    const codeHolder = await find(code);
    const existing = (await staff.findByPhone(phone)) ?? (codeHolder?.role === role ? codeHolder : null);
    if (existing) {
      if (existing.role !== role && existing.homeWardId !== testWard.id) {
        throw new Error(`${phone} already belongs to ${existing.employeeCode} (${existing.role}) outside the test ward.`);
      }
      return staffAdmin.update(admin, existing.id, {
        expectedVersion: existing.version,
        fullName,
        phone,
        ...SHIFT,
        ...(existing.role !== role || existing.reportsToId !== reportsToId ? { role, reportsToId } : {}),
      });
    }
    // The code's first holder now has another role, so this person takes a code from their phone.
    const employeeCode = codeHolder ? `${code}-${phone.slice(-4)}` : code;
    return staffAdmin.create(admin, {
      employeeCode,
      fullName,
      phone,
      role,
      homeWardId: testWard.id,
      reportsToId,
      department: 'Pilot test',
      ...SHIFT,
      ...(password ? { initialPassword: password } : {}),
    });
  };
  const wardLead = options.wardInspector ?? { name: 'Test Ward Inspector 1919', phone: '6000019191' };
  const squadLead = options.inspector ?? { name: 'Test Inspector 1919', phone: '6000019192' };
  const wardInspector = await upsertStaff('SMK-WI-1919', wardLead.name, wardLead.phone, Role.WARD_INSPECTOR, admin.staffId, config.seedWebPassword || undefined);
  const inspector = await upsertStaff('SMK-IN-1919', squadLead.name, squadLead.phone, Role.INSPECTOR, wardInspector.id);
  const tester = await upsertStaff('SMK-WK-1919', options.testerName, options.testerPhone, Role.WORKER, inspector.id);

  const existingRoster = (await rosters.listRosters(admin, { wardId: testWard.id, page: 1, pageSize: 50 })).items.find(
    (r) => r.workerId === tester.id,
  );
  if (!existingRoster) {
    await rosters.createRoster(admin, { workerId: tester.id, inspectorId: inspector.id });
  } else if (existingRoster.inspectorId !== inspector.id || !existingRoster.isActive) {
    await rosters.updateRoster(admin, existingRoster.id, {
      expectedVersion: existingRoster.version,
      inspectorId: inspector.id,
      isActive: true,
    });
  }

  const wardActor: AuthUser = { staffId: wardInspector.id, role: Role.WARD_INSPECTOR, sessionId: 'seed', homeWardId: testWard.id, officeId: null };
  let placements = 0;
  const startMs = clock.now().getTime() + 330 * 60_000; // IST calendar day
  for (let day = 0; day <= DAYS_AHEAD; day++) {
    const date = new Date(startMs + day * 86_400_000).toISOString().slice(0, 10);
    try {
      placements += (await rosters.generate(wardActor, date)).created;
    } catch {
      break; // Past the roster rule's plan-ahead limit.
    }
  }

  let enrolled = (await enrolment.list(admin, tester.id)).items.length;
  // Only the tester can agree to the privacy notice: sign in once in the app, accept it there,
  // then run this again to enrol the photo.
  const consent = await app.get(ConsentRecords).hasAccepted(tester.id);
  if (options.photoPath && enrolled === 0 && consent) {
    await enrolment.enrol(admin, tester.id, readFileSync(options.photoPath));
    enrolled = 1;
  }

  return {
    prabhags: grid.length,
    testWard: { id: testWard.id, code: testWard.code },
    team: [wardInspector, inspector, tester].map((p) => ({ role: p.role, employeeCode: p.employeeCode, fullName: p.fullName, phone: p.phone })),
    placementsCreated: placements,
    faceTemplates: enrolled,
    privacyNoticeAccepted: consent,
  };
}
