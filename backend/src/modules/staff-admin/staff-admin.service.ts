import { Injectable, Logger } from '@nestjs/common';
import { shiftChanged } from '../shifts/shift-notices.policy';
import type { EntityManager } from 'typeorm';
import { AuditWriter } from '../../shared/audit/audit-writer';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Role } from '../../shared/auth/roles';
import { Clock } from '../../shared/clock/clock';
import { UnitOfWork } from '../../shared/database/unit-of-work';
import { AppError } from '../../shared/errors/app-error';
import { ErrorCode } from '../../shared/errors/error-codes';
import { IdGenerator } from '../../shared/ids/id-generator';
import { passwordProblems } from '../auth/auth.policy';
import { AuthService } from '../auth/auth.service';
import { FaceEnrolmentService } from '../face/face-enrolment.service';
import type { OutgoingMessage } from '../notifications/notifications.policy';
import { NotificationsService } from '../notifications/notifications.service';
import { OfficesService } from '../offices/offices.service';
import { RostersService } from '../rosters/rosters.service';
import type { StaffProfileDto } from '../staff/dto/staff-profile.dto';
import { Staff } from '../staff/entities/staff.entity';
import { toStaffProfileDto } from '../staff/staff.mapper';
import {
  checkStaffLinks,
  normalizeEmployeeCode,
  normalizePhone,
  parseShiftTime,
  StaffRuleError,
} from '../staff/staff.policy';
import { StaffService, type StaffChanges } from '../staff/staff.service';
import { planStaffImport } from './staff-import.policy';
import { WardsService } from '../wards/wards.service';
import type {
  CreateStaffDto,
  ImportStaffDto,
  ImportStaffResultDto,
  ImportStaffRowResultDto,
  ListStaffQueryDto,
  RegisteredWorkerDto,
  RegisterWorkerDto,
  StaffPageDto,
  UpdateStaffDto,
} from './dto/staff-admin.dto';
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

const DEFAULT_SHIFT = { start: '06:00', end: '14:00' };

function facts(s: Staff): StaffFacts {
  return {
    id: s.id,
    role: s.role,
    homeWardId: s.homeWardId ?? null,
    reportsToId: s.reportsToId ?? null,
    isActive: Boolean(Number(s.isActive)),
  };
}

/** Format problems are 400; broken links and hierarchy are 422 (business rules). */
function asAppError(error: unknown, code: ErrorCode): never {
  if (error instanceof StaffRuleError) {
    throw new AppError(code, error.message, { field: error.field });
  }
  throw error;
}

/** Staff management (ADMIN writes; scoped reads for supervisors). Rules: staff + staff-admin policies. */
@Injectable()
export class StaffAdminService {
  private readonly logger = new Logger(StaffAdminService.name);

  constructor(
    private readonly staff: StaffService,
    private readonly wards: WardsService,
    private readonly offices: OfficesService,
    private readonly rosters: RostersService,
    private readonly notifications: NotificationsService,
    private readonly auth: AuthService,
    private readonly enrolment: FaceEnrolmentService,
    private readonly clock: Clock,
    private readonly ids: IdGenerator,
    private readonly uow: UnitOfWork,
    private readonly audit: AuditWriter,
  ) {}

  async list(actor: AuthUser, query: ListStaffQueryDto): Promise<StaffPageDto> {
    const scope = staffListScope(actor);
    if (scope.kind === 'NONE') throw new AppError(ErrorCode.FORBIDDEN);
    const [items, total] = await this.staff.findPage(
      {
        role: query.role,
        wardId: query.wardId,
        officeId: query.officeId,
        isActive: query.isActive,
        search: query.q?.trim() || undefined,
        ids: query.ids,
        visibleTo: scope.kind === 'WARD' ? scope : undefined,
      },
      (query.page - 1) * query.pageSize,
      query.pageSize,
    );
    return {
      items: items.map((s) => toStaffProfileDto(s, { showPhone: canSeeFullPhone(actor, s.id) })),
      page: query.page,
      pageSize: query.pageSize,
      total,
    };
  }

