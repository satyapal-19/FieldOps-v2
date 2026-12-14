/**
 * Two weeks of dummy work for development and trials: 40 invented people in four wards (2 admins,
 * 4 ward inspectors, 8 inspectors, 24 workers, 2 office staff), with every field filled.
 *
 * Nothing is inserted by hand. The script moves the clock through the last 14 days and calls the
 * same services the apps call, as the right person, so everything agrees with everything else:
 * placements, punches, routes, marks, summaries, tasks with photos, complaints, leave, appeals,
 * alerts, spot checks, chats, notifications and the audit log. Only two things are simulated: the
 * clock, and the face check (these people have no faces).
 *
 * Codes start with TST-. Never runs in production. Run again later and it adds the days since.
 */
import { randomUUID } from 'node:crypto';
import type { INestApplicationContext } from '@nestjs/common';
import * as jpeg from 'jpeg-js';
import { AlertsService } from '../../modules/alerts/alerts.service';
import { AttendanceJobsService } from '../../modules/attendance/attendance-jobs.service';
import { AttendanceService } from '../../modules/attendance/attendance.service';
import { TrackingService } from '../../modules/attendance/tracking.service';
import { ChatService } from '../../modules/chat/chat.service';
import { ComplaintsService } from '../../modules/complaints/complaints.service';
import { FaceVerifier } from '../../modules/face/face-verifier';
import { HolidaysService } from '../../modules/holidays/holidays.service';
import { LeaveService } from '../../modules/leave/leave.service';
import { OfficesService } from '../../modules/offices/offices.service';
import { PRIVACY_NOTICE_VERSION } from '../../modules/privacy/privacy-notice';
import { PrivacyService } from '../../modules/privacy/privacy.service';
import { RostersService } from '../../modules/rosters/rosters.service';
import { ShiftsService } from '../../modules/shifts/shifts.service';
import { SpotChecksService } from '../../modules/spot-checks/spot-checks.service';
import { StaffAdminService } from '../../modules/staff-admin/staff-admin.service';
import { StaffService } from '../../modules/staff/staff.service';
import { TasksService } from '../../modules/tasks/tasks.service';
import { UploadsService } from '../../modules/uploads/uploads.service';
import {
  checkLocationInWard,
  type GeoPoint,
  parseWardBoundary,
  type WardBoundary,
} from '../../modules/wards/wards.policy';
import { WardsService } from '../../modules/wards/wards.service';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Role, type StaffRole } from '../../shared/auth/roles';
import { Clock } from '../../shared/clock/clock';
import { addDays, istDate } from '../../shared/clock/ist';
import { AppConfig } from '../../shared/config/app-config';
import { runWithRequestContext } from '../../shared/context/request-context';
import { approximatePrabhags } from './smkmc-wards-data';

export interface DummyOptions {
  /** Password for the web roles (TST-ADM-*, TST-WI-*, TST-OF-*); 10+ letters and digits. */
  webPassword: string;
  /** Days of history on the first run. */
  days?: number;
}

interface Person {
  code: string;
  name: string;
  nameMr: string;
  phone: string;
  role: StaffRole;
  ward?: string;
  lead?: string;
  department: string;
  shiftStart: string;
  shiftEnd: string;
  id: string;
  auth: AuthUser;
  /** Where they usually work; inside their ward (or at the office). */
  beat: GeoPoint;
}

