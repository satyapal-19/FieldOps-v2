import { Injectable, Logger } from '@nestjs/common';
import type { EntityManager } from 'typeorm';
import { AuditWriter } from '../../shared/audit/audit-writer';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Role } from '../../shared/auth/roles';
import { Clock } from '../../shared/clock/clock';
import { istDate } from '../../shared/clock/ist';
import { AppConfig } from '../../shared/config/app-config';
import { isUniqueViolation } from '../../shared/database/db-errors';
import { UnitOfWork } from '../../shared/database/unit-of-work';
import { AppError } from '../../shared/errors/app-error';
import { ErrorCode } from '../../shared/errors/error-codes';
import { IdGenerator } from '../../shared/ids/id-generator';
import type { OutgoingMessage } from '../notifications/notifications.policy';
import { NotificationsService } from '../notifications/notifications.service';
import type { Staff } from '../staff/entities/staff.entity';
import { StaffService } from '../staff/staff.service';
import type {
  CreateLeaveDto,
  CreateRegularizationDto,
  LeavePageDto,
  LeaveRequestDto,
  ListRegularizationsQueryDto,
  ListRequestsQueryDto,
  RegularizationPageDto,
  RegularizationRequestDto,
  ReviewRequestDto,
} from './dto/leave.dto';
import { LeaveRequest, ReviewStatus } from './entities/leave-request.entity';
import { RegularizationRequest } from './entities/regularization-request.entity';
import {
  canReview,
  checkCancellable,
  checkLeaveDates,
  checkRegularizationDate,
  checkReviewable,
  escalatesTo,
  isOverdue,
  LeaveRuleError,
  overdueCutoff,
  RequesterFacts,
  requestScope,
  reviewDueAt,
} from './leave.policy';
import { LeaveRepository, RequestFilter, ReviewChanges } from './leave.repository';

type Reviewable = Pick<
  LeaveRequest,
  | 'id'
  | 'staffId'
  | 'status'
  | 'reviewedById'
  | 'reviewedAt'
  | 'reviewNote'
  | 'version'
  | 'createdAt'
>;

function reviewFields(r: Reviewable) {
  return {
    id: r.id,
    staffId: r.staffId,
    status: r.status,
    reviewedById: r.reviewedById ?? null,
    reviewedAt: r.reviewedAt ? r.reviewedAt.toISOString() : null,
    reviewNote: r.reviewNote ?? null,
    version: Number(r.version),
    createdAt: r.createdAt.toISOString(),
  };
}

export function toLeaveDto(l: LeaveRequest): LeaveRequestDto {
  return {
    ...reviewFields(l),
    leaveType: l.leaveType,
    fromDate: l.fromDate,
    toDate: l.toDate,
    daysCount: Number(l.daysCount),
    reason: l.reason ?? null,
  };
}

export function toRegularizationDto(
  r: RegularizationRequest,
  now: Date,
  reviewHours: number,
): RegularizationRequestDto {
  return {
    ...reviewFields(r),
    attendanceDate: r.attendanceDate,
    reasonType: r.reasonType,
    explanation: r.explanation,
    dueAt: reviewDueAt(r.createdAt, reviewHours).toISOString(),
    isOverdue: isOverdue(r, now, reviewHours),
    escalatedAt: r.escalatedAt ? r.escalatedAt.toISOString() : null,
  };
}

/** Escalations per run; the next run takes the rest. */
const ESCALATE_BATCH = 500;

function rule<T>(fn: () => T): T {
  try {
    return fn();
  } catch (error) {
    if (error instanceof LeaveRuleError) {
      throw new AppError(ErrorCode.RULE_VIOLATION, error.message, { field: error.field });
    }
    throw error;
  }
}

/**
 * Leave and attendance-regularization requests: staff ask for themselves; the line manager
 * reviews (leave.policy). Approving a regularization records the decision; the attendance engine
 * (Phase 2) applies it to the day's attendance as REGULARIZED.
 */
@Injectable()
export class LeaveService {
  private readonly logger = new Logger(LeaveService.name);

  constructor(
    private readonly repo: LeaveRepository,
    private readonly staff: StaffService,
    private readonly notifications: NotificationsService,
    private readonly config: AppConfig,
    private readonly clock: Clock,
    private readonly ids: IdGenerator,
    private readonly uow: UnitOfWork,
    private readonly audit: AuditWriter,
  ) {}