  /**
   * Creates staff from a spreadsheet, one row at a time through [create], so every rule
   * applies and each row commits on its own. Rows whose employee code is already on file
   * are left unchanged (EXISTS), so a file can be sent again after fixing failed rows.
   */
  async importStaff(actor: AuthUser, dto: ImportStaffDto): Promise<ImportStaffResultDto> {
    const wardIds = new Map<string, string>();
    for (let page = 1; ; page++) {
      const batch = await this.wards.list(page, 100);
      batch.items.forEach((w) => wardIds.set(w.code.toUpperCase(), w.id));
      if (page * 100 >= batch.total) break;
    }
    const officeIds = new Map((await this.offices.list()).map((o) => [o.code.toUpperCase(), o.id]));
    const { planned, rejected } = planStaffImport(dto.rows, { wardIds, officeIds });

    const results: ImportStaffRowResultDto[] = rejected.map((r) => ({
      row: r.row,
      employeeCode: r.employeeCode,
      status: 'FAILED',
      code: ErrorCode.VALIDATION_FAILED,
      reason: r.reason,
    }));
    const idByCode = new Map<string, string>();
    for (const p of planned) {
      const existing = await this.staff.findByEmployeeCode(p.employeeCode);
      if (existing) {
        idByCode.set(p.employeeCode, existing.id);
        results.push({ row: p.row, employeeCode: p.employeeCode, status: 'EXISTS', staffId: existing.id });
        continue;
      }
      try {
        let reportsToId: string | undefined;
        if (p.reportsToCode) {
          reportsToId =
            idByCode.get(p.reportsToCode) ?? (await this.staff.findByEmployeeCode(p.reportsToCode))?.id;
          if (!reportsToId) {
            throw new AppError(ErrorCode.RULE_VIOLATION, `No staff member with code ${p.reportsToCode} to report to`);
          }
        }
        const created = await this.create(actor, {
          employeeCode: p.employeeCode,
          fullName: p.fullName,
          fullNameMr: p.fullNameMr,
          phone: p.phone,
          role: p.role,
          homeWardId: p.homeWardId,
          officeId: p.officeId,
          reportsToId,
          department: p.department,
          shiftStart: p.shiftStart,
          shiftEnd: p.shiftEnd,
          initialPassword: p.initialPassword,
        });
        idByCode.set(p.employeeCode, created.id);
        results.push({ row: p.row, employeeCode: p.employeeCode, status: 'CREATED', staffId: created.id });
      } catch (error) {
        if (!(error instanceof AppError)) throw error;
        const problems = error.details?.problems;
        results.push({
          row: p.row,
          employeeCode: p.employeeCode,
          status: 'FAILED',
          code: error.code,
          reason: Array.isArray(problems) ? `${error.message}: ${problems.join('; ')}` : error.message,
        });
      }
    }
    results.sort((a, b) => a.row - b.row);
    const count = (status: ImportStaffRowResultDto['status']) => results.filter((r) => r.status === status).length;
    return { created: count('CREATED'), existing: count('EXISTS'), failed: count('FAILED'), results };
  }

  async get(actor: AuthUser, id: string): Promise<StaffProfileDto> {
    const target = await this.staff.findById(id);
    // Out-of-scope records answer 404, so supervisors cannot probe other wards for ids.
    if (!target || !canViewStaff(actor, facts(target))) {
      throw new AppError(ErrorCode.NOT_FOUND, 'Staff member not found', { id });
    }
    return toStaffProfileDto(target, { showPhone: canSeeFullPhone(actor, target.id) });
  }

  async create(actor: AuthUser, dto: CreateStaffDto): Promise<StaffProfileDto> {
    const staff = await this.createWith(dto);
    return toStaffProfileDto(staff, { showPhone: canSeeFullPhone(actor, staff.id) });
  }

