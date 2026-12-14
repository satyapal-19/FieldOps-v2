import { Injectable, Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import type { EntityManager } from 'typeorm';
import { ConsentsRepository } from './consents.repository';
import { PrivacyConsent } from './entities/privacy-consent.entity';
import { PRIVACY_NOTICE_VERSION } from './privacy-notice';
import { hasCurrentConsent, isOptOut } from './privacy.policy';

/** What other modules may ask about consent. Answers are written only by PrivacyService. */
@Injectable()
export class ConsentRecords {
  constructor(private readonly consents: ConsentsRepository) {}

  async hasAccepted(staffId: string, tx?: EntityManager): Promise<boolean> {
    return hasCurrentConsent(await this.consents.findLatest(staffId, tx), PRIVACY_NOTICE_VERSION);
  }

  /** Of these people, those whose current answer is no. */
  async optedOut(staffIds: readonly string[]): Promise<Set<string>> {
    const latest = await this.consents.findLatestFor(staffIds);
    return new Set([...latest.values()].filter((c) => isOptOut(c.decision)).map((c) => c.staffId));
  }
}

/**
 * Consent storage without the endpoints: the face module checks consent here, while
 * PrivacyModule needs the face module to erase templates, so the two stay free of a cycle.
 */
@Module({
  imports: [TypeOrmModule.forFeature([PrivacyConsent])],
  providers: [ConsentsRepository, ConsentRecords],
  exports: [ConsentsRepository, ConsentRecords],
})
export class ConsentRecordsModule {}