  /** For the attendance engine: is this person on approved leave on an IST date? */
  async isOnApprovedLeave(staffId: string, date: string): Promise<boolean> {
    return (await this.repo.findApprovedLeaveOn(staffId, date)) !== null;
  }

  /** For the day-close job: approved corrections of attendance dates in [from, to]. */
  approvedRegularizations(from: string, to: string): Promise<{ staffId: string; attendanceDate: string; reviewedAt: Date | null }[]> {
    return this.repo.findApprovedRegularizations(from, to);
  }

  /** For the daily ward summary: everyone on approved leave on an IST date. */
  staffOnLeave(date: string): Promise<Set<string>> {
    return this.repo.findStaffOnLeave(date);
  }

  // ------------------------------------------------------------ Leave

  async listLeave(actor: AuthUser, q: ListRequestsQueryDto): Promise<LeavePageDto> {
    const filter = await this.filterFor(actor, q);
    const [items, total] = await this.repo.findLeavePage(
      filter,
      (q.page - 1) * q.pageSize,
      q.pageSize,
    );
    return { items: items.map(toLeaveDto), page: q.page, pageSize: q.pageSize, total };
  }

  async getLeave(actor: AuthUser, id: string): Promise<LeaveRequestDto> {
    const row = await this.repo.findLeave(id);
    if (!row || !(await this.canSee(actor, row.staffId))) throw this.notFound(id);
    return toLeaveDto(row);
  }

  async requestLeave(actor: AuthUser, dto: CreateLeaveDto): Promise<LeaveRequestDto> {
    if (dto.clientUuid) {
      const previous = await this.repo.findLeaveByClientUuid(dto.clientUuid);
      if (previous) return toLeaveDto(this.ownRetry(actor, previous));
    }
    const daysCount = rule(() =>
      checkLeaveDates(dto.leaveType, dto.fromDate, dto.toDate, this.today()),
    );
    const now = this.clock.now();
    const row: LeaveRequest = {
      id: this.ids.next(),
      clientUuid: dto.clientUuid ?? null,
      staffId: actor.staffId,
      leaveType: dto.leaveType,
      fromDate: dto.fromDate,
      toDate: dto.toDate,
      daysCount,
      reason: dto.reason?.trim() ?? null,
      status: 'PENDING',
      reviewedById: null,
      reviewedAt: null,
      reviewNote: null,
      version: 1,
      createdAt: now,
      updatedAt: now,
    };
    try {
      await this.uow.run(async (tx) => {
        const clash = await this.repo.findOverlappingLeave(
          actor.staffId,
          dto.fromDate,
          dto.toDate,
          tx,
        );
        if (clash) {
          throw new AppError(ErrorCode.LEAVE_OVERLAP, undefined, {
            existingId: clash.id,
            status: clash.status,
          });
        }
        await this.repo.insertLeave(row, tx);
        await this.audit.write(tx, {
          action: 'LEAVE_REQUESTED',
          entityType: 'leave_request',
          entityId: row.id,
          details: {
            leaveType: row.leaveType,
            fromDate: row.fromDate,
            toDate: row.toDate,
            daysCount,
          },
        });
      });
    } catch (error) {
      // Two sends of the same offline request raced: the first one won.
      if (dto.clientUuid && isUniqueViolation(error)) {
        const winner = await this.repo.findLeaveByClientUuid(dto.clientUuid);
        if (winner) return toLeaveDto(this.ownRetry(actor, winner));
      }
      throw error;
    }
    return toLeaveDto(row);
  }

  async reviewLeave(actor: AuthUser, id: string, dto: ReviewRequestDto): Promise<LeaveRequestDto> {
    const row = await this.repo.findLeave(id);
    if (!row) throw this.notFound(id);
    await this.authorizeReview(actor, row.staffId, id);
    rule(() => checkReviewable(row.status));
    const changes = this.decision(actor, dto);
    await this.apply(
      row,
      dto.expectedVersion,
      changes,
      (tx) => this.repo.updateLeave(id, dto.expectedVersion, row.status, changes, tx),
      `LEAVE_${dto.decision}`,
      'leave_request',
    );
    return toLeaveDto((await this.repo.findLeave(id))!);
  }