  /**
   * A supervisor adds a worker under an inspector of their ward (an inspector: under themselves).
   * Only personal details come from the caller. The worker is active at once, joins the squad and
   * today's team when there is one, and the administrators hear about it.
   */
  async registerWorker(actor: AuthUser, dto: RegisterWorkerDto): Promise<RegisteredWorkerDto> {
    let leadId: string | null;
    try {
      leadId = squadLeadFor(actor, dto.inspectorId);
    } catch (error) {
      asAppError(error, ErrorCode.RULE_VIOLATION);
    }
    if (!leadId) throw new AppError(ErrorCode.FORBIDDEN);
    const lead = await this.staff.findById(leadId);
    try {
      checkSquadLead(actor, lead && facts(lead));
    } catch (error) {
      asAppError(error, ErrorCode.RULE_VIOLATION);
    }

    let placedToday = false;
    const staff = await this.createWith(
      {
        employeeCode: dto.employeeCode,
        fullName: dto.fullName,
        fullNameMr: dto.fullNameMr,
        phone: dto.phone,
        department: dto.department ?? lead!.department ?? undefined,
        shiftStart: dto.shiftStart ?? lead!.shiftStart,
        shiftEnd: dto.shiftEnd ?? lead!.shiftEnd,
        role: Role.WORKER,
        homeWardId: lead!.homeWardId!,
        reportsToId: lead!.id,
      },
      async (worker, tx) => {
        placedToday = await this.rosters.joinSquad(worker, lead!, actor.staffId, tx);
      },
    );

    const name = `${staff.fullName} (${staff.employeeCode})`;
    const nameMr = `${staff.fullNameMr ?? staff.fullName} (${staff.employeeCode})`;
    await this.tellAdmins(actor, staff, (by) => ({
      title: `New worker: ${name}`,
      titleMr: `नवीन कामगार: ${nameMr}`,
      body: `Added by ${by.en}, under ${lead!.fullName}. Active now.`,
      bodyMr: `${by.mr} यांनी ${lead!.fullNameMr ?? lead!.fullName} यांच्या पथकात जोडले. आता सक्रिय.`,
    }));
    if (actor.role === Role.INSPECTOR) {
      const wardInspector = await this.staff.findWardInspector(staff.homeWardId!);
      await this.tell(wardInspector ? [wardInspector.id] : [], {
        kind: 'SYSTEM',
        priority: 'NORMAL',
        title: `Enrol the face of ${name}`,
        titleMr: `${nameMr} यांचा चेहरा नोंदवा`,
        body: 'This new worker can check in only after agreeing to the privacy notice and face enrolment.',
        bodyMr: 'गोपनीयता सूचनेला संमती आणि चेहरा नोंदणी झाल्यावरच या नवीन कामगाराला चेक-इन करता येईल.',
        refType: 'STAFF',
        refId: staff.id,
      });
    }
    return {
      staff: toStaffProfileDto(staff, { showPhone: canSeeFullPhone(actor, staff.id) }),
      placedToday,
    };
  }

  /** A ward inspector makes a worker of their ward an inspector who reports to them. */
  async makeInspector(
    actor: AuthUser,
    id: string,
    expectedVersion: number,
  ): Promise<StaffProfileDto> {
    const target = await this.staff.findById(id);
    if (!target || !actor.homeWardId || target.homeWardId !== actor.homeWardId) {
      throw new AppError(ErrorCode.NOT_FOUND, 'Staff member not found', { id });
    }
    try {
      checkPromotion(facts(target));
    } catch (error) {
      asAppError(error, ErrorCode.RULE_VIOLATION);
    }
    const profile = await this.update(actor, id, {
      expectedVersion,
      role: Role.INSPECTOR,
      reportsToId: actor.staffId,
    });
    await this.tellAdmins(actor, target, (by) => ({
      title: `New inspector: ${target.fullName} (${target.employeeCode})`,
      titleMr: `नवीन निरीक्षक: ${target.fullNameMr ?? target.fullName} (${target.employeeCode})`,
      body: `Made an inspector by ${by.en}.`,
      bodyMr: `${by.mr} यांनी निरीक्षक केले.`,
    }));
    return profile;
  }

