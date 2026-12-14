import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { AuditWriter } from '../../shared/audit/audit-writer';
import type { AuthUser } from '../../shared/auth/auth-user';
import { Clock } from '../../shared/clock/clock';
import { AppConfig } from '../../shared/config/app-config';
import { isUniqueViolation } from '../../shared/database/db-errors';
import { UnitOfWork } from '../../shared/database/unit-of-work';
import { AppError } from '../../shared/errors/app-error';
import { ErrorCode } from '../../shared/errors/error-codes';
import { IdGenerator } from '../../shared/ids/id-generator';
import { canManageEnrolment } from '../face/face-enrolment.policy';
import { FaceEnrolmentService } from '../face/face-enrolment.service';
import { StaffService } from '../staff/staff.service';
import { VOICE_NOTE_RETENTION_DAYS } from '../uploads/uploads.policy';
import { ConsentsRepository } from './consents.repository';
import type {
  AnswerPrivacyNoticeDto,
  ConsentStateDto,
  PrivacyNoticeDto,
  RecordPaperConsentDto,
} from './dto/privacy.dto';
import type { ConsentMethod, PrivacyConsent } from './entities/privacy-consent.entity';
import {
  BACKUP_RETENTION_MONTHS,
  noticeTexts,
  PRIVACY_NOTICE_DATE,
  PRIVACY_NOTICE_VERSION,
} from './privacy-notice';
import {
  answerTime,
  consentProblem,
  hasCurrentConsent,
  isOptOut,
  needsAnswer,
} from './privacy.policy';

/** The published notice and each person's answer to it. Rules: privacy.policy. */
@Injectable()
export class PrivacyService implements OnModuleInit {
  private readonly logger = new Logger('Privacy');

  constructor(
    private readonly consents: ConsentsRepository,
    private readonly staff: StaffService,
    private readonly enrolment: FaceEnrolmentService,
    private readonly config: AppConfig,
    private readonly clock: Clock,
    private readonly ids: IdGenerator,
    private readonly uow: UnitOfWork,
    private readonly audit: AuditWriter,
  ) {}

  onModuleInit(): void {
    if (this.config.nodeEnv === 'production' && !this.config.privacyContact.name) {
      this.logger.warn('PRIVACY_CONTACT_NAME is not set: the privacy notice names no contact');
    }
  }

  notice(): PrivacyNoticeDto {
    const contact = this.config.privacyContact;
    return {
      version: PRIVACY_NOTICE_VERSION,
      publishedOn: PRIVACY_NOTICE_DATE,
      contactName: contact.name,
      contactPhone: contact.phone,
      contactEmail: contact.email,
      texts: noticeTexts({
        pingDays: this.config.jobs.pingRetentionDays,
        voiceDays: VOICE_NOTE_RETENTION_DAYS,
        backupMonths: BACKUP_RETENTION_MONTHS,
      }),
    };
  }

  async mine(actor: AuthUser): Promise<ConsentStateDto> {
    return this.state(actor.staffId, await this.consents.findLatest(actor.staffId));
  }

  async of(actor: AuthUser, staffId: string): Promise<ConsentStateDto> {
    await this.checkManages(actor, staffId);
    return this.state(staffId, await this.consents.findLatest(staffId));
  }

  /** The signed-in person's own answer, on their own phone. */
  answer(actor: AuthUser, dto: AnswerPrivacyNoticeDto): Promise<ConsentStateDto> {
    return this.store(actor, actor.staffId, dto, 'APP', null);
  }

  /** A signed paper form, for staff without a phone of their own. */
  async recordPaper(
    actor: AuthUser,
    staffId: string,
    dto: RecordPaperConsentDto,
  ): Promise<ConsentStateDto> {
    // Nobody vouches for their own paper form; they can answer in the app.
    if (staffId === actor.staffId) throw new AppError(ErrorCode.FORBIDDEN);
    await this.checkManages(actor, staffId);
    return this.store(actor, staffId, dto, 'PAPER', dto.paperRef.trim());
  }

  private async store(
    actor: AuthUser,
    staffId: string,
    dto: AnswerPrivacyNoticeDto,
    method: ConsentMethod,
    paperRef: string | null,
  ): Promise<ConsentStateDto> {
    if (await this.isReplay(dto.clientUuid, staffId)) {
      return this.state(staffId, await this.consents.findLatest(staffId));
    }
    const { noticeVersion, decision, language } = dto;
    try {
      const row = await this.uow.run(async (tx) => {
        // The staff row is the lock: an answer, an enrolment and a deactivation take turns.
        await this.staff.lock(staffId, tx);
        const latest = await this.consents.findLatest(staffId, tx);
        const problem = consentProblem(
          latest,
          { decision, noticeVersion, method },
          PRIVACY_NOTICE_VERSION,
        );
        if (problem === 'NOTICE_CHANGED') {
          throw new AppError(ErrorCode.PRIVACY_NOTICE_CHANGED, undefined, {
            currentVersion: PRIVACY_NOTICE_VERSION,
          });
        }
        if (problem) throw new AppError(ErrorCode.PRIVACY_OWN_ANSWER_STANDS);

        const answer: PrivacyConsent = {
          id: this.ids.next(),
          clientUuid: dto.clientUuid,
          staffId,
          noticeVersion,
          decision,
          method,
          language,
          paperRef,
          recordedById: actor.staffId,
          decidedAt: answerTime(this.clock.now(), latest?.decidedAt ?? null),
        };
        await this.consents.insert(answer, tx);
        const erased = isOptOut(decision) ? await this.enrolment.eraseFor(staffId, tx) : 0;
        await this.audit.write(tx, {
          action: `PRIVACY_${decision}`,
          entityType: 'staff',
          entityId: staffId,
          details: { noticeVersion, method, language, paperRef, erasedTemplates: erased },
        });
        return answer;
      });
      return this.state(staffId, row);
    } catch (error) {
      // The same answer sent twice at once: the first one counted.
      if (isUniqueViolation(error) && (await this.isReplay(dto.clientUuid, staffId))) {
        return this.state(staffId, await this.consents.findLatest(staffId));
      }
      throw error;
    }
  }

  private async isReplay(clientUuid: string, staffId: string): Promise<boolean> {
    const stored = await this.consents.findByClientUuid(clientUuid);
    if (stored && stored.staffId !== staffId) throw new AppError(ErrorCode.CONFLICT);
    return stored !== null;
  }

  private async checkManages(actor: AuthUser, staffId: string): Promise<void> {
    const person = await this.staff.findById(staffId);
    if (!person) throw new AppError(ErrorCode.NOT_FOUND, undefined, { staffId });
    if (!canManageEnrolment(actor, person)) throw new AppError(ErrorCode.FORBIDDEN);
  }

  private state(staffId: string, latest: PrivacyConsent | null): ConsentStateDto {
    return {
      staffId,
      status: latest?.decision ?? 'NONE',
      needsAnswer: needsAnswer(latest, PRIVACY_NOTICE_VERSION),
      hasConsent: hasCurrentConsent(latest, PRIVACY_NOTICE_VERSION),
      currentVersion: PRIVACY_NOTICE_VERSION,
      answeredVersion: latest ? Number(latest.noticeVersion) : null,
      method: latest?.method ?? null,
      paperRef: latest?.paperRef ?? null,
      decidedAt: latest?.decidedAt.toISOString() ?? null,
    };
  }
}
