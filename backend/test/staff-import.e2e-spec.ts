/**
 * POST /staff/import: spreadsheet rows with codes, created through the normal staff rules.
 */
import { Role } from '../src/shared/auth/roles';
import { bearerFor, createTestApp, insertOffice, insertWard, seedStaff, TestApp } from './helpers';

describe('staff import (e2e)', () => {
  let t: TestApp;
  let admin: string;

  const send = (rows: Record<string, unknown>[], auth = admin) =>
    t.http.post('/api/v1/staff/import').set('Authorization', auth).send({ rows });

  const rows = [
    // A worker before their inspector: the import creates managers first.
    { employeeCode: 'imp-w-1', fullName: 'Worker One', phone: '9700000101', role: 'worker', wardCode: 'i01', reportsToCode: 'IMP-I-1' },
    { employeeCode: 'IMP-I-1', fullName: 'Inspector One', phone: '9700000102', role: 'INSPECTOR', wardCode: 'I01', reportsToCode: 'IMP-WI-1' },
    { employeeCode: 'IMP-WI-1', fullName: 'Ward Inspector', phone: '9700000103', role: 'WARD_INSPECTOR', wardCode: 'I01', reportsToCode: 'IMP-ADM', initialPassword: 'Ward-Inspector-2026!' },
    { employeeCode: 'IMP-OS-1', fullName: 'Office Staff', fullNameMr: 'कार्यालय', phone: '9700000104', role: 'OFFICE_STAFF', officeCode: 'IHQ', reportsToCode: 'IMP-ADM', initialPassword: 'Office-Staff-2026!' },
    { employeeCode: 'IMP-W-2', fullName: 'Bad Ward', phone: '9700000105', role: 'WORKER', wardCode: 'NOPE' },
    { employeeCode: 'IMP-W-3', fullName: 'Bad Phone', phone: '12', role: 'WORKER', wardCode: 'I01', reportsToCode: 'IMP-I-1' },
    { employeeCode: 'IMP-W-4', fullName: 'No Manager', phone: '9700000107', role: 'WORKER', wardCode: 'I01', reportsToCode: 'IMP-MISSING' },
  ];

  beforeAll(async () => {
    t = await createTestApp();
    await seedStaff(t.dataSource, { role: Role.ADMIN, employeeCode: 'IMP-ADM' });
    admin = await bearerFor(t.http, 'IMP-ADM');
    await insertWard(t.dataSource, 'I01');
    await insertOffice(t.dataSource, 'IHQ');
  });

  afterAll(async () => {
    await t.app.close();
  });

  it('creates valid rows in rank order and reports each failed row', async () => {
    const res = await send(rows).expect(200);
    expect(res.body).toMatchObject({ created: 4, existing: 0, failed: 3 });
    const byCode = Object.fromEntries(
      (res.body.results as { employeeCode: string; status: string; reason?: string; staffId?: string }[]).map((r) => [r.employeeCode, r]),
    );
    expect(res.body.results.map((r: { row: number }) => r.row)).toEqual([1, 2, 3, 4, 5, 6, 7]);
    expect(byCode['IMP-W-1'].status).toBe('CREATED');
    expect(byCode['IMP-W-2']).toMatchObject({ status: 'FAILED', reason: 'no ward with code NOPE' });
    expect(byCode['IMP-W-3'].status).toBe('FAILED');
    expect(byCode['IMP-W-4'].reason).toContain('IMP-MISSING');

    const worker = await t.http
      .get(`/api/v1/staff/${byCode['IMP-W-1'].staffId as string}`)
      .set('Authorization', admin)
      .expect(200);
    expect(worker.body).toMatchObject({ role: 'WORKER', reportsToId: byCode['IMP-I-1'].staffId });

    // The imported ward inspector can sign in to the web with the password from the file.
    await t.http.post('/api/v1/auth/login').send({ identifier: 'IMP-WI-1', password: 'Ward-Inspector-2026!' }).expect(200);
  });

  it('is safe to send again: rows on file come back as EXISTS', async () => {
    const res = await send(rows.slice(0, 4)).expect(200);
    expect(res.body).toMatchObject({ created: 0, existing: 4, failed: 0 });
  });

  it('is for admins only, and needs sign-in', async () => {
    const wi = await bearerFor(t.http, 'IMP-WI-1');
    await send(rows, wi).expect(403);
    await t.http.post('/api/v1/staff/import').send({ rows }).expect(401);
  });

  it('refuses an empty or oversized request', async () => {
    await send([]).expect(400);
    await send(Array.from({ length: 501 }, () => rows[0])).expect(400);
  });
});
