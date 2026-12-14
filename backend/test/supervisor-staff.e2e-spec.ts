/** Supervisors add workers under them, and ward inspectors make inspectors out of workers. */
import { AttendanceJobsService } from '../src/modules/attendance/attendance-jobs.service';
import { AttendanceLog } from '../src/modules/attendance/entities/attendance-log.entity';
import { DailyAssignment } from '../src/modules/rosters/entities/daily-assignment.entity';
import { StandingRoster } from '../src/modules/rosters/entities/standing-roster.entity';
import { Staff } from '../src/modules/staff/entities/staff.entity';
import { Role, type StaffRole } from '../src/shared/auth/roles';
import { Clock, FixedClock } from '../src/shared/clock/clock';
import { bearerFor, createTestApp, insertWard, seedStaff, TestApp } from './helpers';

const TODAY = '2026-11-02';
const TOMORROW = '2026-11-03';

describe('supervisors register workers (e2e)', () => {
  let t: TestApp;
  let http: TestApp['http'];
  let w1: string;
  const clock = new FixedClock(`${TODAY}T04:30:00Z`); // 10:00 IST, shift began 06:00
  const s: Record<string, Staff> = {};
  const tok: Record<string, string> = {};

  beforeAll(async () => {
    t = await createTestApp((b) => b.overrideProvider(Clock).useValue(clock));
    http = t.http;
    w1 = await insertWard(t.dataSource, 'SV1');
    const w2 = await insertWard(t.dataSource, 'SV2');
    const people: [string, StaffRole, string | null, string | null][] = [
      ['ADM', Role.ADMIN, null, null],
      ['WI1', Role.WARD_INSPECTOR, w1, 'ADM'],
      ['WI2', Role.WARD_INSPECTOR, w2, 'ADM'],
      ['IN1', Role.INSPECTOR, w1, 'WI1'],
      ['IN2', Role.INSPECTOR, w2, 'WI2'],
      ['WK1', Role.WORKER, w1, 'IN1'],
    ];
    for (const [key, role, homeWardId, manager] of people) {
      s[key] = await seedStaff(t.dataSource, {
        role,
        employeeCode: `SV-${key}`,
        homeWardId,
        reportsToId: manager ? s[manager].id : null,
        createdAt: new Date('2026-10-01T00:00:00Z'),
      });
      tok[key] = await bearerFor(http, `SV-${key}`);
    }
    // WK1 is in IN1's squad; today and tomorrow are planned already.
    await http
      .post('/api/v1/rosters/standing')
      .set('Authorization', tok.WI1)
      .send({ workerId: s.WK1.id, inspectorId: s.IN1.id })
      .expect(201);
    for (const date of [TODAY, TOMORROW]) {
      await http
        .post('/api/v1/assignments/generate')
        .set('Authorization', tok.WI1)
        .send({ date })
        .expect(200);
    }
  });

  afterAll(async () => {
    await t?.app.close();
  });

  let seq = 0;
  const details = (over: Record<string, unknown> = {}) => {
    seq += 1;
    return {
      employeeCode: `NEW-${seq}`,
      fullName: `New Worker ${seq}`,
      phone: `96${String(10_000_000 + seq).slice(-8)}`,
      ...over,
    };
  };
  const register = (who: string, body: Record<string, unknown>) =>
    http.post('/api/v1/staff/workers').set('Authorization', tok[who]).send(body);
  const promote = (who: string, id: string, expectedVersion = 1) =>
    http
      .post(`/api/v1/staff/${id}/make-inspector`)
      .set('Authorization', tok[who])
      .send({ expectedVersion });
  const inbox = async (who: string): Promise<string[]> =>
    (
      await http.get('/api/v1/notifications').set('Authorization', tok[who]).expect(200)
    ).body.items.map((n: { title: string }) => n.title);
  const placements = (staffId: string) =>
    t.dataSource
      .getRepository(DailyAssignment)
      .find({ where: { staffId }, order: { shiftDate: 'ASC' } });

  it('needs a supervisor', async () => {
    await http.post('/api/v1/staff/workers').send(details()).expect(401);
    await register('WK1', details()).expect(403);
    await register('ADM', details()).expect(403); // admins use POST /staff
    await http.post(`/api/v1/staff/${s.WK1.id}/make-inspector`).send({}).expect(401);
    await promote('IN1', s.WK1.id).expect(403);
  });

  it('an inspector adds a worker who is in the squad and placed at once', async () => {
    const res = await register('IN1', details({ fullNameMr: 'नवीन कामगार' })).expect(201);
    expect(res.body.placedToday).toBe(true);
    expect(res.body.staff).toMatchObject({
      role: 'WORKER',
      homeWardId: w1,
      reportsToId: s.IN1.id,
      shiftStart: '06:00',
      isActive: true,
      hasPassword: false,
    });
    const id = res.body.staff.id as string;
    const label = `${res.body.staff.fullName} (${res.body.staff.employeeCode})`;
    const rows = await placements(id);
    expect(rows.map((r) => [r.shiftDate, r.inspectorId, Boolean(r.isApproved)])).toEqual([
      [TODAY, s.IN1.id, true],
      [TOMORROW, s.IN1.id, true],
    ]);
    expect(
      await t.dataSource.getRepository(StandingRoster).countBy({ workerId: id, isActive: true }),
    ).toBe(1);
    await bearerFor(http, res.body.staff.employeeCode); // can sign in

    expect(await inbox('ADM')).toContain(`New worker: ${label}`);
    expect(await inbox('WI1')).toContain(`Enrol the face of ${label}`);
    expect(await inbox('WI2')).toEqual([]);
  });

  it('refuses fields only the server may decide', async () => {
    await register('IN1', details({ role: 'ADMIN' })).expect(400);
    await register('IN1', details({ homeWardId: w1 })).expect(400);
    await register('IN1', details({ initialPassword: 'Some-Password-1' })).expect(400);
  });

  it('an inspector cannot add to another squad', async () => {
    await register('IN1', details({ inspectorId: s.IN2.id })).expect(403);
  });

  it('a ward inspector names an inspector of their own ward', async () => {
    const missing = await register('WI1', details()).expect(422);
    expect(missing.body.details.field).toBe('inspectorId');
    await register('WI1', details({ inspectorId: s.IN2.id })).expect(422);
    await register('WI1', details({ inspectorId: s.WK1.id })).expect(422);
    const res = await register('WI1', details({ inspectorId: s.IN1.id, shiftStart: '07:00' }));
    expect(res.status).toBe(201);
    expect(res.body.staff).toMatchObject({ reportsToId: s.IN1.id, shiftStart: '07:00' });
  });

  it('an inspector without a placement today: the worker waits for the day plan', async () => {
    const res = await register('IN2', details()).expect(201);
    expect(res.body.placedToday).toBe(false);
    await http
      .post('/api/v1/assignments/generate')
      .set('Authorization', tok.WI2)
      .send({ date: TODAY })
      .expect(200);
    expect(await placements(res.body.staff.id)).toHaveLength(1);
  });

  it('a taken phone or code saves nothing at all', async () => {
    const rosters = await t.dataSource.getRepository(StandingRoster).count();
    const res = await register('IN1', details({ phone: s.WK1.phone })).expect(409);
    expect(res.body.code).toBe('STAFF_IDENTITY_TAKEN');
    expect(await t.dataSource.getRepository(StandingRoster).count()).toBe(rosters);
  });

  it('nobody is absent from a shift that began before they were added', async () => {
    const added = await register('IN1', details()).expect(201);
    clock.set(`${TODAY}T08:45:00Z`); // 14:15 IST: the shift is over
    await t.app.get(AttendanceJobsService).closeDays();
    const logs = t.dataSource.getRepository(AttendanceLog);
    expect(await logs.countBy({ staffId: added.body.staff.id })).toBe(0);
    expect(await logs.countBy({ staffId: s.WK1.id, status: 'ABSENT' })).toBe(1);
  });

  describe('make inspector', () => {
    it('is for workers of the own ward, with the version last read', async () => {
      await promote('WI2', s.WK1.id).expect(404);
      await promote('WI1', s.IN1.id).expect(422);
      await promote('WI1', s.WK1.id, 9).expect(409);
    });

    it('moves the reporting line, squad and placements, and tells the admins', async () => {
      const res = await promote('WI1', s.WK1.id).expect(200);
      expect(res.body).toMatchObject({ role: 'INSPECTOR', reportsToId: s.WI1.id, homeWardId: w1 });
      const rows = await placements(s.WK1.id);
      expect(rows.map((r) => [r.staffRole, r.inspectorId])).toEqual([
        ['INSPECTOR', s.WK1.id],
        ['INSPECTOR', s.WK1.id],
      ]);
      expect(
        await t.dataSource
          .getRepository(StandingRoster)
          .countBy({ workerId: s.WK1.id, isActive: true }),
      ).toBe(0);
      expect(await inbox('ADM')).toContain('New inspector: Test SV-WK1 (SV-WK1)');

      // The old session ended; signed in again they lead a team at once.
      await register('WK1', details()).expect(401);
      tok.WK1 = await bearerFor(http, 'SV-WK1');
      const added = await register('WK1', details()).expect(201);
      expect(added.body).toMatchObject({ placedToday: true, staff: { reportsToId: s.WK1.id } });
    });
  });
});