  private async tellAdmins(
    actor: AuthUser,
    about: Staff,
    text: (by: { en: string; mr: string }) => Pick<
      OutgoingMessage,
      'title' | 'titleMr' | 'body' | 'bodyMr'
    >,
  ): Promise<void> {
    const [by, admins] = await Promise.all([
      this.staff.findById(actor.staffId),
      this.staff.findIds({ role: Role.ADMIN, isActive: true }),
    ]);
    const en = by?.fullName ?? actor.role;
    await this.tell(admins, {
      kind: 'SYSTEM',
      priority: 'NORMAL',
      ...text({ en, mr: by?.fullNameMr ?? en }),
      refType: 'STAFF',
      refId: about.id,
    });
  }

  /** The change is already saved, so a failed message is logged and never undoes it. */
  private async tell(staffIds: readonly string[], message: OutgoingMessage): Promise<void> {
    try {
      await this.notifications.notify(staffIds, message);
    } catch (error) {
      this.logger.error({ err: error }, 'Could not notify about a staff change');
    }
  }

  /** Checks and stores a new person; `also` runs in the same transaction. */
  private async createWith(
    dto: CreateStaffDto,
    also?: (staff: Staff, tx: EntityManager) => Promise<void>,
  ): Promise<Staff> {
    let employeeCode: string, phone: string, shiftStart: string, shiftEnd: string;
    try {
      employeeCode = normalizeEmployeeCode(dto.employeeCode);
      phone = normalizePhone(dto.phone);
      shiftStart = parseShiftTime('shiftStart', dto.shiftStart ?? DEFAULT_SHIFT.start);
      shiftEnd = parseShiftTime('shiftEnd', dto.shiftEnd ?? DEFAULT_SHIFT.end);
    } catch (error) {
      asAppError(error, ErrorCode.VALIDATION_FAILED);
    }

    const links = {
      role: dto.role,
      homeWardId: dto.homeWardId ?? null,
      officeId: dto.officeId ?? null,
    };
    await this.checkLinks(links, { id: null, ...links }, dto.reportsToId ?? null);
    try {
      checkPasswordAllowed(dto.role, dto.initialPassword !== undefined);
    } catch (error) {
      asAppError(error, ErrorCode.RULE_VIOLATION);
    }
    if (dto.initialPassword !== undefined) {
      const problems = passwordProblems(dto.initialPassword, { employeeCode, phone });
      if (problems.length > 0)
        throw new AppError(ErrorCode.AUTH_WEAK_PASSWORD, undefined, { problems });
    }
    if (
      (await this.staff.findByEmployeeCode(employeeCode)) ||
      (await this.staff.findByPhone(phone))
    ) {
      throw new AppError(ErrorCode.STAFF_IDENTITY_TAKEN);
    }

    const now = this.clock.now();
    const staff: Staff = {
      id: this.ids.next(),
      employeeCode,
      fullName: dto.fullName.trim(),
      fullNameMr: dto.fullNameMr?.trim() ?? null,
      phone,
      role: dto.role,
      homeWardId: links.homeWardId,
      officeId: links.officeId,
      reportsToId: dto.reportsToId ?? null,
      department: dto.department?.trim() ?? null,
      shiftStart,
      shiftEnd,
      passwordHash: dto.initialPassword ? await this.auth.hashPassword(dto.initialPassword) : null,
      failedLogins: 0,
      lockedUntil: null,
      isActive: true,
      deactivatedAt: null,
      version: 1,
      createdAt: now,
      updatedAt: now,
    };
    await this.uow.run(async (tx) => {
      await this.staff.insert(staff, tx);
      await this.audit.write(tx, {
        action: 'STAFF_CREATED',
        entityType: 'staff',
        entityId: staff.id,
        details: {
          employeeCode,
          role: staff.role,
          homeWardId: staff.homeWardId,
          officeId: staff.officeId,
        },
      });
      await also?.(staff, tx);
    });
    return staff;
  }

