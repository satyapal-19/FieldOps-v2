import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsInt, IsNotEmpty, IsString, IsUUID, MaxLength, Min } from 'class-validator';
import {
  CONSENT_DECISIONS,
  CONSENT_METHODS,
  type ConsentDecision,
  type ConsentMethod,
} from '../entities/privacy-consent.entity';
import { NOTICE_LANGUAGES, type NoticeLanguage } from '../privacy-notice';
import type { ConsentStatus } from '../privacy.policy';

export class PrivacyNoticeSectionDto {
  @ApiProperty({ example: 'what' }) key: string;
  @ApiProperty() heading: string;
  @ApiProperty() body: string;
}

export class PrivacyNoticeTextDto {
  @ApiProperty({ enum: NOTICE_LANGUAGES }) language: NoticeLanguage;
  @ApiProperty() title: string;
  @ApiProperty({ type: [PrivacyNoticeSectionDto] }) sections: PrivacyNoticeSectionDto[];
  @ApiProperty({ description: 'The sentence the person agrees to' }) consent: string;
}

export class PrivacyNoticeDto {
  @ApiProperty({ example: 1 }) version: number;
  @ApiProperty({ example: '2026-12-14' }) publishedOn: string;
  @ApiProperty({
    nullable: true,
    type: String,
    description: 'Who answers privacy questions; null until SMKMC names someone',
  })
  contactName: string | null;
  @ApiProperty({ nullable: true, type: String }) contactPhone: string | null;
  @ApiProperty({ nullable: true, type: String }) contactEmail: string | null;
  @ApiProperty({ type: [PrivacyNoticeTextDto] }) texts: PrivacyNoticeTextDto[];
}

export class AnswerPrivacyNoticeDto {
  @ApiProperty({ format: 'uuid', description: 'Same value on every retry of this answer' })
  @IsUUID()
  clientUuid: string;

  @ApiProperty({ example: 1, description: 'Version of the notice that was shown' })
  @IsInt()
  @Min(1)
  noticeVersion: number;

  @ApiProperty({ enum: CONSENT_DECISIONS })
  @IsIn(CONSENT_DECISIONS)
  decision: ConsentDecision;

  @ApiProperty({ enum: NOTICE_LANGUAGES, description: 'Language the notice was read in' })
  @IsIn(NOTICE_LANGUAGES)
  language: NoticeLanguage;
}

export class RecordPaperConsentDto extends AnswerPrivacyNoticeDto {
  @ApiProperty({
    example: 'Ward 4 consent file, no. 17',
    description: 'Where the signed form is filed',
  })
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  paperRef: string;
}

const CONSENT_STATUSES = ['NONE', ...CONSENT_DECISIONS] as const;

export class ConsentStateDto {
  @ApiProperty({ format: 'uuid' }) staffId: string;
  @ApiProperty({ enum: CONSENT_STATUSES }) status: ConsentStatus;
  @ApiProperty({ description: 'No answer yet, or the notice changed since' }) needsAnswer: boolean;
  @ApiProperty({ description: 'Face enrolment is allowed' }) hasConsent: boolean;
  @ApiProperty({ example: 1, description: 'The notice in force' }) currentVersion: number;
  @ApiProperty({ nullable: true, type: Number }) answeredVersion: number | null;
  @ApiProperty({ enum: CONSENT_METHODS, nullable: true, type: String })
  method: ConsentMethod | null;
  @ApiProperty({ nullable: true, type: String }) paperRef: string | null;
  @ApiProperty({ format: 'date-time', nullable: true, type: String }) decidedAt: string | null;
}
