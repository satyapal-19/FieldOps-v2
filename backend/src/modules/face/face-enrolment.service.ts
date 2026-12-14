import { Injectable, Logger } from '@nestjs/common';
import { AuditWriter } from '../../shared/audit/audit-writer';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Role } from '../../shared/auth/roles';
import { Clock } from '../../shared/clock/clock';
import { UnitOfWork } from '../../shared/database/unit-of-work';
import { AppError } from '../../shared/errors/app-error';
import { ErrorCode } from '../../shared/errors/error-codes';
import { IdGenerator } from '../../shared/ids/id-generator';
import type { EntityManager } from 'typeorm';
import { NotificationsService } from '../notifications/notifications.service';
import { ConsentRecords } from '../privacy/consent-records';
import type { Staff } from '../staff/entities/staff.entity';
import { StaffService } from '../staff/staff.service';
import type { Embedding } from './face.policy';
import type { FaceEnrolmentDto, FaceEnrolmentListDto } from './dto/face-enrolment.dto';
import { FaceTemplate } from './entities/face-template.entity';
import {
  canEnrolFace,
  canManageEnrolment,
  decodeEmbedding,
  encodeEmbedding,
  enrolmentPhotoProblem,
  MAX_ENROLMENT_PHOTOS,
} from './face-enrolment.policy';
import { FaceTemplatesRepository } from './face-templates.repository';
import { FaceEngine, FaceTemplateStore } from './local/local-face.verifier';
import { FACE_MODEL_NAME } from './local/onnx-face.engine';

function toDto(row: FaceTemplate): FaceEnrolmentDto {
  return { id: row.id, staffId: row.staffId, createdAt: row.createdAt.toISOString() };
}

/** What the local verifier matches against: this person's templates from the current model. */
@Injectable()
export class DbFaceTemplateStore extends FaceTemplateStore {
  constructor(private readonly templates: FaceTemplatesRepository) {
    super();
  }

  async embeddingsFor(staffId: string): Promise<Embedding[]> {
    const rows = await this.templates.findForStaff(staffId, FACE_MODEL_NAME);
    return rows.map((row) => decodeEmbedding(row.embedding));
  }
}

/** Adds, lists and clears a person's enrolment photos. Photos are dropped once embedded. */
@Injectable()
export class FaceEnrolmentService {
  private readonly logger = new Logger(FaceEnrolmentService.name);

  constructor(
    private readonly engine: FaceEngine,
    private readonly templates: FaceTemplatesRepository,
    private readonly staff: StaffService,
    private readonly consents: ConsentRecords,
    private readonly uow: UnitOfWork,
    private readonly clock: Clock,
    private readonly ids: IdGenerator,
    private readonly audit: AuditWriter,
    private readonly notifications: NotificationsService,
  ) {}

  async list(actor: AuthUser, staffId: string): Promise<FaceEnrolmentListDto> {
    await this.subject(actor, staffId, canEnrolFace);
    const rows = await this.templates.findForStaff(staffId, FACE_MODEL_NAME);
    return { items: rows.map(toDto), remaining: Math.max(0, MAX_ENROLMENT_PHOTOS - rows.length) };
  }

  async enrol(actor: AuthUser, staffId: string, image: Buffer): Promise<FaceEnrolmentDto> {
    const person = await this.subject(actor, staffId, canEnrolFace);
    await this.checkMayEnrol(person);
    // Models run before the transaction, so a slow analysis never holds a connection.
    const analysis = await this.engine.analyse(image);
    const problem = enrolmentPhotoProblem(analysis.faceCount);
    if (problem) throw new AppError(ErrorCode.FACE_ENROL_PHOTO_UNUSABLE, undefined, { reason: problem });

    const row = new FaceTemplate();
    row.id = this.ids.next();
    row.staffId = staffId;
    row.modelName = FACE_MODEL_NAME;
    row.embedding = encodeEmbedding(analysis.embedding);
    row.createdById = actor.staffId;
    row.createdAt = this.clock.now();

    await this.uow.run(async (tx) => {
      // Checked again under the lock: consent or employment may have ended meanwhile.
      await this.checkMayEnrol(await this.staff.lock(staffId, tx), tx);
      const existing = await this.templates.findForStaff(staffId, FACE_MODEL_NAME, tx);
      if (existing.length >= MAX_ENROLMENT_PHOTOS) {
        throw new AppError(ErrorCode.FACE_ENROL_LIMIT_REACHED, undefined, { limit: MAX_ENROLMENT_PHOTOS });
      }
      await this.templates.insert(row, tx);
      await this.audit.write(tx, {
        action: 'FACE_ENROLLED',
        entityType: 'staff',
        entityId: staffId,
        details: { templateId: row.id, modelName: row.modelName },
      });
    });
    if (actor.role === Role.INSPECTOR) await this.tellWardInspector(actor, person);
    return toDto(row);
  }