  async update(actor: AuthUser, id: string, dto: UpdateStaffDto): Promise<StaffProfileDto> {
    const existing = await this.staff.findById(id);
    if (!existing) throw new AppError(ErrorCode.NOT_FOUND, 'Staff member not found', { id });
    if (existing.version !== dto.expectedVersion)
      throw this.versionConflict(existing.version, dto.expectedVersion);
    if (
      id === actor.staffId &&
      (dto.isActive === false || (dto.role && dto.role !== existing.role))
    ) {
      throw new AppError(
        ErrorCode.RULE_VIOLATION,
        'You cannot deactivate yourself or change your own role',
      );
    }

    const changes: StaffChanges = {};
    try {
      if (dto.phone !== undefined) changes.phone = normalizePhone(dto.phone);
      if (dto.shiftStart !== undefined)
        changes.shiftStart = parseShiftTime('shiftStart', dto.shiftStart);
      if (dto.shiftEnd !== undefined) changes.shiftEnd = parseShiftTime('shiftEnd', dto.shiftEnd);
    } catch (error) {
      asAppError(error, ErrorCode.VALIDATION_FAILED);
    }
    if (dto.fullName !== undefined) changes.fullName = dto.fullName.trim();
    if (dto.fullNameMr !== undefined) changes.fullNameMr = dto.fullNameMr?.trim() ?? null;
    if (dto.department !== undefined) changes.department = dto.department?.trim() ?? null;
    if (dto.role !== undefined) changes.role = dto.role;
    if (dto.homeWardId !== undefined) changes.homeWardId = dto.homeWardId;
    if (dto.officeId !== undefined) changes.officeId = dto.officeId;
    if (dto.reportsToId !== undefined) changes.reportsToId = dto.reportsToId;

    const after = {
      role: changes.role ?? existing.role,
      homeWardId:
        changes.homeWardId !== undefined ? changes.homeWardId : (existing.homeWardId ?? null),
      officeId: changes.officeId !== undefined ? changes.officeId : (existing.officeId ?? null),
      phone: changes.phone ?? existing.phone,
      isActive: dto.isActive ?? Boolean(Number(existing.isActive)),
    };
    const reportsToId =
      changes.reportsToId !== undefined ? changes.reportsToId : (existing.reportsToId ?? null);
    const linksChanged =
      changes.role !== undefined ||
      changes.homeWardId !== undefined ||
      changes.officeId !== undefined ||
      changes.reportsToId !== undefined;
    // People below come first: their lines must move before this person can change.
    const breaks = changeBreaksReports(
      {
        role: existing.role,
        homeWardId: existing.homeWardId ?? null,
        isActive: Boolean(Number(existing.isActive)),
      },
      after,
    );
    if (breaks) {
      const reports = await this.staff.findIds({ reportsToId: id, isActive: true });
      if (reports.length > 0) {
        throw new AppError(ErrorCode.STAFF_HAS_REPORTS, undefined, {
          reports: reports.length,
          change: breaks,
        });
      }
    }
    if (linksChanged) await this.checkLinks(after, { id, ...after }, reportsToId);
    // A role that loses web sign-in also loses its password.
    if (existing.passwordHash && changes.role !== undefined && !this.keepsPassword(after.role)) {
      changes.passwordHash = null;
    }

    if (changes.phone !== undefined && changes.phone !== existing.phone) {
      const holder = await this.staff.findByPhone(changes.phone);
      if (holder && holder.id !== id) throw new AppError(ErrorCode.STAFF_IDENTITY_TAKEN);
    }

    const now = this.clock.now();
    if (dto.isActive !== undefined && dto.isActive !== Boolean(Number(existing.isActive))) {
      changes.isActive = dto.isActive;
      changes.deactivatedAt = dto.isActive ? null : now;
    }
    changes.updatedAt = now;
    const signOut = changesNeedSignOut(existing, after);

    const updated = await this.uow.run(async (tx) => {
      const count = await this.staff.updateVersioned(id, dto.expectedVersion, changes, tx);
      if (count === 0) return 0;
      // The privacy notice promises face data goes when someone leaves service.
      const erased = changes.isActive === false ? await this.enrolment.eraseFor(id, tx) : 0;
      await this.audit.write(tx, {
        action: changes.isActive === false ? 'STAFF_DEACTIVATED' : 'STAFF_UPDATED',
        entityType: 'staff',
        entityId: id,
        details: {
          fields: Object.keys(changes).filter((k) => k !== 'updatedAt' && k !== 'passwordHash'),
          ...(changes.isActive === false ? { erasedTemplates: erased } : {}),
        },
      });
      if (existing.role === Role.WORKER && after.role === Role.INSPECTOR) {
        await this.rosters.becomeInspector(id, tx);
      }
      if (signOut) await this.auth.revokeAllFor(id, after.isActive ? 'ADMIN' : 'DEACTIVATED', tx);
      return count;
    });
    if (updated === 0) {
      const current = await this.staff.findById(id);
      throw this.versionConflict(current?.version ?? -1, dto.expectedVersion);
    }
    const shiftStart = changes.shiftStart ?? existing.shiftStart;
    const shiftEnd = changes.shiftEnd ?? existing.shiftEnd;
    if (
      id !== actor.staffId &&
      // The edit form sends every field; only a real change of times is news (HH:MM vs HH:MM:SS).
      (shiftStart.slice(0, 5) !== existing.shiftStart.slice(0, 5) ||
        shiftEnd.slice(0, 5) !== existing.shiftEnd.slice(0, 5))
    ) {
      const by = await this.staff.findById(actor.staffId);
      const en = by?.fullName ?? actor.role;
      await this.tell(
        [id],
        shiftChanged(id, {
          date: null,
          startTime: shiftStart,
          endTime: shiftEnd,
          by: { en, mr: by?.fullNameMr ?? en },
        }),
      );
    }
    return this.get(actor, id);
  }

