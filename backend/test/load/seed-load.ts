/**
 * Fills the TEST database with 4,000 staff placed for today (20 wards), on a shift starting now,
 * and writes the sign-in list k6 reads. Wipes the test database first; refuses any other.
 */
import '../../src/shared/config/load-env';
import 'reflect-metadata';
import { randomUUID } from 'node:crypto';
import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { NestFactory } from '@nestjs/core';
import { DataSource } from 'typeorm';
import { AppModule } from '../../src/app.module';
import { approximatePrabhags } from '../../src/database/seed/smkmc-wards-data';
import { DailyAssignment } from '../../src/modules/rosters/entities/daily-assignment.entity';
import { Staff } from '../../src/modules/staff/entities/staff.entity';
import { Ward } from '../../src/modules/wards/entities/ward.entity';
import { Role, type StaffRole } from '../../src/shared/auth/roles';
import { resetDatabase } from '../helpers';

const TOTAL = 4000;
const INSPECTORS_PER_WARD = 8;
const IST_MS = 330 * 60_000;

function hhmm(at: Date): string {
  return at.toISOString().slice(11, 16);
}

async function insertAll<T extends object>(ds: DataSource, entity: new () => T, rows: T[]): Promise<void> {
  for (let i = 0; i < rows.length; i += 200) {
    await ds.getRepository(entity).insert(rows.slice(i, i + 200) as never);
  }
}

async function run(): Promise<void> {
  if (process.env.NODE_ENV !== 'test') throw new Error('The load seed only runs with NODE_ENV=test.');
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error', 'warn'] });
  const ds = app.get(DataSource);
  await ds.runMigrations();
  await resetDatabase(ds);

  const now = new Date();
  const istNow = new Date(now.getTime() + IST_MS);
  const today = istNow.toISOString().slice(0, 10);
  const shiftStart = hhmm(istNow);
  const shiftEnd = hhmm(new Date(istNow.getTime() + 8 * 3_600_000));
  const joined = new Date(now.getTime() - 30 * 86_400_000);
  let phone = 6_100_000_000;

  const person = (employeeCode: string, role: StaffRole, homeWardId: string | null, reportsToId: string | null): Staff => ({
    id: randomUUID(),
    employeeCode,
    fullName: `Load ${employeeCode}`,
    fullNameMr: null,
    phone: String(phone++),
    role,
    homeWardId,
    officeId: null,
    reportsToId,
    department: 'Load test',
    shiftStart,
    shiftEnd,
    passwordHash: null,
    failedLogins: 0,
    lockedUntil: null,
    isActive: true,
    deactivatedAt: null,
    version: 1,
    createdAt: joined,
    updatedAt: joined,
  });

  const placement = (s: Staff, wardId: string, wardInspectorId: string, inspectorId: string): DailyAssignment =>
    ({
      id: randomUUID(),
      clientUuid: null,
      shiftDate: today,
      staffId: s.id,
      staffRole: s.role,
      wardId,
      wardInspectorId,
      inspectorId,
      assignmentMode: 'STANDING_ROSTER',
      isApproved: true,
      approvedById: wardInspectorId,
      approvedAt: joined,
      assignedById: wardInspectorId,
      version: 1,
      createdAt: joined,
      updatedAt: joined,
    }) as DailyAssignment;

  const grid = approximatePrabhags();
  const wards: Ward[] = grid.map((g) => ({
    id: randomUUID(),
    code: g.code,
    name: g.name,
    nameMr: g.nameMr,
    zone: g.zone,
    boundaryGeojson: JSON.stringify(g.boundary),
    isActive: true,
    version: 1,
    createdAt: joined,
    updatedAt: joined,
  }));
  await insertAll(ds, Ward, wards);

  const admin = person('LT-ADM', Role.ADMIN, null, null);
  const managers: Staff[] = [admin];
  const field: Staff[] = [];
  const placements: DailyAssignment[] = [];
  const users: { code: string; lat: number; lng: number }[] = [];
  const workersPerWard = Math.floor((TOTAL - 1 - wards.length * (1 + INSPECTORS_PER_WARD)) / wards.length);

  const spare = (TOTAL - 1 - wards.length * (1 + INSPECTORS_PER_WARD)) % wards.length;
  wards.forEach((ward, w) => {
    const ring = (grid[w].boundary as { coordinates: number[][][] }).coordinates[0];
    const lng = (ring[0][0] + ring[2][0]) / 2;
    const lat = (ring[0][1] + ring[2][1]) / 2;
    const wi = person(`LT-WI-${w}`, Role.WARD_INSPECTOR, ward.id, admin.id);
    managers.push(wi);
    const inspectors = Array.from({ length: INSPECTORS_PER_WARD }, (_, i) => {
      const inspector = person(`LT-IN-${w}-${i}`, Role.INSPECTOR, ward.id, wi.id);
      field.push(inspector);
      placements.push(placement(inspector, ward.id, wi.id, inspector.id));
      return inspector;
    });
    const extra = w < spare ? 1 : 0; // Reaches exactly TOTAL when it does not divide evenly.
    for (let k = 0; k < workersPerWard + extra; k++) {
      const inspector = inspectors[k % INSPECTORS_PER_WARD];
      const worker = person(`LT-WK-${w}-${k}`, Role.WORKER, ward.id, inspector.id);
      field.push(worker);
      placements.push(placement(worker, ward.id, wi.id, inspector.id));
      users.push({ code: worker.employeeCode, lat, lng });
    }
  });
  // Managers first: reports_to must exist before the people who report to them.
  await insertAll(ds, Staff, managers);
  await insertAll(ds, Staff, field);
  await insertAll(ds, DailyAssignment, placements);
  await app.close();

  const dir = join(process.cwd(), 'storage', 'load');
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, 'users.json'), JSON.stringify(users));
  process.stdout.write(
    `Seeded ${managers.length + field.length} staff, ${users.length} workers, shift ${shiftStart}-${shiftEnd} IST\n`,
  );
}

run().catch((error: unknown) => {
  process.stderr.write(`Load seed failed: ${error instanceof Error ? error.stack : String(error)}\n`);
  process.exit(1);
});
