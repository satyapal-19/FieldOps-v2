/**
 * Demo data for trials before go-live: one main staff member chosen at run time and ten more
 * demo staff (every role) in one demo ward, with every profile field filled, rosters and a
 * week of placements, open tasks, an office, 20 demo SMKMC prabhags and two holidays.
 *
 * Everything goes through the normal services, so every business rule applies. Safe to run
 * again: it updates what exists. On a production configuration it runs only when the caller
 * passes allowProduction (the runner's --allow-production flag), because it adds demo accounts.
 */
import type { INestApplicationContext } from '@nestjs/common';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Role, type StaffRole } from '../../shared/auth/roles';
import { Clock } from '../../shared/clock/clock';
import { AppConfig } from '../../shared/config/app-config';
import { HolidaysService } from '../../modules/holidays/holidays.service';
import { OfficesService } from '../../modules/offices/offices.service';
import { RostersService } from '../../modules/rosters/rosters.service';
import { StaffAdminService } from '../../modules/staff-admin/staff-admin.service';
import { StaffService } from '../../modules/staff/staff.service';
import type { ListTasksQueryDto } from '../../modules/tasks/dto/task.dto';
import { TasksService } from '../../modules/tasks/tasks.service';
import type { Zone } from '../../modules/wards/wards.policy';
import { WardsService } from '../../modules/wards/wards.service';
import { approximatePrabhags } from './smkmc-wards-data';

export interface DemoOptions {
  /** The main staff member's mobile number (a worker in the demo ward). */
  mainPhone: string;
  mainName: string;
  /** Password for the web roles (admin, ward inspector, office staff); 10+ letters and digits. */
  webPassword: string;
  allowProduction?: boolean;
}

/** Demo ward: about 4.3 km square around Chincholi Bhose, where the field tests ran. */
const DEMO_WARD = { code: 'D1919', lat: 17.7001, lng: 75.3114, halfSide: 0.02 };
/** SMKMC head office, Sangli (same point as the sample seed). */
const HQ = { lat: 16.8529, lng: 74.582, halfSide: 0.0006 };
const SHIFT = { shiftStart: '06:00', shiftEnd: '14:00' };
const OFFICE_SHIFT = { shiftStart: '10:00', shiftEnd: '18:00' };
const DAYS_AHEAD = 7;
const DEPARTMENT = 'Solid Waste Management (demo)';

interface DemoPerson {
  code: string;
  name: string;
  nameMr: string;
  phone: string;
  role: StaffRole;
  /** Code of the manager inside this list; the ADMIN running the seed when absent. */
  reportsTo?: string;
}

/** The ten demo staff; phones 9999999901-910 (fake, never real people). */
export const DEMO_TEAM: DemoPerson[] = [
  { code: 'DEMO-ADM', name: 'Demo Administrator', nameMr: 'डेमो प्रशासक', phone: '9999999901', role: Role.ADMIN },
  { code: 'DEMO-WI', name: 'Demo Ward Inspector', nameMr: 'डेमो प्रभाग निरीक्षक', phone: '9999999902', role: Role.WARD_INSPECTOR },
  { code: 'DEMO-OS', name: 'Demo Office Staff', nameMr: 'डेमो कार्यालय कर्मचारी', phone: '9999999903', role: Role.OFFICE_STAFF },
  { code: 'DEMO-IN1', name: 'Demo Inspector One', nameMr: 'डेमो निरीक्षक एक', phone: '9999999904', role: Role.INSPECTOR, reportsTo: 'DEMO-WI' },
  { code: 'DEMO-IN2', name: 'Demo Inspector Two', nameMr: 'डेमो निरीक्षक दोन', phone: '9999999905', role: Role.INSPECTOR, reportsTo: 'DEMO-WI' },
  { code: 'DEMO-WK1', name: 'Demo Worker One', nameMr: 'डेमो कामगार एक', phone: '9999999906', role: Role.WORKER, reportsTo: 'DEMO-IN1' },
  { code: 'DEMO-WK2', name: 'Demo Worker Two', nameMr: 'डेमो कामगार दोन', phone: '9999999907', role: Role.WORKER, reportsTo: 'DEMO-IN1' },
  { code: 'DEMO-WK3', name: 'Demo Worker Three', nameMr: 'डेमो कामगार तीन', phone: '9999999908', role: Role.WORKER, reportsTo: 'DEMO-IN1' },
  { code: 'DEMO-WK4', name: 'Demo Worker Four', nameMr: 'डेमो कामगार चार', phone: '9999999909', role: Role.WORKER, reportsTo: 'DEMO-IN2' },
  { code: 'DEMO-WK5', name: 'Demo Worker Five', nameMr: 'डेमो कामगार पाच', phone: '9999999910', role: Role.WORKER, reportsTo: 'DEMO-IN2' },
];

