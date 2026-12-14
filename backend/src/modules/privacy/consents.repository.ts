import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { EntityManager, In, Repository } from 'typeorm';
import { PrivacyConsent } from './entities/privacy-consent.entity';

/** Oracle takes at most 1000 items in one IN list. */
const IN_LIMIT = 1000;

/** The only place that queries the privacy_consents table. */
@Injectable()
export class ConsentsRepository {
  constructor(
    @InjectRepository(PrivacyConsent) private readonly repo: Repository<PrivacyConsent>,
  ) {}

  private r(tx?: EntityManager): Repository<PrivacyConsent> {
    return tx ? tx.getRepository(PrivacyConsent) : this.repo;
  }

  findLatest(staffId: string, tx?: EntityManager): Promise<PrivacyConsent | null> {
    return this.r(tx).findOne({ where: { staffId }, order: { decidedAt: 'DESC' } });
  }

  /** The newest answer of each of these people (people who never answered are missing). */
  async findLatestFor(staffIds: readonly string[]): Promise<Map<string, PrivacyConsent>> {
    const latest = new Map<string, PrivacyConsent>();
    for (let i = 0; i < staffIds.length; i += IN_LIMIT) {
      const rows = await this.repo.find({
        where: { staffId: In(staffIds.slice(i, i + IN_LIMIT)) },
        order: { decidedAt: 'ASC' },
      });
      rows.forEach((row) => latest.set(row.staffId, row));
    }
    return latest;
  }

  findByClientUuid(clientUuid: string): Promise<PrivacyConsent | null> {
    return this.repo.findOne({ where: { clientUuid } });
  }

  async insert(row: PrivacyConsent, tx: EntityManager): Promise<void> {
    await this.r(tx).insert(row);
  }
}