const MINUTE = 60_000;
/** Ward, its shift, and the people invented for it. W01-W04 belong to the sample seed. */
const WARDS = [
  { code: 'W07', start: '06:00', end: '14:00' },
  { code: 'W10', start: '14:00', end: '22:00' },
  { code: 'W14', start: '07:00', end: '15:00' },
  { code: 'W17', start: '06:00', end: '14:00' },
];
const DEPARTMENTS = ['Solid Waste Management', 'Drainage', 'Water Supply', 'Road Repair'];
const NAMES: [string, string][] = [
  ['Anil Kamble', 'अनिल कांबळे'], ['Sunita Jadhav', 'सुनीता जाधव'], ['Prakash Mane', 'प्रकाश माने'],
  ['Vandana Shinde', 'वंदना शिंदे'], ['Rajesh Pawar', 'राजेश पवार'], ['Lata Gaikwad', 'लता गायकवाड'],
  ['Suresh Koli', 'सुरेश कोळी'], ['Manisha Salunkhe', 'मनीषा साळुंखे'], ['Dattatray Chavan', 'दत्तात्रय चव्हाण'],
  ['Asha Bhosale', 'आशा भोसले'], ['Ganesh Sutar', 'गणेश सुतार'], ['Rekha Mali', 'रेखा माळी'],
  ['Vijay Lohar', 'विजय लोहार'], ['Sangita Waghmare', 'संगीता वाघमारे'], ['Maruti Yadav', 'मारुती यादव'],
  ['Kavita Patil', 'कविता पाटील'], ['Santosh Kumbhar', 'संतोष कुंभार'], ['Jayashree Desai', 'जयश्री देसाई'],
  ['Bharat Nikam', 'भरत निकम'], ['Savita Thorat', 'सविता थोरात'], ['Ashok Sawant', 'अशोक सावंत'],
  ['Pushpa Ghorpade', 'पुष्पा घोरपडे'], ['Ramesh Dhanawade', 'रमेश धनावडे'], ['Nanda Hegade', 'नंदा हेगडे'],
  ['Arun Kadam', 'अरुण कदम'], ['Shobha Mohite', 'शोभा मोहिते'], ['Tanaji Magdum', 'तानाजी मगदूम'],
  ['Alka Nimbalkar', 'अलका निंबाळकर'], ['Sachin Khot', 'सचिन खोत'], ['Vaishali More', 'वैशाली मोरे'],
  ['Bapu Aiwale', 'बापू ऐवळे'], ['Meera Kulkarni', 'मीरा कुलकर्णी'], ['Nitin Joshi', 'नितीन जोशी'],
  ['Deepa Shirole', 'दीपा शिरोळे'], ['Mahesh Bandgar', 'महेश बंडगर'], ['Archana Kale', 'अर्चना काळे'],
  ['Sanjay Ingale', 'संजय इंगळे'], ['Swati Phadke', 'स्वाती फडके'], ['Kiran Babar', 'किरण बाबर'],
  ['Anjali Deshmukh', 'अंजली देशमुख'],
];
const TASKS: [string, string][] = [
  ['Clear garbage point near the school', 'शाळेजवळील कचरा ठिकाण साफ करा'],
  ['Open the blocked drain', 'तुंबलेली गटार मोकळी करा'],
  ['Sweep the market lane', 'बाजारातील गल्ली झाडा'],
  ['Repair the leaking valve', 'गळणारा व्हॉल्व्ह दुरुस्त करा'],
  ['Fill the pothole at the crossing', 'चौकातील खड्डा भरा'],
  ['Remove the fallen branch', 'पडलेली फांदी हटवा'],
  ['Spray against mosquitoes', 'डास प्रतिबंधक फवारणी करा'],
  ['Empty the community bins', 'सार्वजनिक कचरापेट्या रिकाम्या करा'],
];
const COMPLAINTS = [
  ['GARBAGE', 'Garbage has not been collected from our lane for three days.', 'Ramesh Jadhav'],
  ['DRAIN', 'The drain in front of the shop is blocked and water is on the road.', 'Sunanda Pol'],
  ['ROAD', 'A deep pothole at the crossing; two people fell from scooters.', 'Imran Shaikh'],
  ['WATER', 'Drinking water is leaking from the main line since morning.', 'Vidya Joshi'],
  ['TREE', 'A large branch is hanging over the footpath and may fall.', 'Mohan Patil'],
  ['STRAY_ANIMAL', 'Stray dogs near the playground are troubling children.', 'Farida Mulla'],
  ['OTHER', 'The street light near the temple has been off for a week.', 'Shankar Bhat'],
] as const;

/** Small, repeatable random numbers: the same seed gives the same two weeks. */
function randomFrom(seed: number): () => number {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/** A plain picture that looks different before and after the work. */
function photo(done: boolean, shade: number): Buffer {
  const width = 320;
  const height = 240;
  const data = Buffer.alloc(width * height * 4);
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      const i = (y * width + x) * 4;
      const ground = y > height * 0.55;
      const heap = !done && (x - 160) ** 2 / 4900 + (y - 165) ** 2 / 900 < 1;
      const [r, g, b] = heap ? [95, 75, 50] : ground ? [150, 145, 140] : [150, 190, 225];
      data[i] = Math.min(255, r + shade);
      data[i + 1] = Math.min(255, g + shade);
      data[i + 2] = Math.min(255, b + shade);
      data[i + 3] = 255;
    }
  }
  return jpeg.encode({ data, width, height }, 80).data;
}

function centre(ring: number[][]): GeoPoint {
  const points = ring.slice(0, -1);
  return {
    latitude: points.reduce((s, p) => s + p[1], 0) / points.length,
    longitude: points.reduce((s, p) => s + p[0], 0) / points.length,
  };
}

const ist = (date: string, time: string, plusMinutes = 0): Date =>
  new Date(new Date(`${date}T${time}:00+05:30`).getTime() + plusMinutes * MINUTE);

