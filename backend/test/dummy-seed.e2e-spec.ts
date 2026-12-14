/**
 * The dummy seed plays several days through the real services. Beyond "it loads", this checks that
 * what it leaves behind agrees with itself: that is the point of simulating instead of inserting.
 */
import { seedDummyData } from '../src/database/seed/dummy-data';
import { seedSampleData } from '../src/database/seed/sample-data';
import { AttendanceLog } from '../src/modules/attendance/entities/attendance-log.entity';
import { LocationPing } from '../src/modules/attendance/entities/location-ping.entity';
import { RouteSummary } from '../src/modules/attendance/entities/route-summary.entity';
import { DailyAssignment } from '../src/modules/rosters/entities/daily-assignment.entity';
import { Staff } from '../src/modules/staff/entities/staff.entity';
import { TaskUpdate } from '../src/modules/tasks/entities/task-update.entity';
import { Task } from '../src/modules/tasks/entities/task.entity';
import { Role } from '../src/shared/auth/roles';
import { Clock } from '../src/shared/clock/clock';
import { istDate } from '../src/shared/clock/ist';
import { createTestApp, TestApp } from './helpers';

describe('dummy seed (e2e)', () => {
  let t: TestApp;
  let summary: Record<string, unknown>;
  let people: Staff[];
  const all = <T extends object>(entity: new () => T) => t.dataSource.getRepository(entity).find();

  beforeAll(async () => {
    t = await createTestApp();
    await seedSampleData(t.app);
    summary = await seedDummyData(t.app, { webPassword: 'Dummy-Check-2026', days: 4 });
    people = (await all(Staff)).filter((s) => s.employeeCode.startsWith('TST-'));
  }, 300_000);

  afterAll(async () => {
    await t?.app.close();
  });

  it('every step ran, and the clock is back to now', () => {
    expect(summary.skipped).toEqual({});
    expect(Math.abs(t.app.get(Clock).now().getTime() - Date.now())).toBeLessThan(5000);
  });

  it('fills every profile field that applies to the role', () => {
    expect(people).toHaveLength(40);
    const web: string[] = [Role.ADMIN, Role.WARD_INSPECTOR, Role.OFFICE_STAFF];
    for (const p of people) {
      for (const value of [p.fullName, p.fullNameMr, p.phone, p.department, p.shiftStart, p.shiftEnd])
        expect(value).toBeTruthy();
      expect(Boolean(p.reportsToId)).toBe(p.role !== Role.ADMIN);
      expect(Boolean(p.passwordHash)).toBe(web.includes(p.role));
      expect(Boolean(p.officeId)).toBe(p.role === Role.OFFICE_STAFF);
      expect(Boolean(p.homeWardId)).toBe(
        ([Role.WARD_INSPECTOR, Role.INSPECTOR, Role.WORKER] as string[]).includes(p.role),
      );
    }
  });

  it('attendance matches the placements, positions the attendance, summaries the positions', async () => {
    const mine = new Map(people.map((p) => [p.id, p]));
    const logs = (await all(AttendanceLog)).filter((l) => mine.has(l.staffId));
    const placed = new Map((await all(DailyAssignment)).map((a) => [a.id, a]));
    expect(logs.filter((l) => l.checkinAt).length).toBeGreaterThan(80);
    for (const l of logs.filter((x) => x.assignmentId)) {
      const a = placed.get(l.assignmentId!)!;
      expect([a.staffId, a.shiftDate, a.wardId]).toEqual([l.staffId, l.attendanceDate, l.wardId]);
    }
    const byId = new Map(logs.map((l) => [l.id, l]));
    const pings = (await all(LocationPing)).filter((p) => mine.has(p.staffId));
    expect(pings.length).toBeGreaterThan(1000);
    for (const p of pings) {
      const log = byId.get(p.attendanceId!);
      expect(log?.staffId).toBe(p.staffId);
      expect(p.recordedAt >= log!.checkinAt!).toBe(true);
    }
    for (const r of (await all(RouteSummary)).filter((x) => mine.has(x.staffId))) {
      expect(Number(r.pingCount)).toBeGreaterThan(0);
    }
  });

  it('every task stays inside its squad, and its status is the last step of its history', async () => {
    const mine = new Map(people.map((p) => [p.id, p]));
    const tasks = (await all(Task)).filter((x) => x.assignedToId && mine.has(x.assignedToId));
    const updates = await all(TaskUpdate);
    expect(tasks.length).toBeGreaterThan(40);
    for (const task of tasks) {
      expect(task.wardId).toBe(mine.get(task.assignedToId!)!.homeWardId);
      const last = updates
        .filter((u) => u.taskId === task.id)
        .sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime())
        .pop();
      expect(last?.toStatus ?? 'OPEN').toBe(task.status);
    }
  });

  it('run again the same day, it adds nothing twice', async () => {
    const logs = await all(AttendanceLog);
    const before = logs.length;
    // Before the shift starts nobody has attendance for today, so the seed looks at today again.
    const first = people.find((p) => p.employeeCode === 'TST-WI-07')!;
    const today = istDate(t.app.get(Clock).now());
    const days = logs.some((l) => l.staffId === first.id && l.attendanceDate === today) ? 0 : 1;
    const again = await seedDummyData(t.app, { webPassword: 'Dummy-Check-2026', days: 4 });
    expect(again).toMatchObject({ firstRun: false, days, skipped: {} });
    expect((await all(AttendanceLog)).length).toBe(before);
  }, 120_000);
});
