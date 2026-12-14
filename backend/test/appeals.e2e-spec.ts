/** The appeal path: a worker the system failed asks for a correction, and somebody must answer in time. */
import { randomUUID } from 'node:crypto';
import { AttendanceJobsService } from '../src/modules/attendance/attendance-jobs.service';
import { AttendanceLog } from '../src/modules/attendance/entities/attendance-log.entity';
import { LeaveService } from '../src/modules/leave/leave.service';
import type { Staff } from '../src/modules/staff/entities/staff.entity';
import { AuditLog } from '../src/shared/audit/audit-log.entity';
import { Role, type StaffRole } from '../src/shared/auth/roles';
import { Clock, FixedClock } from '../src/shared/clock/clock';
import { bearerFor, createTestApp, insertWard, seedStaff, TestApp } from './helpers';

const DAY = '2026-11-02';

describe('appeals with a time limit (e2e)', () => {
  let t: TestApp;
  let http: TestApp['http'];
  const clock = new FixedClock(`${DAY}T01:00:00Z`); // 06:30 IST
  const s: Record<string, Staff> = {};
  const tok: Record<string, string> = {};

  const signIn = async () => {
    for (const key of Object.keys(s)) tok[key] = await bearerFor(http, `AP-${key}`);
  };

  beforeAll(async () => {
    t = await createTestApp((b) => b.overrideProvider(Clock).useValue(clock));
    http = t.http;
    const w1 = await insertWard(t.dataSource, 'AP1');
    const people: [string, StaffRole, string | null, string | null][] = [
      ['ADM', Role.ADMIN, null, null],
      ['WI1', Role.WARD_INSPECTOR, w1, 'ADM'],
      ['IN1', Role.INSPECTOR, w1, 'WI1'],
      ['WK1', Role.WORKER, w1, 'IN1'],
      ['WK2', Role.WORKER, w1, 'IN1'],
    ];
    for (const [key, role, homeWardId, manager] of people) {
      s[key] = await seedStaff(t.dataSource, {
        role,
        employeeCode: `AP-${key}`,
        homeWardId,
        reportsToId: manager ? s[manager].id : null,
        createdAt: new Date('2026-10-01T00:00:00Z'),
      });
    }
    await signIn();
  });

  afterAll(async () => {
    await t?.app.close();
  });

  const appeal = (who: string, over: Record<string, unknown> = {}) =>
    http
      .post('/api/v1/regularizations')
      .set('Authorization', tok[who])
      .send({
        clientUuid: randomUUID(),
        attendanceDate: DAY,
        reasonType: 'FACE_NOT_MATCHED',
        explanation: '06:25 check-in: the face did not match, three times.',
        ...over,
      });
  const list = async (who: string, query: string) =>
    (
      await http
        .get(`/api/v1/regularizations?${query}`)
        .set('Authorization', tok[who])
        .expect(200)
    ).body as { total: number; items: { id: string; isOverdue: boolean; staffId: string }[] };
  const inbox = async (who: string): Promise<string[]> =>
    (
      await http.get('/api/v1/notifications').set('Authorization', tok[who]).expect(200)
    ).body.items.map((n: { title: string }) => n.title);
  const escalate = () => t.app.get(LeaveService).escalateOverdue();

  let worker: { id: string; version: number };

  it('a worker can appeal on the day itself; the inspector is told and has a day to answer', async () => {
    const res = await appeal('WK1').expect(201);
    worker = res.body;
    expect(res.body).toMatchObject({
      reasonType: 'FACE_NOT_MATCHED',
      dueAt: '2026-11-03T01:00:00.000Z',
      isOverdue: false,
      escalatedAt: null,
    });
    expect(await inbox('IN1')).toEqual(['Attendance correction to review: Test AP-WK1']);
    expect(await inbox('WI1')).toEqual([]);
    expect(await escalate()).toBe('passed up 0 overdue corrections');
  });

  it('accepts a failed GPS fix as a reason and leaves own requests out of the review list', async () => {
    await appeal('IN1', { reasonType: 'GPS_FAILED' }).expect(201);
    expect((await list('IN1', 'status=PENDING')).total).toBe(2);
    const review = await list('IN1', 'status=PENDING&toReview=true');
    expect(review.items.map((r) => r.staffId)).toEqual([s.WK1.id]);
  });

  it('past the limit it goes to the next senior, once, and shows as overdue', async () => {
    clock.set('2026-11-03T01:00:00Z');
    await signIn();
    expect((await list('WI1', 'overdue=true&toReview=true')).total).toBe(2);
    expect(await escalate()).toBe('passed up 2 overdue corrections');
    expect(await escalate()).toBe('passed up 0 overdue corrections');

    const overdue = `Overdue: attendance correction for ${DAY}`;
    const count = async (who: string) => (await inbox(who)).filter((x) => x === overdue).length;
    expect(await count('WI1')).toBe(2); // the worker's as next senior, the inspector's as manager
    expect(await count('ADM')).toBe(1); // only the inspector's own appeal goes that far
    expect(await count('IN1')).toBe(1);
    expect(await count('WK1')).toBe(0);
    expect(
      await t.dataSource
        .getRepository(AuditLog)
        .countBy({ action: 'REGULARIZATION_ESCALATED', entityId: worker.id }),
    ).toBe(1);
  });

  it('the answer reaches the worker, and a reviewer who had it open is not turned away', async () => {
    await http
      .post(`/api/v1/regularizations/${worker.id}/review`)
      .set('Authorization', tok.WI1)
      .send({ expectedVersion: worker.version, decision: 'APPROVED', note: 'Seen at work' })
      .expect(200);
    expect(await inbox('WK1')).toEqual([`Attendance correction for ${DAY} approved`]);
    expect((await list('WI1', 'overdue=true&toReview=true')).total).toBe(1);
  });

  it('an approval counts even when nobody had placed the worker that day', async () => {
    const logs = t.dataSource.getRepository(AttendanceLog);
    expect(await logs.countBy({ staffId: s.WK1.id })).toBe(0);
    await t.app.get(AttendanceJobsService).closeDays();
    expect(await logs.findOneByOrFail({ staffId: s.WK1.id })).toMatchObject({
      attendanceDate: DAY,
      status: 'REGULARIZED',
      wardId: s.WK1.homeWardId,
    });
    await t.app.get(AttendanceJobsService).closeDays();
    expect(await logs.countBy({ staffId: s.WK1.id })).toBe(1);
  });

  it('a late answer still corrects the day', async () => {
    const asked = await appeal('WK2', { reasonType: 'BATTERY_DEAD' }).expect(201);
    clock.set('2026-11-20T05:00:00Z'); // 18 days after the day
    await signIn();
    await http
      .post(`/api/v1/regularizations/${asked.body.id}/review`)
      .set('Authorization', tok.ADM)
      .send({ expectedVersion: 1, decision: 'APPROVED' })
      .expect(200);
    await t.app.get(AttendanceJobsService).closeDays();
    const log = await t.dataSource
      .getRepository(AttendanceLog)
      .findOneByOrFail({ staffId: s.WK2.id, attendanceDate: DAY });
    expect(log.status).toBe('REGULARIZED');
  });
});