const WEB_ROLES: StaffRole[] = [Role.ADMIN, Role.WARD_INSPECTOR, Role.OFFICE_STAFF];

const TASKS = [
  { title: 'Clear garbage point near the bus stand', titleMr: 'बस स्थानकाजवळील कचरा ठिकाण साफ करा', priority: 'URGENT' as const },
  { title: 'Sweep the main market road', titleMr: 'मुख्य बाजार रस्ता झाडा', priority: 'NORMAL' as const },
];

function square(west: number, south: number, east: number, north: number): Record<string, unknown> {
  const ring = [[west, south], [east, south], [east, north], [west, north], [west, south]];
  return { type: 'Polygon', coordinates: [ring] };
}

export async function seedDemoData(app: INestApplicationContext, options: DemoOptions): Promise<Record<string, unknown>> {
  const config = app.get(AppConfig);
  if (config.isProduction && !options.allowProduction) {
    throw new Error('This is a production configuration: pass --allow-production to add demo accounts.');
  }
  const wards = app.get(WardsService);
  const offices = app.get(OfficesService);
  const holidays = app.get(HolidaysService);
  const staff = app.get(StaffService);
  const staffAdmin = app.get(StaffAdminService);
  const rosters = app.get(RostersService);
  const tasks = app.get(TasksService);
  const clock = app.get(Clock);

  const [admins] = await staff.findPage({ role: Role.ADMIN, isActive: true }, 0, 1);
  if (!admins[0]) throw new Error('No active administrator: create the first one before the demo seed.');
  const admin: AuthUser = { staffId: admins[0].id, role: Role.ADMIN, sessionId: 'seed', homeWardId: null, officeId: null };

  // Wards: 20 demo SMKMC prabhags (codes D01-D20, so real wards are never touched) + the demo ward.
  const allWards = (await wards.list(1, 500)).items;
  const upsertWard = async (def: { code: string; name: string; nameMr: string; zone: Zone; boundary: Record<string, unknown> }) => {
    const existing = allWards.find((w) => w.code === def.code);
    if (!existing) return wards.create(def);
    return wards.update(existing.id, { name: def.name, nameMr: def.nameMr, zone: def.zone, boundary: def.boundary, expectedVersion: existing.version });
  };
  for (const w of approximatePrabhags()) {
    await upsertWard({ ...w, code: w.code.replace(/^W/, 'D'), name: `${w.name} (demo)`, nameMr: `${w.nameMr} (डेमो)` });
  }
  const { lat, lng, halfSide } = DEMO_WARD;
  const ward = await upsertWard({
    code: DEMO_WARD.code,
    name: 'Demo Ward 1919 (Chincholi Bhose)',
    nameMr: 'डेमो प्रभाग १९१९ (चिंचोली भोसे)',
    zone: 'SANGLI', // Every ward needs a zone; this test ward lies outside the corporation.
    boundary: square(lng - halfSide, lat - halfSide, lng + halfSide, lat + halfSide),
  });

  // Office for the office staff.
  const officeDef = {
    code: 'DEMO-HQ',
    name: 'SMKMC Head Office (demo)',
    nameMr: 'सांगली मिरज कुपवाड महानगरपालिका मुख्य कार्यालय (डेमो)',
    zone: 'SANGLI' as Zone,
    premises: square(HQ.lng - HQ.halfSide, HQ.lat - HQ.halfSide, HQ.lng + HQ.halfSide, HQ.lat + HQ.halfSide),
    bufferMeters: 100,
  };
  const office = (await offices.list()).find((o) => o.code === officeDef.code) ?? (await offices.create(officeDef));

  // Staff: every profile field filled.
  const ids = new Map<string, string>();
  const people: DemoPerson[] = [
    ...DEMO_TEAM,
    { code: 'DEMO-MAIN', name: options.mainName, nameMr: 'मुख्य डेमो कामगार', phone: options.mainPhone, role: Role.WORKER, reportsTo: 'DEMO-IN1' },
  ];
  const findByCode = async (code: string) => (await staff.findPage({ search: code }, 0, 5))[0].find((r) => r.employeeCode === code) ?? null;
  for (const p of people) {
    const isOffice = p.role === Role.OFFICE_STAFF;
    const fields = {
      fullName: p.name,
      fullNameMr: p.nameMr,
      phone: p.phone,
      homeWardId: p.role === Role.ADMIN || isOffice ? null : ward.id,
      officeId: isOffice ? office.id : null,
      reportsToId: p.reportsTo ? ids.get(p.reportsTo)! : p.role === Role.ADMIN ? null : admin.staffId,
      department: isOffice ? 'Administration (demo)' : DEPARTMENT,
      ...(isOffice || p.role === Role.ADMIN ? OFFICE_SHIFT : SHIFT),
    };
    const existing = await findByCode(p.code);
    const saved = existing
      ? await staffAdmin.update(admin, existing.id, { expectedVersion: existing.version, ...fields })
      : await staffAdmin.create(admin, {
          employeeCode: p.code,
          role: p.role,
          ...fields,
          homeWardId: fields.homeWardId ?? undefined,
          officeId: fields.officeId ?? undefined,
          reportsToId: fields.reportsToId ?? undefined,
          ...(WEB_ROLES.includes(p.role) ? { initialPassword: options.webPassword } : {}),
        });
    ids.set(p.code, saved.id);
  }

  // Rosters: each worker under their inspector, then a week of daily placements.
  const workers = people.filter((p) => p.role === Role.WORKER);
  const rosterList = (await rosters.listRosters(admin, { wardId: ward.id, page: 1, pageSize: 100 })).items;
  for (const w of workers) {
    if (!rosterList.some((r) => r.workerId === ids.get(w.code))) {
      await rosters.createRoster(admin, { workerId: ids.get(w.code)!, inspectorId: ids.get(w.reportsTo!)! });
    }
  }
  const wardActor: AuthUser = { staffId: ids.get('DEMO-WI')!, role: Role.WARD_INSPECTOR, sessionId: 'seed', homeWardId: ward.id, officeId: null };
  let placements = 0;
  const istStartMs = clock.now().getTime() + 330 * 60_000;
  for (let day = 0; day <= DAYS_AHEAD; day++) {
    const date = new Date(istStartMs + day * 86_400_000).toISOString().slice(0, 10);
    try {
      placements += (await rosters.generate(wardActor, date)).created;
    } catch {
      break; // Past the roster rule's plan-ahead limit.
    }
  }

  // Tasks: two open tasks per worker, due tomorrow, at points inside the demo ward.
  let tasksCreated = 0;
  const due = new Date(clock.now().getTime() + 30 * 3_600_000).toISOString();
  for (const [i, w] of workers.entries()) {
    const inspector: AuthUser = { staffId: ids.get(w.reportsTo!)!, role: Role.INSPECTOR, sessionId: 'seed', homeWardId: ward.id, officeId: null };
    const existing = await tasks.list(inspector, {
      assignedToId: ids.get(w.code)!,
      page: 1,
      pageSize: 100,
    } as ListTasksQueryDto);
    if (existing.items.some((t) => t.title === TASKS[0].title)) continue; // Already seeded.
    for (const [j, t] of TASKS.entries()) {
      await tasks.create(inspector, {
        ...t,
        description: `${t.title}. Photo before and after. (demo)`,
        assignedToId: ids.get(w.code)!,
        dueAt: due,
        locationLat: lat - 0.01 + i * 0.003,
        locationLng: lng - 0.01 + j * 0.008,
        locationLabel: `Demo spot ${i + 1}-${j + 1}`,
      });
      tasksCreated++;
    }
  }

  // Holidays (gazette): Christmas 2026 and Republic Day 2027.
  let holidaysCreated = 0;
  for (const h of [
    { date: '2026-12-25', name: 'Christmas', nameMr: 'नाताळ' },
    { date: '2027-01-26', name: 'Republic Day', nameMr: 'प्रजासत्ताक दिन' },
  ]) {
    const year = Number(h.date.slice(0, 4));
    if (!(await holidays.list(year)).some((x) => x.date === h.date)) {
      await holidays.create({ ...h, holidayType: 'GAZETTE' });
      holidaysCreated++;
    }
  }

  return {
    demoWard: { id: ward.id, code: ward.code },
    demoPrabhags: 20,
    office: office.code,
    staff: people.map((p) => ({ code: p.code, role: p.role, phone: p.phone, signIn: WEB_ROLES.includes(p.role) ? 'password' : 'OTP' })),
    placementsCreated: placements,
    tasksCreated,
    holidaysCreated,
  };
}
