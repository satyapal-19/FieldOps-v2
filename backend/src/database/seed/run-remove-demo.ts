/**
 * Takes the demo and field-test data out of use before real staff start (handover):
 *   npm run db:remove-demo              # shows what would change
 *   npm run db:remove-demo -- --apply   # deactivates it
 *
 * Deactivates (never deletes: attendance and audit history keep their references):
 *   - demo staff (DEMO-*) and the field-test hierarchy (SMK-WI-1919, SMK-IN-1919, SMK-WK-1919),
 *     workers first so no manager is left with active reports;
 *   - the demo wards D01-D20 and D1919, the test ward 1919 and the offices DEMO-HQ and TEST-HO.
 * Everything goes through the normal services, so deactivated staff are signed out everywhere.
 * The approximate pilot prabhags (W01-W20) stay: replace their boundaries with the official
 * ones on the Wards and offices page.
 */
import '../../shared/config/load-env';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Role, type StaffRole } from '../../shared/auth/roles';
import { OfficesService } from '../../modules/offices/offices.service';
import { StaffAdminService } from '../../modules/staff-admin/staff-admin.service';
import type { Staff } from '../../modules/staff/entities/staff.entity';
import { StaffService } from '../../modules/staff/staff.service';
import { WardsService } from '../../modules/wards/wards.service';

const TEST_STAFF = ['SMK-WI-1919', 'SMK-IN-1919', 'SMK-WK-1919'];
const DEMO_WARDS = new Set([
  ...Array.from({ length: 20 }, (_, i) => `D${String(i + 1).padStart(2, '0')}`),
  'D1919',
  '1919',
]);
const DEMO_OFFICES = new Set(['DEMO-HQ', 'TEST-HO']);
/** Reports before managers, so the "manager has active reports" rule never blocks a step. */
const ORDER: Record<StaffRole, number> = {
  [Role.WORKER]: 0,
  [Role.INSPECTOR]: 1,
  [Role.OFFICE_STAFF]: 2,
  [Role.WARD_INSPECTOR]: 3,
  [Role.ADMIN]: 4,
};

const isDemoStaff = (code: string) => code.startsWith('DEMO-') || code.startsWith('TST-') || TEST_STAFF.includes(code);

async function run(): Promise<void> {
  const apply = process.argv.includes('--apply');
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error', 'warn'] });
  const out = (line: string) => process.stdout.write(`${line}\n`);
  let failures = 0;
  try {
    const staff = app.get(StaffService);
    const staffAdmin = app.get(StaffAdminService);
    const wards = app.get(WardsService);
    const offices = app.get(OfficesService);

    const [admins] = await staff.findPage({ role: Role.ADMIN, isActive: true }, 0, 50);
    const realAdmin = admins.find((a) => !isDemoStaff(a.employeeCode));
    if (!realAdmin) throw new Error('No active administrator outside the demo data: create one first (npm run admin:create).');
    const actor: AuthUser = { staffId: realAdmin.id, role: Role.ADMIN, sessionId: 'remove-demo', homeWardId: null, officeId: null };

    const people: Staff[] = [];
    for (const search of ['DEMO-', 'TST-', '-1919']) {
      const [rows] = await staff.findPage({ search, isActive: true }, 0, 500);
      people.push(...rows.filter((r) => isDemoStaff(r.employeeCode) && !people.some((p) => p.id === r.id)));
    }
    people.sort((a, b) => ORDER[a.role] - ORDER[b.role]);

    const allWards: Awaited<ReturnType<WardsService['list']>>['items'] = [];
    for (let page = 1; ; page++) {
      const batch = await wards.list(page, 100);
      allWards.push(...batch.items);
      if (page * 100 >= batch.total) break;
    }
    const demoWards = allWards.filter((w) => w.isActive && DEMO_WARDS.has(w.code.toUpperCase()));
    const demoOffices = (await offices.list()).filter((o) => o.isActive && DEMO_OFFICES.has(o.code.toUpperCase()));

    out(apply ? 'Deactivating:' : 'Would deactivate (run again with --apply):');
    for (const p of people) {
      out(`  staff  ${p.employeeCode.padEnd(14)} ${p.role}`);
      if (!apply) continue;
      try {
        await staffAdmin.update(actor, p.id, { expectedVersion: p.version, isActive: false });
      } catch (error) {
        failures++;
        out(`         FAILED: ${error instanceof Error ? error.message : String(error)}`);
      }
    }
    for (const w of demoWards) {
      out(`  ward   ${w.code.padEnd(14)} ${w.name}`);
      if (!apply) continue;
      try {
        await wards.update(w.id, { expectedVersion: w.version, isActive: false });
      } catch (error) {
        failures++;
        out(`         FAILED: ${error instanceof Error ? error.message : String(error)}`);
      }
    }
    for (const o of demoOffices) {
      out(`  office ${o.code.padEnd(14)} ${o.name}`);
      if (!apply) continue;
      try {
        await offices.update(o.id, { expectedVersion: o.version, isActive: false });
      } catch (error) {
        failures++;
        out(`         FAILED: ${error instanceof Error ? error.message : String(error)}`);
      }
    }
    if (people.length + demoWards.length + demoOffices.length === 0) out('  nothing: no active demo or test data');
    if (apply) out(failures ? `${failures} item(s) failed; fix them and run again.` : 'Done.');
  } finally {
    await app.close();
  }
  if (failures) process.exit(1);
}

run().catch((error: unknown) => {
  process.stderr.write(`Remove demo failed: ${error instanceof Error ? error.stack : String(error)}\n`);
  process.exit(1);
});
