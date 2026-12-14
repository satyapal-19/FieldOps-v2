import { Column, Entity, PrimaryColumn } from 'typeorm';
import {
  intColumn,
  timestampType,
  unicodeVarcharType,
  varcharType,
} from '../../../shared/database/column-types';

export const CONSENT_DECISIONS = ['ACCEPTED', 'DECLINED', 'WITHDRAWN'] as const;
export type ConsentDecision = (typeof CONSENT_DECISIONS)[number];

/** APP: the person answered on their own phone. PAPER: a signed form, entered by a supervisor. */
export const CONSENT_METHODS = ['APP', 'PAPER'] as const;
export type ConsentMethod = (typeof CONSENT_METHODS)[number];

/** One answer to the privacy notice. Rows are only added; the newest is the current answer. */
@Entity({ name: 'privacy_consents' })
export class PrivacyConsent {
  @PrimaryColumn({ type: varcharType(), length: 36 })
  id: string;

  @Column({ name: 'client_uuid', type: varcharType(), length: 36, unique: true })
  clientUuid: string;

  @Column({ name: 'staff_id', type: varcharType(), length: 36 })
  staffId: string;

  @Column({ name: 'notice_version', ...intColumn() })
  noticeVersion: number;

  @Column({ type: varcharType(), length: 10 })
  decision: ConsentDecision;

  @Column({ type: varcharType(), length: 10 })
  method: ConsentMethod;

  /** The language the notice was read in. */
  @Column({ type: varcharType(), length: 2 })
  language: string;

  /** Where the signed form is filed (PAPER only). */
  @Column({ name: 'paper_ref', type: unicodeVarcharType(), length: 60, nullable: true })
  paperRef: string | null;

  @Column({ name: 'recorded_by_id', type: varcharType(), length: 36 })
  recordedById: string;

  @Column({ name: 'decided_at', type: timestampType() })
  decidedAt: Date;
}
