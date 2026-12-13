import { Role, STAFF_ROLES, type StaffRole } from '../../shared/auth/roles';

/** One row of a staff import file, as the web sends it (codes, not ids). */
export interface ImportRow {
  employeeCode: string;
  fullName: string;
  fullNameMr?: string;
  phone: string;
  role: string;
  wardCode?: string;
  officeCode?: string;
  reportsToCode?: string;
  department?: string;
  shiftStart?: string;
  shiftEnd?: string;
  initialPassword?: string;
}

/** A row ready for the normal create, with codes resolved where the file alone allows. */
export interface PlannedRow {
  row: number;
  employeeCode: string;
  fullName: string;
  fullNameMr?: string;
  phone: string;
  role: StaffRole;
  homeWardId?: string;
  officeId?: string;
  /** Resolved by the service: the manager may be created earlier in the same import. */
  reportsToCode?: string;
  department?: string;
  shiftStart?: string;
  shiftEnd?: string;
  initialPassword?: string;
}

export interface RejectedRow {
  row: number;
  employeeCode: string;
  reason: string;
}

/** Managers are created before the people who report to them. */
const CREATE_ORDER: Record<StaffRole, number> = {
  [Role.ADMIN]: 0,
  [Role.WARD_INSPECTOR]: 1,
  [Role.OFFICE_STAFF]: 2,
  [Role.INSPECTOR]: 3,
  [Role.WORKER]: 4,
};

const FIELD_ROLES: readonly StaffRole[] = [Role.WARD_INSPECTOR, Role.INSPECTOR, Role.WORKER];

const clean = (value: string | undefined): string | undefined => {
  const v = value?.trim();
  return v ? v : undefined;
};

const code = (value: string | undefined): string | undefined => clean(value)?.toUpperCase();

/**
 * Checks what the file alone can tell and resolves ward and office codes.
 * Row numbers are 1-based data rows (the header is not counted). Rows come back in
 * creation order (by rank, then file order); everything the normal create checks
 * (phone format, shift times, reporting line, password strength) is left to it.
 */
export function planStaffImport(
  rows: readonly ImportRow[],
  lookups: { wardIds: ReadonlyMap<string, string>; officeIds: ReadonlyMap<string, string> },
): { planned: PlannedRow[]; rejected: RejectedRow[] } {
  const planned: PlannedRow[] = [];
  const rejected: RejectedRow[] = [];
  const seen = new Set<string>();

  rows.forEach((raw, index) => {
    const row = index + 1;
    const employeeCode = code(raw.employeeCode) ?? '';
    const reject = (reason: string) => rejected.push({ row, employeeCode, reason });

    if (!employeeCode) return reject('employeeCode is missing');
    if (seen.has(employeeCode)) return reject('employeeCode appears twice in this file');
    seen.add(employeeCode);

    const fullName = clean(raw.fullName);
    if (!fullName) return reject('fullName is missing');
    const phone = clean(raw.phone);
    if (!phone) return reject('phone is missing');

    const role = code(raw.role);
    if (!role || !(STAFF_ROLES as readonly string[]).includes(role)) {
      return reject(`role must be one of ${STAFF_ROLES.join(', ')}`);
    }
    const staffRole = role as StaffRole;

    const wardCode = code(raw.wardCode);
    const officeCode = code(raw.officeCode);
    let homeWardId: string | undefined;
    let officeId: string | undefined;
    if (FIELD_ROLES.includes(staffRole)) {
      if (!wardCode) return reject(`wardCode is required for ${staffRole}`);
      homeWardId = lookups.wardIds.get(wardCode);
      if (!homeWardId) return reject(`no ward with code ${wardCode}`);
    } else if (wardCode) {
      return reject(`${staffRole} has no ward; leave wardCode empty`);
    }
    if (staffRole === Role.OFFICE_STAFF) {
      if (!officeCode) return reject('officeCode is required for OFFICE_STAFF');
      officeId = lookups.officeIds.get(officeCode);
      if (!officeId) return reject(`no office with code ${officeCode}`);
    } else if (officeCode) {
      return reject(`${staffRole} has no office; leave officeCode empty`);
    }

    const reportsToCode = code(raw.reportsToCode);
    if (reportsToCode === employeeCode) return reject('a person cannot report to themselves');

    planned.push({
      row,
      employeeCode,
      fullName,
      fullNameMr: clean(raw.fullNameMr),
      phone,
      role: staffRole,
      homeWardId,
      officeId,
      reportsToCode,
      department: clean(raw.department),
      shiftStart: clean(raw.shiftStart),
      shiftEnd: clean(raw.shiftEnd),
      initialPassword: clean(raw.initialPassword),
    });
  });

  planned.sort((a, b) => CREATE_ORDER[a.role] - CREATE_ORDER[b.role] || a.row - b.row);
  return { planned, rejected };
}
