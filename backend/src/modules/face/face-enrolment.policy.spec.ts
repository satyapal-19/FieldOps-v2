import { Role, type StaffRole } from '../../shared/auth/roles';
import {
  canEnrolFace,
  canManageEnrolment,
  decodeEmbedding,
  encodeEmbedding,
  enrolmentPhotoProblem,
} from './face-enrolment.policy';

describe('canManageEnrolment', () => {
  const cases: [string, StaffRole, string | null, StaffRole, string | null, boolean][] = [
    ['admin, any office staff', Role.ADMIN, null, Role.OFFICE_STAFF, null, true],
    ['ward inspector, own worker', Role.WARD_INSPECTOR, 'w1', Role.WORKER, 'w1', true],
    ['ward inspector, own inspector', Role.WARD_INSPECTOR, 'w1', Role.INSPECTOR, 'w1', true],
    ['ward inspector, other ward', Role.WARD_INSPECTOR, 'w1', Role.WORKER, 'w2', false],
    ['ward inspector, a peer in the ward', Role.WARD_INSPECTOR, 'w1', Role.WARD_INSPECTOR, 'w1', false],
    ['ward inspector without a ward', Role.WARD_INSPECTOR, null, Role.WORKER, null, false],
    ['inspector', Role.INSPECTOR, 'w1', Role.WORKER, 'w1', false],
    ['worker, self', Role.WORKER, 'w1', Role.WORKER, 'w1', false],
  ];
  it.each(cases)('%s', (_name, role, homeWardId, subjectRole, subjectWard, expected) => {
    expect(canManageEnrolment({ role, homeWardId }, { role: subjectRole, homeWardId: subjectWard })).toBe(expected);
  });
});

describe('canEnrolFace', () => {
  const inspector = { role: Role.INSPECTOR as StaffRole, homeWardId: 'w1', staffId: 'in1' };
  const worker = { role: Role.WORKER as StaffRole, homeWardId: 'w1', reportsToId: 'in1' };
  it.each([
    ['inspector, own worker', inspector, worker, true],
    ["inspector, a colleague's worker", inspector, { ...worker, reportsToId: 'in2' }, false],
    ['inspector, a worker with no manager', inspector, { ...worker, reportsToId: null }, false],
    ['inspector, own worker in another ward', inspector, { ...worker, homeWardId: 'w2' }, false],
    ['inspector, another inspector', inspector, { ...worker, role: Role.INSPECTOR as StaffRole }, false],
    ['ward inspector, any worker of the ward', { ...inspector, role: Role.WARD_INSPECTOR as StaffRole, staffId: 'wi1' }, worker, true],
    ['worker, self', { ...inspector, role: Role.WORKER as StaffRole, staffId: 'wk1' }, worker, false],
  ])('%s', (_name, actor, subject, expected) => {
    expect(canEnrolFace(actor, subject)).toBe(expected);
  });
});

describe('enrolmentPhotoProblem', () => {
  it.each([
    [0, 'NO_FACE'],
    [1, null],
    [2, 'MULTIPLE_FACES'],
  ])('%i faces', (count, expected) => {
    expect(enrolmentPhotoProblem(count)).toBe(expected);
  });
});

describe('embedding text', () => {
  it('round-trips and fits the column', () => {
    const embedding = Array.from({ length: 512 }, (_, i) => Math.sin(i));
    const text = encodeEmbedding(embedding);
    expect(text.length).toBeLessThanOrEqual(4000);
    const back = decodeEmbedding(text);
    expect(back).toHaveLength(512);
    expect(back[7]).toBeCloseTo(embedding[7], 5);
  });
});