  async cancelLeave(
    actor: AuthUser,
    id: string,
    expectedVersion: number,
  ): Promise<LeaveRequestDto> {
    const row = await this.repo.findLeave(id);
    if (!row || !(await this.canSee(actor, row.staffId))) throw this.notFound(id);
    if (row.staffId !== actor.staffId)
      throw new AppError(ErrorCode.FORBIDDEN, 'Only the requester can cancel');
    rule(() => checkCancellable(row.status, row.fromDate, this.today()));
    const changes: ReviewChanges = { status: 'CANCELLED', updatedAt: this.clock.now() };
    await this.apply(
      row,
      expectedVersion,
      changes,
      (tx) => this.repo.updateLeave(id, expectedVersion, row.status, changes, tx),
      'LEAVE_CANCELLED',
      'leave_request',
    );
    return toLeaveDto((await this.repo.findLeave(id))!);
  }

  // ------------------------------------------------------------ Regularization

  async listRegularizations(
    actor: AuthUser,
    q: ListRegularizationsQueryDto,
  ): Promise<RegularizationPageDto> {
    const filter = await this.filterFor(actor, q);
    if (q.toReview) filter.notStaffId = actor.staffId;
    if (q.overdue) {
      filter.pendingSince = overdueCutoff(this.clock.now(), this.config.regularizationReviewHours);
    }
    const [items, total] = await this.repo.findRegularizationPage(
      filter,
      (q.page - 1) * q.pageSize,
      q.pageSize,
    );
    return { items: items.map((r) => this.regularizationDto(r)), page: q.page, pageSize: q.pageSize, total };
  }

  async getRegularization(actor: AuthUser, id: string): Promise<RegularizationRequestDto> {
    const row = await this.repo.findRegularization(id);
    if (!row || !(await this.canSee(actor, row.staffId))) throw this.notFound(id);
    return this.regularizationDto(row);
  }

  async requestRegularization(
    actor: AuthUser,
    dto: CreateRegularizationDto,
  ): Promise<RegularizationRequestDto> {
    if (dto.clientUuid) {
      const previous = await this.repo.findRegularizationByClientUuid(dto.clientUuid);
      if (previous) return this.regularizationDto(this.ownRetry(actor, previous));
    }
    rule(() => checkRegularizationDate(dto.attendanceDate, this.today()));
    const now = this.clock.now();
    const row: RegularizationRequest = {
      id: this.ids.next(),
      clientUuid: dto.clientUuid ?? null,
      staffId: actor.staffId,
      attendanceDate: dto.attendanceDate,
      reasonType: dto.reasonType,
      explanation: dto.explanation.trim(),
      status: 'PENDING',
      reviewedById: null,
      reviewedAt: null,
      reviewNote: null,
      escalatedAt: null,
      version: 1,
      createdAt: now,
      updatedAt: now,
    };
    try {
      await this.uow.run(async (tx) => {
        const open = await this.repo.findOpenRegularization(actor.staffId, dto.attendanceDate, tx);
        if (open)
          throw new AppError(ErrorCode.REGULARIZATION_EXISTS, undefined, { existingId: open.id });
        await this.repo.insertRegularization(row, tx);
        await this.audit.write(tx, {
          action: 'REGULARIZATION_REQUESTED',
          entityType: 'regularization_request',
          entityId: row.id,
          details: { attendanceDate: row.attendanceDate, reasonType: row.reasonType },
        });
      });
    } catch (error) {
      if (dto.clientUuid && isUniqueViolation(error)) {
        const winner = await this.repo.findRegularizationByClientUuid(dto.clientUuid);
        if (winner) return this.regularizationDto(this.ownRetry(actor, winner));
      }
      throw error;
    }
    await this.tellReviewer(row);
    return this.regularizationDto(row);
  }

  async reviewRegularization(
    actor: AuthUser,
    id: string,
    dto: ReviewRequestDto,
  ): Promise<RegularizationRequestDto> {
    const row = await this.repo.findRegularization(id);
    if (!row) throw this.notFound(id);
    await this.authorizeReview(actor, row.staffId, id);
    rule(() => checkReviewable(row.status));
    const changes = this.decision(actor, dto);
    await this.apply(
      row,
      dto.expectedVersion,
      changes,
      (tx) => this.repo.updateRegularization(id, dto.expectedVersion, row.status, changes, tx),
      `REGULARIZATION_${dto.decision}`,
      'regularization_request',
    );
    const decided = (await this.repo.findRegularization(id))!;
    await this.tellRequester(decided);
    return this.regularizationDto(decided);
  }

