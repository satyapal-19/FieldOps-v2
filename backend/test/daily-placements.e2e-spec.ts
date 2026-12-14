/** The nightly job places the squads once per day, and a supervisor can still change the plan. */
import { randomUUID } from 'node:crypto';
import { AttendanceLog } from '../src/modules/attendance/entities/attendance-log.entity';
import { FaceVerifier } from '../src/modules/face/face-verifier';
import { DailyAssignment } from '../src/modules/rosters/entities/daily-assignment.entity';
import { RostersScheduler } from '../src/modules/rosters/rosters.scheduler';
import type { Staff } from '../src/modules/staff/entities/staff.entity';
import { Role, type StaffRole } from '../src/shared/auth/roles';
import { Clock, FixedClock } from '../src/shared/clock/clock';
import { AppConfig } from '../src/shared/config/app-config';
import { bearerFor, createTestApp, insertWard, seedStaff, TestApp } from './helpers';

const TOMORROW = '2026-11-03';

class AlwaysMatches extends FaceVerifier {
  readonly provider = 'local' as const;
  captureOptions = async () =>
    ({ provider: 'local', instructions: 'ML_KIT_LIVENESS_THEN_UPLOAD_CROP' }) as const;
  verify = async () => ({ provider: 'local' as const, matched: true, score: 0.8 });
}

describe('daily placements (e2e)', () => {
  let t: TestApp;
  let http: TestApp['http'];
  let job: RostersScheduler;
  const clock = new FixedClock('2026-11-02T10:00:00Z'); // 15:30 IST
  const s: Record<string, Staff> = {};
  const tok: Record<string, string> = {};

  beforeAll(async () => {
    t = await createTestApp((b) =>
      b
        .overrideProvider(Clock)
        .useValue(clock)
        .overrideProvider(FaceVerifier)
        .useClass(AlwaysMatches),
    );
    http = t.http;
    job = t.app.get(RostersScheduler);
    // Jobs are off in tests; this suite fires one itself.
    const config = t.app.get(AppConfig);
    jest.spyOn(config, 'jobs', 'get').mockReturnValue({ ...config.jobs, enabled: true });
    const w1 = await insertWard(t.dataSource, 'DP1');
    const w2 = await insertWard(t.dataSource, 'DP2');
    const people: [string, StaffRole, string | null, string | null][] = [
      ['ADM', Role.ADMIN, null, null],
      ['WI1', Role.WARD_INSPECTOR, w1, 'ADM'],
      ['WI2', Role.WARD_INSPECTOR, w2, 'ADM'],
      ['IN1', Role.INSPECTOR, w1, 'WI1'],
      ['IN2', Role.INSPECTOR, w1, 'WI1'],
      ['WK1', Role.WORKER, w1, 'IN1'],
      ['WK2', Role.WORKER, w1, 'IN1'],
    ];
    for (const [key, role, homeWardId, manager] of people) {
      s[key] = await seedStaff(t.dataSource, {
        role,
        employeeCode: `DP-${key}`,
        homeWardId,
        reportsToId: manager ? s[manager].id : null,
        createdAt: new Date('2026-10-01T00:00:00Z'),
      });
      tok[key] = await bearerFor(http, `DP-${key}`);
    }
    for (const worker of ['WK1', 'WK2']) {
      await http
        .post('/api/v1/rosters/standing')
        .set('Authorization', tok.WI1)
        .send({ workerId: s[worker].id, inspectorId: s.IN1.id })
        .expect(201);
    }
  });

  afterAll(async () => {
    await t?.app.close();
  });

  const placements = () => t.dataSource.getRepository(DailyAssignment).find();
  const idOf = async (who: string) =>
    (await placements()).find((a) => a.staffId === s[who].id && a.shiftDate === TOMORROW)!.id;
  const remove = (as: string, id: string) =>
    http.delete(`/api/v1/assignments/${id}`).set('Authorization', tok[as]);
  const place = (body: Record<string, unknown>) =>
    http
      .post('/api/v1/assignments')
      .set('Authorization', tok.WI1)
      .send({ date: TOMORROW, ...body });

  it('does nothing during the working day', async () => {
    await job.placeSquads();
    expect(await placements()).toHaveLength(0);
  });

  it('in the evening it places every squad for tomorrow, approved, as the system', async () => {
    clock.set('2026-11-02T14:35:00Z'); // 20:05 IST
    await job.placeSquads();
    const rows = await placements();
    expect(rows.map((r) => r.staffId).sort()).toEqual([s.IN1.id, s.WK1.id, s.WK2.id].sort());
    for (const r of rows) {
      expect(r).toMatchObject({
        shiftDate: TOMORROW,
        assignmentMode: 'STANDING_ROSTER',
        wardInspectorId: s.WI1.id,
        assignedById: null,
      });
      expect(Boolean(r.isApproved)).toBe(true);
    }
  });

  it('only a supervisor of the ward removes a placement', async () => {
    const id = await idOf('WK2');
    await http.delete(`/api/v1/assignments/${id}`).expect(401);
    await remove('IN1', id).expect(403);
    await remove('WK2', id).expect(403);
    await remove('WI2', id).expect(404);
    await remove('WI1', randomUUID()).expect(404);
  });

  it('an inspector with a team stays until the team is moved', async () => {
    const res = await remove('WI1', await idOf('IN1')).expect(409);
    expect(res.body.code).toBe('ASSIGNMENT_HAS_TEAM');
  });

  it('a removed worker can be placed elsewhere, and the job does not undo it', async () => {
    await place({ staffId: s.IN2.id, wardId: s.IN2.homeWardId }).expect(201);
    await remove('WI1', await idOf('WK2')).expect(204);
    await place({ staffId: s.WK2.id, inspectorId: s.IN2.id }).expect(201);
    await remove('WI1', await idOf('WK1')).expect(204); // day off

    for (const at of ['2026-11-02T15:05:00Z', '2026-11-02T20:05:00Z']) {
      clock.set(at); // later that evening, and after midnight
      await job.placeSquads();
    }
    const rows = await placements();
    expect(rows.find((r) => r.staffId === s.WK1.id)).toBeUndefined();
    expect(rows.find((r) => r.staffId === s.WK2.id)!.inspectorId).toBe(s.IN2.id);
  });

  it('a placement with attendance cannot be removed', async () => {
    clock.set('2026-11-03T00:35:00Z'); // 06:05 IST
    const challenge = await http
      .post('/api/v1/attendance/challenges')
      .set('Authorization', tok.WK2)
      .send({})
      .expect(201);
    await http
      .post('/api/v1/attendance/punches')
      .set('Authorization', tok.WK2)
      .send({
        clientUuid: randomUUID(),
        type: 'CHECK_IN',
        challengeId: challenge.body.challengeId,
        latitude: 16.855,
        longitude: 74.585,
        accuracyM: 8,
        faceImageBase64: Buffer.from('face').toString('base64'),
      })
      .expect(200);
    const res = await remove('WI1', await idOf('WK2')).expect(409);
    expect(res.body.code).toBe('ASSIGNMENT_HAS_ATTENDANCE');
    expect(await t.dataSource.getRepository(AttendanceLog).count()).toBe(1);
  });

  it('the past is history', async () => {
    const id = await idOf('IN2');
    clock.set('2026-11-04T05:00:00Z');
    tok.WI1 = await bearerFor(http, 'DP-WI1');
    await remove('WI1', id).expect(422);
  });
});