  private keepsPassword(role: Staff['role']): boolean {
    try {
      checkPasswordAllowed(role, true);
      return true;
    } catch {
      return false;
    }
  }

  /** Role links (ward / office), that they exist, and the reporting line. */
  private async checkLinks(
    links: { role: Staff['role']; homeWardId: string | null; officeId: string | null },
    person: { id: string | null; role: Staff['role']; homeWardId: string | null },
    reportsToId: string | null,
  ): Promise<void> {
    try {
      checkStaffLinks(links);
    } catch (error) {
      asAppError(error, ErrorCode.RULE_VIOLATION);
    }
    if (links.homeWardId && !(await this.wards.exists(links.homeWardId))) {
      throw new AppError(ErrorCode.RULE_VIOLATION, 'Ward not found or inactive', {
        field: 'homeWardId',
      });
    }
    if (links.officeId && !(await this.offices.exists(links.officeId))) {
      throw new AppError(ErrorCode.RULE_VIOLATION, 'Office not found or inactive', {
        field: 'officeId',
      });
    }
    let manager: StaffFacts | null = null;
    if (reportsToId) {
      const found = await this.staff.findById(reportsToId);
      if (!found)
        throw new AppError(ErrorCode.RULE_VIOLATION, 'Manager not found', { field: 'reportsToId' });
      manager = facts(found);
    }
    try {
      checkReportsTo(person, manager);
    } catch (error) {
      asAppError(error, ErrorCode.RULE_VIOLATION);
    }
  }

  private versionConflict(currentVersion: number, expectedVersion: number): AppError {
    return new AppError(ErrorCode.VERSION_CONFLICT, undefined, { currentVersion, expectedVersion });
  }
}
