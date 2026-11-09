/**
 * Creates the first administrator on a new server, which has no other way in: the sample seed is
 * refused in production and staff are otherwise created by an admin. Refuses if any admin exists.
 * The password comes from the environment, so it is never on a command line or in shell history.
 *   ADMIN_INITIAL_PASSWORD=... npm run admin:create -- --code SMK-ADM-001 --name "Name" --phone 9XXXXXXXXX
 */
import '../../shared/config/load-env';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module';
import { StaffAdminService } from '../../modules/staff-admin/staff-admin.service';
import { StaffService } from '../../modules/staff/staff.service';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Role } from '../../shared/auth/roles';

function argument(name: string): string | undefined {
  const at = process.argv.indexOf(`--${name}`);
  return at >= 0 ? process.argv[at + 1] : undefined;
}

async function run(): Promise<void> {
  const employeeCode = argument('code');
  const fullName = argument('name');
  const phone = argument('phone');
  const password = process.env.ADMIN_INITIAL_PASSWORD;
  if (!employeeCode || !fullName || !phone || !password) {
    throw new Error('Pass --code, --name and --phone, and set ADMIN_INITIAL_PASSWORD (10-72 characters).');
  }
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error', 'warn'] });
  try {
    const [admins] = await app.get(StaffService).findPage({ role: Role.ADMIN }, 0, 1);
    if (admins.length > 0) throw new Error('An administrator already exists; nothing was changed.');
    const installer: AuthUser = { staffId: 'installer', role: Role.ADMIN, sessionId: 'installer', homeWardId: null, officeId: null };
    const admin = await app.get(StaffAdminService).create(installer, {
      employeeCode,
      fullName,
      phone,
      role: Role.ADMIN,
      shiftStart: '10:00',
      shiftEnd: '18:00',
      initialPassword: password,
    });
    process.stdout.write(`Administrator ${admin.employeeCode} created.\n`);
  } finally {
    await app.close();
  }
}

run().catch((error: unknown) => {
  process.stderr.write(`${error instanceof Error ? error.message : String(error)}\n`);
  process.exit(1);
});