  async cancelRegularization(
    actor: AuthUser,
    id: string,
    expectedVersion: number,
  ): Promise<RegularizationRequestDto> {
    const row = await this.repo.findRegularization(id);
    if (!row || !(await this.canSee(actor, row.staffId))) throw this.notFound(id);
    if (row.staffId !== actor.staffId)
      throw new AppError(ErrorCode.FORBIDDEN, 'Only the requester can cancel');
    // Only pending regularizations can be withdrawn (an approved one has corrected attendance).
    rule(() => checkCancellable(row.status, null, this.today()));
    const changes: ReviewChanges = { status: 'CANCELLED', updatedAt: this.clock.now() };
    await this.apply(
      row,
      expectedVersion,
      changes,
      (tx) => this.repo.updateRegularization(id, expectedVersion, row.status, changes, tx),
      'REGULARIZATION_CANCELLED',
      'regularization_request',
    );
    return this.regularizationDto((await this.repo.findRegularization(id))!);
  }

  /**
   * Scheduled: requests nobody answered in time go to the next senior, once. Nothing is approved
   * automatically. Returns a one-line result for job_locks.
   */
  async escalateOverdue(): Promise<string> {
    const now = this.clock.now();
    const cutoff = overdueCutoff(now, this.config.regularizationReviewHours);
    let escalated = 0;
    for (const row of await this.repo.findToEscalate(cutoff, ESCALATE_BATCH)) {
      const person = await this.staff.findById(row.staffId);
      if (!person) continue;
      const to = await this.seniorsFor(person);
      const done = await this.uow.run(async (tx) => {
        if ((await this.repo.markEscalated(row.id, now, tx)) === 0) return false;
        await this.audit.write(tx, {
          action: 'REGULARIZATION_ESCALATED',
          entityType: 'regularization_request',
          entityId: row.id,
          actorRole: 'SYSTEM',
          details: { to, createdAt: row.createdAt.toISOString() },
        });
        return true;
      });
      if (!done) continue;
      escalated++;
      const hours = this.config.regularizationReviewHours;
      await this.tell([...to, ...(person.reportsToId ? [person.reportsToId] : [])], {
        ...this.about(row),
        title: `Overdue: attendance correction for ${row.attendanceDate}`,
        titleMr: `मुदत संपली: ${row.attendanceDate} ची हजेरी दुरुस्ती`,
        body: `${person.fullName} (${person.employeeCode}) has waited more than ${hours} hours for an answer.`,
        bodyMr: `${person.fullNameMr ?? person.fullName} (${person.employeeCode}) यांना ${hours} तासांहून अधिक काळ उत्तर मिळालेले नाही.`,
      });
    }
    return `passed up ${escalated} overdue corrections`;
  }

  /** The next senior past the line manager (escalatesTo); administrators when there is none. */
  private async seniorsFor(person: Staff): Promise<string[]> {
    if (escalatesTo(this.facts(person)) === 'WARD_INSPECTOR') {
      const wardInspector = await this.staff.findWardInspector(person.homeWardId!);
      if (wardInspector) return [wardInspector.id];
    }
    const admins = await this.staff.findIds({ role: Role.ADMIN, isActive: true });
    return admins.filter((id) => id !== person.id);
  }

  private async tellReviewer(row: RegularizationRequest): Promise<void> {
    const person = await this.staff.findById(row.staffId);
    if (!person) return;
    const due = this.config.regularizationReviewHours;
    await this.tell(person.reportsToId ? [person.reportsToId] : await this.seniorsFor(person), {
      ...this.about(row),
      title: `Attendance correction to review: ${person.fullName}`,
      titleMr: `हजेरी दुरुस्ती विनंती: ${person.fullNameMr ?? person.fullName}`,
      body: `For ${row.attendanceDate}. Please answer within ${due} hours.`,
      bodyMr: `दिनांक ${row.attendanceDate}. कृपया ${due} तासांच्या आत उत्तर द्या.`,
    });
  }

  private async tellRequester(row: RegularizationRequest): Promise<void> {
    const ok = row.status === 'APPROVED';
    await this.tell([row.staffId], {
      kind: 'REQUEST',
      priority: 'NORMAL',
      title: `Attendance correction for ${row.attendanceDate} ${ok ? 'approved' : 'rejected'}`,
      titleMr: `${row.attendanceDate} ची हजेरी दुरुस्ती ${ok ? 'मंजूर' : 'नामंजूर'}`,
      body: row.reviewNote,
      bodyMr: row.reviewNote,
      refType: 'REGULARIZATION',
      refId: row.id,
    });
  }

  private about(
    row: RegularizationRequest,
  ): Pick<OutgoingMessage, 'kind' | 'priority' | 'refType' | 'refId'> {
    return { kind: 'REQUEST', priority: 'NORMAL', refType: 'REGULARIZATION', refId: row.id };
  }

