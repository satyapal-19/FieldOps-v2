import { Role } from '../../shared/auth/roles';
import { planStaffImport, type ImportRow } from './staff-import.policy';

const lookups = {
  wardIds: new Map([['W01', 'ward-1']]),
  officeIds: new Map([['HQ', 'office-1']]),
};

const worker: ImportRow = {
  employeeCode: 'smk-w-1',
  fullName: ' Sunil Patil ',
  phone: '9812345678',
  role: 'worker',
  wardCode: 'w01',
  reportsToCode: 'smk-i-1',
};

describe('planStaffImport', () => {
  it('normalises codes and roles and resolves the ward', () => {
    const { planned, rejected } = planStaffImport([worker], lookups);
    expect(rejected).toEqual([]);
    expect(planned).toEqual([
      expect.objectContaining({
        row: 1,
        employeeCode: 'SMK-W-1',
        fullName: 'Sunil Patil',
        role: Role.WORKER,
        homeWardId: 'ward-1',
        reportsToCode: 'SMK-I-1',
      }),
    ]);
  });

  it('creates managers first, keeping file order within a rank', () => {
    const rows: ImportRow[] = [
      worker,
      { ...worker, employeeCode: 'SMK-I-1', role: 'INSPECTOR', reportsToCode: 'SMK-WI-1' },
      { ...worker, employeeCode: 'SMK-W-2' },
      { employeeCode: 'SMK-WI-1', fullName: 'A', phone: '9812345670', role: 'WARD_INSPECTOR', wardCode: 'W01' },
    ];
    expect(planStaffImport(rows, lookups).planned.map((p) => p.employeeCode)).toEqual([
      'SMK-WI-1',
      'SMK-I-1',
      'SMK-W-1',
      'SMK-W-2',
    ]);
  });

  it.each<[string, Partial<ImportRow>, string]>([
    ['no employee code', { employeeCode: ' ' }, 'employeeCode is missing'],
    ['no name', { fullName: '' }, 'fullName is missing'],
    ['no phone', { phone: '' }, 'phone is missing'],
    ['unknown role', { role: 'CITIZEN' }, 'role must be one of'],
    ['field role without ward', { wardCode: '' }, 'wardCode is required for WORKER'],
    ['unknown ward', { wardCode: 'W99' }, 'no ward with code W99'],
    ['office staff without office', { role: 'OFFICE_STAFF', wardCode: '' }, 'officeCode is required'],
    ['unknown office', { role: 'OFFICE_STAFF', wardCode: '', officeCode: 'X' }, 'no office with code X'],
    ['admin with a ward', { role: 'ADMIN' }, 'ADMIN has no ward'],
    ['worker with an office', { officeCode: 'HQ' }, 'WORKER has no office'],
    ['reports to self', { reportsToCode: 'SMK-W-1' }, 'cannot report to themselves'],
  ])('rejects a row with %s', (_label, change, reason) => {
    const { planned, rejected } = planStaffImport([{ ...worker, ...change }], lookups);
    expect(planned).toEqual([]);
    expect(rejected).toHaveLength(1);
    expect(rejected[0].row).toBe(1);
    expect(rejected[0].reason).toContain(reason);
  });

  it('rejects the second row with the same employee code', () => {
    const { planned, rejected } = planStaffImport([worker, { ...worker, phone: '9812345679' }], lookups);
    expect(planned).toHaveLength(1);
    expect(rejected).toEqual([{ row: 2, employeeCode: 'SMK-W-1', reason: 'employeeCode appears twice in this file' }]);
  });

  it('accepts office staff with an office and no ward', () => {
    const { planned } = planStaffImport(
      [{ employeeCode: 'OS1', fullName: 'B', phone: '9812345671', role: 'OFFICE_STAFF', officeCode: 'hq' }],
      lookups,
    );
    expect(planned[0]).toMatchObject({ officeId: 'office-1', homeWardId: undefined });
  });
});
