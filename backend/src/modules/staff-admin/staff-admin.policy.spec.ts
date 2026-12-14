import type { AuthUser } from '../../shared/auth/auth-user';
import { Role, StaffRole } from '../../shared/auth/roles';
import { StaffRuleError } from '../staff/staff.policy';
import {
  canSeeFullPhone,
  canViewStaff,
  changeBreaksReports,
  changesNeedSignOut,
  checkPasswordAllowed,
  checkPromotion,
  checkReportsTo,
  checkSquadLead,
  squadLeadFor,
  StaffFacts,
  staffListScope,
} from './staff-admin.policy';

const user = (role: StaffRole, homeWardId: string | null = 'w1', staffId = 'me'): AuthUser => ({
  staffId,
  role,
  sessionId: 's',
  homeWardId,
  officeId: null,
});

const staff = (
  role: StaffRole,
  homeWardId: string | null = 'w1',
  id = 'other',
  isActive = true,
): StaffFacts => ({
  id,
  role,
  homeWardId,
  reportsToId: null,
  isActive,
});

describe('staff-admin.policy', () => {
  describe('registering workers', () => {
    it.each<[string, AuthUser, string | undefined, string | null]>([
      ['inspector, own squad', user(Role.INSPECTOR), undefined, 'me'],
      ['inspector naming themselves', user(Role.INSPECTOR), 'me', 'me'],
      ['inspector, another squad', user(Role.INSPECTOR), 'other', null],
      ['inspector without a ward', user(Role.INSPECTOR, null), undefined, null],
      ['ward inspector, named squad', user(Role.WARD_INSPECTOR), 'other', 'other'],
      ['worker', user(Role.WORKER), undefined, null],
      ['office staff', user(Role.OFFICE_STAFF, null), 'other', null],
    ])('squad for %s', (_label, actor, asked, expected) => {
      expect(squadLeadFor(actor, asked)).toBe(expected);
    });

    it('a ward inspector must name the squad', () => {
      expect(() => squadLeadFor(user(Role.WARD_INSPECTOR), undefined)).toThrow(StaffRuleError);
    });

    it.each<[string, StaffFacts | null, boolean]>([
      ['inspector of the ward', staff(Role.INSPECTOR), true],
      ['unknown person', null, false],
      ['inspector of another ward', staff(Role.INSPECTOR, 'w2'), false],
      ['worker', staff(Role.WORKER), false],
      ['deactivated inspector', staff(Role.INSPECTOR, 'w1', 'x', false), false],
    ])('squad lead: %s', (_label, lead, ok) => {
      const check = () => checkSquadLead(user(Role.WARD_INSPECTOR), lead);
      if (ok) expect(check).not.toThrow();
      else expect(check).toThrow(StaffRuleError);
    });

    it.each<[string, StaffFacts, boolean]>([
      ['active worker', staff(Role.WORKER), true],
      ['deactivated worker', staff(Role.WORKER, 'w1', 'x', false), false],
      ['inspector', staff(Role.INSPECTOR), false],
      ['ward inspector', staff(Role.WARD_INSPECTOR), false],
    ])('promotion: %s', (_label, target, ok) => {
      if (ok) expect(() => checkPromotion(target)).not.toThrow();
      else expect(() => checkPromotion(target)).toThrow(StaffRuleError);
    });
  });

  describe('staffListScope', () => {
    it.each<[string, AuthUser, ReturnType<typeof staffListScope>]>([
      ['admin sees all', user(Role.ADMIN, null), { kind: 'ALL' }],
      ['ward inspector sees their ward', user(Role.WARD_INSPECTOR), { kind: 'WARD', wardId: 'w1' }],
      [
        'inspector sees ward workers and self',
        user(Role.INSPECTOR),
        { kind: 'WARD', wardId: 'w1', roles: [Role.WORKER], alsoStaffId: 'me' },
      ],
      ['inspector without a ward sees nobody', user(Role.INSPECTOR, null), { kind: 'NONE' }],
      ['worker sees nobody', user(Role.WORKER), { kind: 'NONE' }],
      ['office staff see nobody', user(Role.OFFICE_STAFF, null), { kind: 'NONE' }],
    ])('%s', (_label, actor, expected) => {
      expect(staffListScope(actor)).toEqual(expected);
    });
  });

  describe('canViewStaff', () => {
    it.each<[string, AuthUser, StaffFacts, boolean]>([
      ['admin, anyone', user(Role.ADMIN, null), staff(Role.WARD_INSPECTOR, 'w9'), true],
      ['ward inspector, worker in own ward', user(Role.WARD_INSPECTOR), staff(Role.WORKER), true],
      [
        'ward inspector, inspector in own ward',
        user(Role.WARD_INSPECTOR),
        staff(Role.INSPECTOR),
        true,
      ],
      [
        'ward inspector, worker in another ward',
        user(Role.WARD_INSPECTOR),
        staff(Role.WORKER, 'w2'),
        false,
      ],
      ['inspector, worker in own ward', user(Role.INSPECTOR), staff(Role.WORKER), true],
      ['inspector, another inspector', user(Role.INSPECTOR), staff(Role.INSPECTOR), false],
      ['inspector, worker in another ward', user(Role.INSPECTOR), staff(Role.WORKER, 'w2'), false],
      ['worker, another worker', user(Role.WORKER), staff(Role.WORKER), false],
      ['worker, themselves', user(Role.WORKER), staff(Role.WORKER, 'w1', 'me'), true],
      [
        'office staff, themselves',
        user(Role.OFFICE_STAFF, null),
        staff(Role.OFFICE_STAFF, null, 'me'),
        true,
      ],
    ])('%s -> %s', (_label, actor, target, expected) => {
      expect(canViewStaff(actor, target)).toBe(expected);
    });
  });

  it.each<[StaffRole, string, boolean]>([
    [Role.ADMIN, 'other', true],
    [Role.WARD_INSPECTOR, 'other', false],
    [Role.WORKER, 'me', true],
  ])('full phone for %s viewing %s -> %s', (role, targetId, expected) => {
    expect(canSeeFullPhone(user(role), targetId)).toBe(expected);
  });

  describe('checkReportsTo', () => {
    const person = (role: StaffRole, homeWardId: string | null = 'w1') => ({
      id: 'p',
      role,
      homeWardId,
    });
    it.each<[string, ReturnType<typeof person>, StaffFacts | null, boolean]>([
      ['worker -> inspector, same ward', person(Role.WORKER), staff(Role.INSPECTOR), true],
      ['worker -> inspector, other ward', person(Role.WORKER), staff(Role.INSPECTOR, 'w2'), false],
      [
        'worker -> ward inspector (skips a rank)',
        person(Role.WORKER),
        staff(Role.WARD_INSPECTOR),
        false,
      ],
      ['inspector -> ward inspector', person(Role.INSPECTOR), staff(Role.WARD_INSPECTOR), true],
      ['ward inspector -> admin', person(Role.WARD_INSPECTOR), staff(Role.ADMIN, null), true],
      ['office staff -> admin', person(Role.OFFICE_STAFF, null), staff(Role.ADMIN, null), true],
      [
        'office staff -> ward inspector',
        person(Role.OFFICE_STAFF, null),
        staff(Role.WARD_INSPECTOR),
        false,
      ],
      ['admin -> anyone', person(Role.ADMIN, null), staff(Role.ADMIN, null), false],
      ['deactivated manager', person(Role.WORKER), staff(Role.INSPECTOR, 'w1', 'm', false), false],
      ['self as manager', person(Role.INSPECTOR), staff(Role.WARD_INSPECTOR, 'w1', 'p'), false],
      ['no manager yet', person(Role.WORKER), null, true],
    ])('%s', (_label, p, manager, ok) => {
      const check = () => checkReportsTo(p, manager);
      if (ok) expect(check).not.toThrow();
      else expect(check).toThrow(StaffRuleError);
    });
  });

  it.each<[StaffRole, boolean, boolean]>([
    [Role.ADMIN, true, true],
    [Role.WARD_INSPECTOR, true, true],
    [Role.OFFICE_STAFF, true, true],
    [Role.WORKER, true, false],
    [Role.INSPECTOR, true, false],
    [Role.WORKER, false, true],
  ])('password for %s (given: %s) allowed -> %s', (role, hasPassword, ok) => {
    const check = () => checkPasswordAllowed(role, hasPassword);
    if (ok) expect(check).not.toThrow();
    else expect(check).toThrow(StaffRuleError);
  });

  describe('changesNeedSignOut', () => {
    const before = {
      role: Role.WORKER as StaffRole,
      homeWardId: 'w1',
      officeId: null,
      phone: '9812345678',
    };
    it.each<[string, Partial<typeof before & { isActive: boolean }>, boolean]>([
      ['name-only change', {}, false],
      ['deactivated', { isActive: false }, true],
      ['role changed', { role: Role.INSPECTOR }, true],
      ['ward changed', { homeWardId: 'w2' }, true],
      ['phone changed', { phone: '9812345679' }, true],
    ])('%s -> %s', (_label, change, expected) => {
      expect(changesNeedSignOut(before, { ...before, isActive: true, ...change })).toBe(expected);
    });
  });

  describe('changeBreaksReports', () => {
    const was = (role: StaffRole) => ({ role, homeWardId: 'w1', isActive: true });
    it.each([
      ['deactivating anyone', Role.ADMIN, { isActive: false }, 'DEACTIVATED'],
      ['changing the role', Role.INSPECTOR, { role: Role.WARD_INSPECTOR }, 'ROLE_CHANGED'],
      ['moving an inspector to another ward', Role.INSPECTOR, { homeWardId: 'w2' }, 'WARD_CHANGED'],
      ['moving a ward inspector', Role.WARD_INSPECTOR, { homeWardId: 'w2' }, 'WARD_CHANGED'],
      ["an admin's ward (reports need no ward)", Role.ADMIN, { homeWardId: 'w2' }, null],
      ['a new phone or name', Role.INSPECTOR, {}, null],
      ['re-activating', Role.INSPECTOR, { isActive: true }, null],
    ] as const)('%s -> %s', (_label, role, change, expected) => {
      expect(changeBreaksReports(was(role), { ...was(role), ...change })).toBe(expected);
    });
  });
});