  /**
   * An inspector registers and enrols the same worker, so the ward inspector is told each time and
   * can check the person is real. The photo is already saved: a failed message never undoes it.
   */
  private async tellWardInspector(actor: AuthUser, person: Staff): Promise<void> {
    try {
      const [by, wardInspector] = await Promise.all([
        this.staff.findById(actor.staffId),
        person.homeWardId ? this.staff.findWardInspector(person.homeWardId) : null,
      ]);
      if (!wardInspector) return;
      const en = by?.fullName ?? actor.role;
      const mr = by?.fullNameMr ?? en;
      await this.notifications.notify([wardInspector.id], {
        kind: 'SYSTEM',
        priority: 'NORMAL',
        title: `Face photo added: ${person.fullName} (${person.employeeCode})`,
        titleMr: `चेहऱ्याचा फोटो जोडला: ${person.fullNameMr ?? person.fullName} (${person.employeeCode})`,
        body: `Added by ${en}. Please check that this is the right person.`,
        bodyMr: `${mr} यांनी जोडला. हीच योग्य व्यक्ती असल्याची कृपया खात्री करा.`,
        refType: 'STAFF',
        refId: person.id,
      });
    } catch (error) {
      this.logger.error({ err: error }, 'Could not notify about a face enrolment');
    }
  }

  async clear(actor: AuthUser, staffId: string): Promise<void> {
    await this.subject(actor, staffId, canManageEnrolment);
    await this.uow.run(async (tx) => {
      const removed = await this.templates.deleteForStaff(staffId, tx);
      await this.audit.write(tx, {
        action: 'FACE_ENROLMENT_CLEARED',
        entityType: 'staff',
        entityId: staffId,
        details: { removed },
      });
    });
  }

  /** Erases a person's face data inside the caller's transaction (leaving, or no consent). */
  eraseFor(staffId: string, tx: EntityManager): Promise<number> {
    return this.templates.deleteForStaff(staffId, tx);
  }

  /** Nightly safety net: face data of anyone no longer in service. Returns people cleared. */
  async eraseLeavers(): Promise<number> {
    const enrolled = await this.templates.staffWithTemplates();
    const active = await this.staff.findActiveIds(enrolled);
    let cleared = 0;
    for (const staffId of enrolled.filter((id) => !active.has(id))) {
      cleared += await this.uow.run(async (tx) => {
        const person = await this.staff.lock(staffId, tx);
        if (!person || Number(person.isActive) === 1) return 0; // back in service
        const removed = await this.eraseFor(staffId, tx);
        if (removed === 0) return 0;
        await this.audit.write(tx, {
          action: 'FACE_ENROLMENT_ERASED',
          entityType: 'staff',
          entityId: staffId,
          details: { removed, reason: 'LEFT_SERVICE' },
          actorRole: 'SYSTEM',
        });
        return 1;
      });
    }
    return cleared;
  }

  /** Face data needs someone in service who agreed to the notice in force. */
  private async checkMayEnrol(person: Staff | null, tx?: EntityManager): Promise<void> {
    if (!person) throw new AppError(ErrorCode.NOT_FOUND);
    if (Number(person.isActive) !== 1) throw new AppError(ErrorCode.AUTH_ACCOUNT_INACTIVE);
    if (!(await this.consents.hasAccepted(person.id, tx))) {
      throw new AppError(ErrorCode.PRIVACY_CONSENT_MISSING, undefined, { staffId: person.id });
    }
  }

  private async subject(
    actor: AuthUser,
    staffId: string,
    may: typeof canEnrolFace,
  ): Promise<Staff> {
    const person = await this.staff.findById(staffId);
    if (!person) throw new AppError(ErrorCode.NOT_FOUND, undefined, { staffId });
    if (!may(actor, person)) throw new AppError(ErrorCode.FORBIDDEN);
    return person;
  }
}