  /** The request is already saved, so a failed message is logged and never undoes it. */
  private async tell(staffIds: readonly string[], message: OutgoingMessage): Promise<void> {
    try {
      await this.notifications.notify(staffIds, message);
    } catch (error) {
      this.logger.error({ err: error }, 'Could not notify about a correction request');
    }
  }

  private regularizationDto(row: RegularizationRequest): RegularizationRequestDto {
    return toRegularizationDto(row, this.clock.now(), this.config.regularizationReviewHours);
  }

  // ------------------------------------------------------------ helpers

  /** The requester filter for lists: the caller's scope, narrowed to one person if asked. */
  private async filterFor(actor: AuthUser, q: ListRequestsQueryDto): Promise<RequestFilter> {
    const scope = requestScope(actor);
    let staffIds: string[] | undefined;
    if (scope.kind === 'WARD')
      staffIds = [...(await this.staff.findIds({ wardId: scope.wardId })), actor.staffId];
    else if (scope.kind === 'REPORTS') {
      staffIds = [...(await this.staff.findIds({ reportsToId: scope.managerId })), actor.staffId];
    } else if (scope.kind === 'SELF') staffIds = [actor.staffId];

    if (q.staffId) {
      if (staffIds && !staffIds.includes(q.staffId)) throw new AppError(ErrorCode.FORBIDDEN);
      staffIds = [q.staffId];
    }
    return { staffIds, status: q.status, from: q.from, to: q.to };
  }

  /** The requester themself, or anyone who could review their requests. */
  private async canSee(actor: AuthUser, requesterId: string): Promise<boolean> {
    if (requesterId === actor.staffId) return true;
    const requester = await this.requesterFacts(requesterId);
    return requester !== null && canReview(actor, requester);
  }

  private async authorizeReview(actor: AuthUser, requesterId: string, id: string): Promise<void> {
    if (requesterId === actor.staffId) {
      throw new AppError(ErrorCode.FORBIDDEN, 'You cannot review your own request');
    }
    const requester = await this.requesterFacts(requesterId);
    if (!requester || !canReview(actor, requester)) throw this.notFound(id);
  }

  private async requesterFacts(id: string): Promise<RequesterFacts | null> {
    const s = await this.staff.findById(id);
    return s ? this.facts(s) : null;
  }

  private facts(s: Staff): RequesterFacts {
    return {
      id: s.id,
      role: s.role,
      homeWardId: s.homeWardId ?? null,
      reportsToId: s.reportsToId ?? null,
    };
  }

  private decision(actor: AuthUser, dto: ReviewRequestDto): ReviewChanges {
    const now = this.clock.now();
    return {
      status: dto.decision,
      reviewedById: actor.staffId,
      reviewedAt: now,
      reviewNote: dto.note?.trim() ?? null,
      updatedAt: now,
    };
  }

  /** Runs a status change with its audit row in one transaction; 0 rows = someone got there first. */
  private async apply(
    row: { id: string; version: number; status: ReviewStatus },
    expectedVersion: number,
    changes: ReviewChanges,
    update: (tx: EntityManager) => Promise<number>,
    action: string,
    entityType: string,
  ): Promise<void> {
    if (Number(row.version) !== expectedVersion)
      throw this.versionConflict(row.version, expectedVersion);
    const count = await this.uow.run(async (tx) => {
      const n = await update(tx);
      if (n > 0) {
        await this.audit.write(tx, {
          action,
          entityType,
          entityId: row.id,
          details: { from: row.status, to: changes.status, note: changes.reviewNote ?? null },
        });
      }
      return n;
    });
    if (count === 0) throw this.versionConflict(row.version, expectedVersion);
  }

  private ownRetry<T extends { staffId: string }>(actor: AuthUser, previous: T): T {
    if (previous.staffId !== actor.staffId)
      throw new AppError(ErrorCode.CONFLICT, 'This clientUuid is already used');
    return previous;
  }

  private today(): string {
    return istDate(this.clock.now());
  }

  private notFound(id: string): AppError {
    return new AppError(ErrorCode.NOT_FOUND, 'Request not found', { id });
  }

  private versionConflict(currentVersion: number, expectedVersion: number): AppError {
    return new AppError(ErrorCode.VERSION_CONFLICT, undefined, {
      currentVersion: Number(currentVersion),
      expectedVersion,
    });
  }
}