export async function seedDummyData(
  app: INestApplicationContext,
  options: DummyOptions,
): Promise<Record<string, unknown>> {
  const config = app.get(AppConfig);
  if (config.nodeEnv === 'production') throw new Error('Dummy data never goes into production.');
  if (config.jobs.enabled) {
    // A real job firing while the clock is moved back would act on the wrong day.
    throw new Error('Run this with JOBS_ENABLED=false and the API stopped.');
  }

  const wards = app.get(WardsService);
  const offices = app.get(OfficesService);
  const staff = app.get(StaffService);
  const staffAdmin = app.get(StaffAdminService);
  const rosters = app.get(RostersService);
  const attendance = app.get(AttendanceService);
  const tracking = app.get(TrackingService, { strict: false });
  const jobs = app.get(AttendanceJobsService);
  const tasks = app.get(TasksService);
  const uploads = app.get(UploadsService);
  const complaints = app.get(ComplaintsService);
  const leave = app.get(LeaveService);
  const shifts = app.get(ShiftsService);
  const spotChecks = app.get(SpotChecksService);
  const chat = app.get(ChatService);
  const privacy = app.get(PrivacyService, { strict: false });
  const holidays = app.get(HolidaysService);
  const alerts = app.get(AlertsService);
  const clock = app.get(Clock);
  const face = app.get(FaceVerifier);

  const realNow = clock.now();
  const today = istDate(realNow);
  const random = randomFrom(20261214);
  const between = (low: number, high: number) => low + random() * (high - low);
  const pickOne = <T>(list: readonly T[]): T => list[Math.floor(random() * list.length)];

  // ------------------------------------------------------------ Simulated clock and face check
  let now = realNow;
  const realClock = clock.now.bind(clock);
  const realVerify = face.verify.bind(face);
  const spotRate = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(config), 'spotCheckDailyRate');
  clock.now = () => new Date(now.getTime());
  const failingFaces = new Set<string>();
  face.verify = async (input) => ({
    provider: 'local',
    matched: !failingFaces.has(input.staffId),
    score: failingFaces.has(input.staffId) ? 0.31 : Number(between(0.58, 0.83).toFixed(4)),
    threshold: config.localFace.matchThreshold,
    ...(failingFaces.has(input.staffId) ? { reasonCode: 'BELOW_THRESHOLD' } : {}),
  });
  // Only the checks ordered below: random ones would all go unanswered.
  Object.defineProperty(config, 'spotCheckDailyRate', { configurable: true, get: () => 0 });

  const skipped = new Map<string, number>();
  const as = <T>(p: { auth: AuthUser } | null, work: () => Promise<T>): Promise<T> =>
    runWithRequestContext({ requestId: `dummy-${randomUUID()}`, ip: null, actor: p?.auth ?? null }, work);

  try {
    // ---------------------------------------------------------- Wards and office
    const [admins] = await staff.findPage({ role: Role.ADMIN, isActive: true }, 0, 1);
    if (!admins[0]) throw new Error('No active administrator: run npm run db:seed:dev first.');
    const root = {
      auth: { staffId: admins[0].id, role: Role.ADMIN, sessionId: 'dummy', homeWardId: null, officeId: null } as AuthUser,
    };
    const existingWards = [];
    for (let page = 1; ; page++) {
      const batch = await wards.list(page, 100);
      existingWards.push(...batch.items);
      if (page * 100 >= batch.total) break;
    }
    const wardId = new Map<string, string>();
    const shape = new Map<string, WardBoundary>();
    for (const w of approximatePrabhags()) {
      const found = existingWards.find((x) => x.code === w.code);
      const saved = await as(root, () =>
        found
          ? wards.update(found.id, {
              name: w.name,
              nameMr: w.nameMr,
              zone: w.zone,
              boundary: w.boundary,
              isActive: true,
              expectedVersion: found.version,
            })
          : wards.create(w),
      );
      wardId.set(w.code, saved.id);
      shape.set(w.code, parseWardBoundary(w.boundary));
    }
    // The demo seed's copies (D01-D20) would lie on top of these wards: switch off unused ones.
    let demoWardsOff = 0;
    for (const w of existingWards.filter((x) => /^D(0[1-9]|1\d|20)$/.test(x.code) && x.isActive)) {
      if ((await staff.findIds({ wardId: w.id, isActive: true })).length > 0) continue;
      await as(root, () => wards.update(w.id, { isActive: false, expectedVersion: w.version }));
      demoWardsOff++;
    }
    const office = (await offices.list()).find((o) => o.isActive);
    if (!office) throw new Error('No active office: run npm run db:seed:dev first.');
    const officePoint = centre((office.premises as { coordinates: number[][][] }).coordinates[0]);

    const isInside = (code: string, p: GeoPoint) => checkLocationInWard(shape.get(code)!, p, 0).inside;
    const inWard = (code: string, near: GeoPoint, spread: number): GeoPoint => {
      for (let i = 0; i < 200; i++) {
        const p = {
          latitude: Number((near.latitude + between(-spread, spread)).toFixed(6)),
          longitude: Number((near.longitude + between(-spread, spread)).toFixed(6)),
        };
        if (isInside(code, p)) return p;
      }
      return near;
    };

    // ---------------------------------------------------------- People
    const people: Person[] = [];
    const add = (p: Omit<Person, 'id' | 'auth' | 'beat' | 'name' | 'nameMr' | 'phone'>) => {
      const n = people.length;
      const beat = p.ward
        ? inWard(p.ward, centre((approximatePrabhags().find((w) => w.code === p.ward)!.boundary as { coordinates: number[][][] }).coordinates[0]), 0.006)
        : officePoint;
      people.push({
        ...p,
        name: NAMES[n][0],
        nameMr: NAMES[n][1],
        phone: `99999010${String(n + 1).padStart(2, '0')}`,
        beat,
        id: '',
        auth: { staffId: '', role: p.role, sessionId: 'dummy', homeWardId: p.ward ? wardId.get(p.ward)! : null, officeId: p.role === Role.OFFICE_STAFF ? office.id : null },
      });
    };
    const officeHours = { shiftStart: '10:00', shiftEnd: '18:00' };
    for (const n of [1, 2]) add({ code: `TST-ADM-${n}`, role: Role.ADMIN, department: 'Establishment', ...officeHours });
    for (const w of WARDS) {
      const at = w.code.slice(1);
      const hours = { shiftStart: w.start, shiftEnd: w.end };
      add({ code: `TST-WI-${at}`, role: Role.WARD_INSPECTOR, ward: w.code, lead: 'TST-ADM-1', department: 'Ward Administration', ...hours });
      for (const i of [1, 2]) {
        const department = DEPARTMENTS[(WARDS.indexOf(w) * 2 + i) % DEPARTMENTS.length];
        add({ code: `TST-IN-${at}${i}`, role: Role.INSPECTOR, ward: w.code, lead: `TST-WI-${at}`, department, ...hours });
        for (const k of [1, 2, 3]) {
          add({ code: `TST-WK-${at}${i}${k}`, role: Role.WORKER, ward: w.code, lead: `TST-IN-${at}${i}`, department, ...hours });
        }
      }
    }
    for (const n of [1, 2]) add({ code: `TST-OF-${n}`, role: Role.OFFICE_STAFF, lead: 'TST-ADM-1', department: 'Administration', ...officeHours });

    const byCode = (code: string): Person => {
      const p = people.find((x) => x.code === code);
      if (!p) throw new Error(`Unknown dummy person ${code}`);
      return p;
    };
    const firstRun = !(await staff.findByEmployeeCode('TST-WI-07'));
    const historyDays = options.days ?? 14;
    const webRoles: StaffRole[] = [Role.ADMIN, Role.WARD_INSPECTOR, Role.OFFICE_STAFF];
    now = firstRun ? ist(addDays(today, -historyDays - 1), '10:00') : realNow;
    for (const p of people) {
      const found = await staff.findByEmployeeCode(p.code);
      if (found) {
        p.id = found.id;
      } else {
        const saved = await as(root, () =>
          staffAdmin.create(root.auth, {
            employeeCode: p.code,
            fullName: p.name,
            fullNameMr: p.nameMr,
            phone: p.phone,
            role: p.role,
            homeWardId: p.auth.homeWardId ?? undefined,
            officeId: p.auth.officeId ?? undefined,
            reportsToId: p.lead ? byCode(p.lead).id : undefined,
            department: p.department,
            shiftStart: p.shiftStart,
            shiftEnd: p.shiftEnd,
            ...(webRoles.includes(p.role) ? { initialPassword: options.webPassword } : {}),
          }),
        );
        p.id = saved.id;
      }
      p.auth = { ...p.auth, staffId: p.id };
      now = new Date(now.getTime() + MINUTE);
      if (!found && p.role === Role.WORKER) {
        const wi = byCode(`TST-WI-${p.ward!.slice(1)}`);
        await as(wi, () => rosters.createRoster(wi.auth, { workerId: p.id, inspectorId: byCode(p.lead!).id }));
      }
    }
    const workers = people.filter((p) => p.role === Role.WORKER);
    const wardInspectors = people.filter((p) => p.role === Role.WARD_INSPECTOR);
    const punchers = people.filter((p) => p.role !== Role.ADMIN);
    const leadOf = (p: Person) => byCode(p.lead!);
    const wardInspectorOf = (p: Person) => byCode(`TST-WI-${p.ward!.slice(1)}`);

    // Days to simulate: the last two weeks, or those since the previous run.
    let firstDay = addDays(today, -historyDays);
    if (!firstRun) {
      const recent = await attendance.list(root.auth, {
        staffId: byCode('TST-WI-07').id,
        from: addDays(today, -60),
        to: today,
        page: 1,
        pageSize: 100,
      });
      const last = recent.items.map((l) => l.date).sort().pop();
      if (last) firstDay = addDays(last, 1);
    }
    const dates: string[] = [];
    for (let d = firstDay; d <= today; d = addDays(d, 1)) dates.push(d);

    // ---------------------------------------------------------- The two weeks, as timed events
    const events: { at: Date; what: string; run: () => Promise<unknown> }[] = [];
    const plan = (at: Date, what: string, run: () => Promise<unknown>) => events.push({ at, what, run });
    const onDuty = new Set<string>();

    const punch = async (p: Person, type: 'CHECK_IN' | 'CHECK_OUT', at: GeoPoint) => {
      const challenge = await attendance.issueChallenge(p.auth);
      await attendance.punch(p.auth, {
        clientUuid: randomUUID(),
        type,
        challengeId: challenge.challengeId,
        ...at,
        accuracyM: Number(between(5, 22).toFixed(1)),
        faceImageBase64: Buffer.from('dummy').toString('base64'),
      });
      if (type === 'CHECK_IN') onDuty.add(p.id);
      else onDuty.delete(p.id);
    };
    const place = (p: Person): GeoPoint =>
      p.ward
        ? inWard(p.ward, p.beat, 0.0015)
        : { latitude: officePoint.latitude + between(-0.0002, 0.0002), longitude: officePoint.longitude + between(-0.0002, 0.0002) };

    /** Positions every ten minutes between two times, wandering around the beat. */
    const walk = async (p: Person, from: Date, to: Date, battery: number, stray = false) => {
      if (!onDuty.has(p.id)) return;
      const pings = [];
      let at = p.beat;
      for (let t = from.getTime() + 10 * MINUTE, i = 0; t <= to.getTime(); t += 10 * MINUTE, i++) {
        at = inWard(p.ward!, { latitude: (at.latitude + p.beat.latitude) / 2, longitude: (at.longitude + p.beat.longitude) / 2 }, 0.002);
        // Two positions well outside the ward make an out-of-zone alert.
        const away = stray && (i === 3 || i === 4);
        pings.push({
          clientUuid: randomUUID(),
          latitude: away ? at.latitude + 0.06 : at.latitude,
          longitude: at.longitude,
          accuracyM: Number(between(6, 25).toFixed(1)),
          batteryPct: Math.max(5, Math.round(battery - i * 0.9)),
          isMocked: false,
          fromOffline: false,
          recordedAt: new Date(t).toISOString(),
        });
      }
      if (pings.length > 0) await tracking.recordPings(p.auth, { pings });
    };

    const onLeave = new Set<string>(); // "staffId|date"
    const silentToday = workers.find((w) => w.ward === 'W10')!;

    for (const [d, date] of dates.entries()) {
      const age = dates.length - 1 - d; // 0 = today
      const tomorrow = addDays(date, 1);
      for (const wi of wardInspectors) {
        plan(ist(date, '04:30'), 'day plan', () => as(wi, () => rosters.generate(wi.auth, date)));
      }

      for (const [i, p] of punchers.entries()) {
        const sunday = new Date(`${date}T00:00:00Z`).getUTCDay() === 0;
        if (p.role === Role.OFFICE_STAFF && sunday) continue;
        const start = ist(date, p.shiftStart);
        const end = ist(date, p.shiftEnd);
        const luck = random();
        const field = p.role !== Role.OFFICE_STAFF;

        // One worker a day, in turn, whose face does not match: the appeal path.
        if (p.role === Role.WORKER && d % 3 === 1 && workers.indexOf(p) === (d * 5) % workers.length) {
          plan(new Date(start.getTime() + 4 * MINUTE), 'failed face check', () =>
            as(p, async () => {
              failingFaces.add(p.id);
              try {
                await punch(p, 'CHECK_IN', place(p));
              } catch {
                // Expected: this is what the worker appeals against.
              } finally {
                failingFaces.delete(p.id);
              }
              const request = await leave.requestRegularization(p.auth, {
                clientUuid: randomUUID(),
                attendanceDate: date,
                reasonType: 'FACE_NOT_MATCHED',
                explanation: `${p.shiftStart} चेक-इन: चेहरा जुळला नाही. मी कामावर हजर आहे.`,
              });
              // Older ones were answered; the newest stay open so the dashboard has work to show.
              if (age > 3) {
                const approve = random() < 0.75;
                plan(new Date(start.getTime() + 5 * 60 * MINUTE), 'answer an appeal', () =>
                  as(leadOf(p), () =>
                    leave.reviewRegularization(leadOf(p).auth, request.id, {
                      expectedVersion: request.version,
                      decision: approve ? 'APPROVED' : 'REJECTED',
                      note: approve ? 'कामावर पाहिले. मंजूर.' : 'त्या वेळी कामाच्या ठिकाणी नव्हते.',
                    }),
                  ),
                );
              }
            }),
          );
          continue;
        }
        if (luck < 0.04 && p.role !== Role.WARD_INSPECTOR) continue; // absent
        const lateBy = luck < 0.16 ? between(18, 55) : luck < 0.19 ? between(250, 300) : between(-25, 12);
        const inAt = new Date(start.getTime() + lateBy * MINUTE);
        const forgets = luck > 0.95;
        const outAt = new Date(end.getTime() + between(1, 20) * MINUTE);
        const isAway = () => onLeave.has(`${p.id}|${date}`);

        plan(inAt, 'check-in', async () => {
          if (!isAway()) await as(p, () => punch(p, 'CHECK_IN', place(p)));
        });
        if (field) {
          const battery = between(70, 99);
          const stray = p.role === Role.WORKER && (d * 7 + i) % 61 === 0;
          let from = inAt;
          for (let t = inAt.getTime() + 120 * MINUTE; ; t += 120 * MINUTE) {
            const to = new Date(Math.min(t, outAt.getTime() - MINUTE, realNow.getTime()));
            const since = from;
            const left = battery - ((since.getTime() - inAt.getTime()) / MINUTE) * 0.09;
            // One phone has been quiet for the last hour of today.
            const until = age === 0 && p === silentToday ? new Date(Math.min(to.getTime(), realNow.getTime() - 55 * MINUTE)) : to;
            plan(to, 'positions', () => as(p, () => walk(p, since, until, left, stray && since === inAt)));
            from = to;
            if (to.getTime() >= outAt.getTime() - MINUTE || to.getTime() >= realNow.getTime()) break;
          }
        }
        if (!forgets) {
          plan(outAt, 'check-out', async () => {
            if (onDuty.has(p.id)) await as(p, () => punch(p, 'CHECK_OUT', place(p)));
          });
        }
        if (p.role === Role.WORKER && (d * 11 + i) % 47 === 0) {
          const off = new Date(start.getTime() + 190 * MINUTE);
          plan(new Date(off.getTime() + 25 * MINUTE), 'GPS was off', async () => {
            if (!onDuty.has(p.id)) return;
            await as(p, () =>
              tracking.recordTamper(p.auth, {
                events: [{
                  clientUuid: randomUUID(),
                  eventType: 'GPS_DISABLED',
                  startedAt: off.toISOString(),
                  resolvedAt: new Date(off.getTime() + 22 * MINUTE).toISOString(),
                  lastLatitude: p.beat.latitude,
                  lastLongitude: p.beat.longitude,
                }],
              }),
            );
          });
        }
      }

      // Tasks: every inspector gives two a day; how far each got depends on how old it is.
      for (const [i, lead] of people.filter((p) => p.role === Role.INSPECTOR).entries()) {
        const team = workers.filter((w) => w.lead === lead.code);
        for (const n of [0, 1]) {
          const [title, titleMr] = TASKS[(d * 2 + i * 3 + n) % TASKS.length];
          const worker = team[(d + n) % team.length];
          const given = ist(date, lead.shiftStart, 35 + n * 15);
          const spot = inWard(lead.ward!, worker.beat, 0.003);
          const fate = random();
          plan(given, 'give a task', () =>
            as(lead, async () => {
              const task = await tasks.create(lead.auth, {
                title,
                titleMr,
                description: `${title}. Take a photo before and after the work.`,
                priority: fate < 0.2 ? 'URGENT' : fate > 0.85 ? 'LOW' : 'NORMAL',
                assignedToId: worker.id,
                dueAt: new Date(given.getTime() + (fate > 0.9 ? 4 : 30) * 60 * MINUTE).toISOString(),
                locationLat: spot.latitude,
                locationLng: spot.longitude,
                locationLabel: `${approximatePrabhags().find((w) => w.code === lead.ward)!.name}, lane ${1 + ((d + i + n) % 9)}`,
              });
              if (fate < 0.07) return; // never picked up
              plan(new Date(given.getTime() + 50 * MINUTE), 'start the task', () =>
                as(worker, () => tasks.assigneeUpdate(worker.auth, task.id, { clientUuid: randomUUID(), action: 'START', note: 'काम सुरू केले', lat: spot.latitude, lng: spot.longitude, accuracyM: 12 })),
              );
              if (fate < 0.14) {
                plan(new Date(given.getTime() + 26 * 60 * MINUTE), 'escalate the task', () =>
                  as(lead, async () => tasks.supervise(lead.auth, task.id, { expectedVersion: (await tasks.get(lead.auth, task.id)).version, action: 'ESCALATE', reason: 'यंत्राची गरज आहे' })),
                );
                return;
              }
              const submit = (after: number, note: string) =>
                plan(new Date(given.getTime() + after * MINUTE), 'submit the task', () =>
                  as(worker, async () => {
                    const buffer = photo(true, Math.round(between(0, 30)));
                    const stored = await uploads.upload(worker.auth, { buffer, size: buffer.length }, { clientUuid: randomUUID(), kind: 'TASK_PHOTO' });
                    await tasks.assigneeUpdate(worker.auth, task.id, { clientUuid: randomUUID(), action: 'SUBMIT', note, photoKey: stored.id, lat: spot.latitude, lng: spot.longitude, accuracyM: 12 });
                  }),
                );
              const decide = (after: number, action: 'APPROVE' | 'REJECT' | 'CLOSE', reason?: string) =>
                plan(new Date(given.getTime() + after * MINUTE), `${action.toLowerCase()} the task`, () =>
                  as(lead, async () => tasks.supervise(lead.auth, task.id, { expectedVersion: (await tasks.get(lead.auth, task.id)).version, action, reason })),
                );
              submit(150, 'काम पूर्ण झाले');
              if (fate > 0.8) {
                decide(230, 'REJECT', 'कचरा अजून शिल्लक आहे');
                plan(new Date(given.getTime() + 245 * MINUTE), 'start again', () =>
                  as(worker, () => tasks.assigneeUpdate(worker.auth, task.id, { clientUuid: randomUUID(), action: 'START', note: 'पुन्हा सुरू केले' })),
                );
                submit(300, 'उरलेले काम पूर्ण केले');
              }
              decide(fate > 0.8 ? 1500 : 1440, 'APPROVE');
              if (fate > 0.4) decide(2880, 'CLOSE');
            }),
          );
        }
      }

      // Complaints from citizens: one ward a day.
      {
        const wi = wardInspectors[d % wardInspectors.length];
        const [category, text, citizen] = COMPLAINTS[d % COMPLAINTS.length];
        const spot = inWard(wi.ward!, wi.beat, 0.004);
        const filed = ist(date, '09:20');
        plan(filed, 'a citizen complains', () =>
          as(null, async () => {
            const { trackingId } = await complaints.submit({
              clientUuid: randomUUID(),
              category,
              description: text,
              citizenName: citizen,
              citizenPhone: `99999020${String((d % 90) + 10)}`,
              lat: spot.latitude,
              lng: spot.longitude,
              accuracyM: 25,
            });
            const find = async () => {
              const page = await complaints.list(wi.auth, { page: 1, pageSize: 200 });
              return page.items.find((c) => c.trackingId === trackingId)!;
            };
            if (d % 6 === 5) {
              plan(new Date(filed.getTime() + 180 * MINUTE), 'reject the complaint', () =>
                as(wi, async () => {
                  const c = await find();
                  await complaints.changeStatus(wi.auth, c.id, { expectedVersion: c.version, action: 'REJECT' });
                }),
              );
              return;
            }
            if (age === 0) return; // today's waits to be assigned
            const worker = pickOne(workers.filter((w) => w.ward === wi.ward));
            plan(new Date(filed.getTime() + 90 * MINUTE), 'assign the complaint', () =>
              as(wi, async () => {
                const c = await find();
                await complaints.assign(wi.auth, c.id, { expectedVersion: c.version, assignedToId: worker.id, priority: 'URGENT', dueAt: new Date(filed.getTime() + 48 * 60 * MINUTE).toISOString() });
                const task = (await tasks.tasksForComplaint(c.id))[0];
                plan(new Date(filed.getTime() + 24 * 60 * MINUTE), 'work on the complaint', () =>
                  as(worker, async () => {
                    await tasks.assigneeUpdate(worker.auth, task.id, { clientUuid: randomUUID(), action: 'START', note: 'ठिकाणी पोहोचलो' });
                    const buffer = photo(true, 10);
                    const stored = await uploads.upload(worker.auth, { buffer, size: buffer.length }, { clientUuid: randomUUID(), kind: 'TASK_PHOTO' });
                    await tasks.assigneeUpdate(worker.auth, task.id, { clientUuid: randomUUID(), action: 'SUBMIT', note: 'तक्रारीचे काम पूर्ण', photoKey: stored.id });
                  }),
                );
                plan(new Date(filed.getTime() + 27 * 60 * MINUTE), 'resolve the complaint', () =>
                  as(wi, async () => {
                    await tasks.supervise(wi.auth, task.id, { expectedVersion: (await tasks.get(wi.auth, task.id)).version, action: 'APPROVE' });
                    const open = await find();
                    if (!['RESOLVED', 'CLOSED'].includes(open.status)) {
                      await complaints.changeStatus(wi.auth, open.id, { expectedVersion: open.version, action: 'RESOLVE' });
                    }
                  }),
                );
              }),
            );
          }),
        );
      }

      // A spot check a day: answered, except every fourth.
      {
        const worker = workers[(d * 7 + 3) % workers.length];
        const wi = wardInspectorOf(worker);
        const at = ist(date, worker.shiftStart, 150);
        plan(at, 'order a spot check', async () => {
          if (!onDuty.has(worker.id)) return;
          const check = await as(wi, () => spotChecks.order(wi.auth, { staffId: worker.id, reason: 'नियमित तपासणी' }));
          if (d % 4 === 2) {
            plan(new Date(at.getTime() + 30 * MINUTE), 'missed spot check', () => as(null, () => spotChecks.runCycle()));
            return;
          }
          plan(new Date(at.getTime() + 4 * MINUTE), 'answer the spot check', () =>
            as(worker, async () => {
              const challenge = await attendance.issueChallenge(worker.auth);
              await spotChecks.respond(worker.auth, check.id, {
                clientUuid: randomUUID(),
                challengeId: challenge.challengeId,
                ...place(worker),
                accuracyM: 9,
                faceImageBase64: Buffer.from('dummy').toString('base64'),
              });
            }),
          );
        });
      }

      // Chat: the squad in the morning, and a word from the ward inspector.
      for (const lead of people.filter((p) => p.role === Role.INSPECTOR)) {
        plan(ist(date, lead.shiftStart, 25), 'squad chat', async () => {
          const squad = (await as(lead, () => chat.list(lead.auth))).find((c) => c.type === 'SQUAD_TEAM' && c.canPost);
          if (!squad) return;
          await as(lead, () => chat.send(lead.auth, squad.id, { clientUuid: randomUUID(), type: 'TEXT', text: 'सुप्रभात. आजची कामे अ‍ॅपमध्ये पाहा आणि फोटो पाठवा.' }));
          const worker = workers.find((w) => w.lead === lead.code)!;
          now = new Date(now.getTime() + 3 * MINUTE);
          await as(worker, async () => {
            await chat.list(worker.auth); // joins today's channels, as opening the app does
            await chat.send(worker.auth, squad.id, { clientUuid: randomUUID(), type: 'TEXT', text: 'हो साहेब, निघालो आहे.' });
          });
        });
      }
      const speaker = wardInspectors[d % wardInspectors.length];
      plan(ist(date, '11:00'), 'ward notice', async () => {
        const channel = (await as(speaker, () => chat.list(speaker.auth))).find((c) => c.type === 'WARD_BROADCAST' && c.canPost);
        if (channel) await as(speaker, () => chat.send(speaker.auth, channel.id, { clientUuid: randomUUID(), type: 'TEXT', text: 'उद्या सकाळी सर्वांनी वेळेवर चेक-इन करावे.' }));
      });

      // The scheduled jobs, at their times.
      for (const time of ['06:32', '07:32', '14:32']) plan(ist(date, time), 'not checked in', () => as(null, () => jobs.flagNotCheckedIn()));
      for (const time of ['15:30', '16:30', '19:30', '23:30']) plan(ist(date, time), 'auto check-out', async () => {
        await as(null, () => jobs.autoCheckout());
      });
      for (const time of ['12:10', '18:40', '23:40']) plan(ist(date, time), 'day close', () => as(null, () => jobs.closeDays()));
      plan(ist(tomorrow, '01:30'), 'nightly summary', () => as(null, () => jobs.rollUp()));
      plan(ist(tomorrow, '00:10'), 'new day', async () => onDuty.clear());
    }

    if (firstRun) {
      const start = dates[0];
      const spread = (k: number) => workers[k % workers.length];
      // Everyone answers the privacy notice; one person says no, so both answers can be seen.
      for (const [i, p] of punchers.entries()) {
        plan(ist(start, '05:30', i % 25), 'privacy notice', () =>
          as(p, () =>
            privacy.answer(p.auth, {
              clientUuid: randomUUID(),
              noticeVersion: PRIVACY_NOTICE_VERSION,
              decision: p.code === 'TST-OF-2' ? 'DECLINED' : 'ACCEPTED',
              language: i % 5 === 0 ? 'hi' : 'mr',
            }),
          ),
        );
      }
      // Leave: approved days that then count, one refused, one waiting, one withdrawn.
      const ask = (p: Person, asked: string, from: string, to: string, type: 'CASUAL' | 'SICK' | 'EARNED' | 'WEEKLY_OFF', reason: string, decision?: 'APPROVED' | 'REJECTED' | 'CANCELLED') =>
        plan(ist(asked, '05:00'), 'ask for leave', () =>
          as(p, async () => {
            const r = await leave.requestLeave(p.auth, { clientUuid: randomUUID(), leaveType: type, fromDate: from, toDate: to, reason });
            if (decision === 'CANCELLED') return leave.cancelLeave(p.auth, r.id, r.version);
            if (!decision) return undefined;
            if (decision === 'APPROVED') for (let d = from; d <= to; d = addDays(d, 1)) onLeave.add(`${p.id}|${d}`);
            return as(leadOf(p), () =>
              leave.reviewLeave(leadOf(p).auth, r.id, { expectedVersion: r.version, decision, note: decision === 'APPROVED' ? 'मंजूर' : 'त्या दिवशी मनुष्यबळ कमी आहे' }),
            );
          }),
        );
      const day = (n: number) => dates[Math.min(n, dates.length - 1)];
      ask(spread(2), day(0), day(2), day(3), 'CASUAL', 'घरगुती कार्यक्रम', 'APPROVED');
      ask(spread(9), day(4), day(4), day(5), 'SICK', 'ताप', 'APPROVED');
      ask(spread(13), day(3), day(6), day(6), 'WEEKLY_OFF', 'साप्ताहिक सुट्टी', 'APPROVED');
      ask(spread(17), day(5), day(8), day(10), 'EARNED', 'गावी जाणे', 'REJECTED');
      ask(spread(20), day(6), day(9), day(9), 'CASUAL', 'वैयक्तिक काम', 'CANCELLED');
      ask(spread(5), addDays(today, -1), addDays(today, 3), addDays(today, 4), 'CASUAL', 'लग्न समारंभ');
      ask(wardInspectors[1], addDays(today, -1), addDays(today, 6), addDays(today, 6), 'EARNED', 'कौटुंबिक कारण');
      // One evening duty for a morning worker.
      plan(ist(day(7), '05:10'), 'shift change', () => {
        const p = spread(0);
        return as(wardInspectorOf(p), () => shifts.put(wardInspectorOf(p).auth, { staffId: p.id, date: addDays(today, 2), shiftType: 'EVENING', startTime: '14:00', endTime: '22:00' }));
      });
      for (const h of [
        { date: '2026-12-25', name: 'Christmas', nameMr: 'नाताळ' },
        { date: '2027-01-26', name: 'Republic Day', nameMr: 'प्रजासत्ताक दिन' },
      ]) {
        plan(ist(start, '05:20'), 'holiday', async () => {
          if ((await holidays.list(Number(h.date.slice(0, 4)))).some((x) => x.date === h.date)) return;
          await as(root, () => holidays.create({ ...h, holidayType: 'GAZETTE' }));
        });
      }
    }

    // ---------------------------------------------------------- Run them in time order, up to now
    const done = new Map<string, number>();
    while (events.length > 0) {
      let next = 0;
      for (let i = 1; i < events.length; i++) if (events[i].at < events[next].at) next = i;
      const [event] = events.splice(next, 1);
      if (event.at > realNow) continue;
      if (event.at > now || firstRun) now = event.at;
      try {
        await event.run();
        done.set(event.what, (done.get(event.what) ?? 0) + 1);
      } catch (error) {
        const reason = `${event.what}: ${error instanceof Error ? error.message : String(error)}`;
        skipped.set(reason, (skipped.get(reason) ?? 0) + 1);
      }
    }

    // ---------------------------------------------------------- Now: what a supervisor would find
    // Alerts older than two days were dealt with, a few hours after they came.
    for (const wi of wardInspectors) {
      const old = ist(addDays(today, -2), '00:00').toISOString();
      for (;;) {
        const page = await alerts.list(wi.auth, { isResolved: false, to: old, page: 1, pageSize: 100 });
        const others = page.items.filter((a) => a.staffId !== wi.id);
        if (others.length === 0) break;
        for (const a of others) {
          now = new Date(new Date(a.triggeredAt).getTime() + between(40, 240) * MINUTE);
          await as(wi, () => alerts.resolve(wi.auth, a.id, pickOne(['कामगाराशी बोललो', 'तपासले, ठीक आहे', 'समज दिली'])));
        }
      }
    }
    // Two fresh appeals from yesterday, still in time: one for an inspector, one for a ward inspector.
    now = new Date(realNow.getTime() - 2 * 60 * MINUTE);
    for (const [p, reasonType, explanation] of [
      [byCode('TST-WK-0712'), 'BATTERY_DEAD', 'फोनची बॅटरी संपली होती; पूर्ण शिफ्ट काम केले.'],
      [byCode('TST-IN-141'), 'GPS_FAILED', 'लोकेशन मिळत नव्हते; प्रभागात हजर होतो.'],
    ] as const) {
      const open = await leave.listRegularizations(p.auth, { staffId: p.id, from: addDays(today, -1), page: 1, pageSize: 10 });
      if (open.total > 0) continue;
      await as(p, () =>
        leave.requestRegularization(p.auth, { clientUuid: randomUUID(), attendanceDate: addDays(today, -1), reasonType, explanation }),
      );
    }
    now = realNow;
    await as(null, () => jobs.closeDays());
    await as(null, () => jobs.detectSilentGaps());
    await as(null, () => leave.escalateOverdue());
    for (const wi of wardInspectors) {
      for (let d = 1; d <= 7; d++) await as(wi, () => rosters.generate(wi.auth, addDays(today, d)));
    }

    return {
      days: dates.length,
      firstRun,
      wards: wardId.size,
      demoWardsSwitchedOff: demoWardsOff,
      people: people.length,
      events: Object.fromEntries([...done].sort()),
      skipped: Object.fromEntries([...skipped].sort()),
      signIn: {
        web: ['TST-ADM-1', 'TST-WI-07', 'TST-WI-10', 'TST-WI-14', 'TST-WI-17', 'TST-OF-1'],
        app: ['TST-IN-071', 'TST-WK-0711', 'TST-IN-101', 'TST-WK-1011'].map((c) => `${c}: ${byCode(c).phone}`),
      },
    };
  } finally {
    clock.now = realClock;
    face.verify = realVerify;
    if (spotRate) delete (config as unknown as Record<string, unknown>).spotCheckDailyRate;
  }
}
