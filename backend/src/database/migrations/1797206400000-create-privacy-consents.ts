import { MigrationInterface, QueryRunner, Table, TableIndex } from 'typeorm';
import { migrationColumnTypes } from '../../shared/database/column-types';

/**
 * Answers to the staff privacy notice (DPDP Act 2023). Rows are only added, never changed: the
 * newest one per person is their current answer and the rest are the proof of what was agreed.
 */
export class CreatePrivacyConsents1797206400000 implements MigrationInterface {
  name = 'CreatePrivacyConsents1797206400000';

  async up(queryRunner: QueryRunner): Promise<void> {
    const t = migrationColumnTypes(queryRunner.connection.options.type);
    await queryRunner.createTable(
      new Table({
        name: 'privacy_consents',
        columns: [
          { name: 'id', type: t.varchar, length: '36', isPrimary: true },
          { name: 'client_uuid', type: t.varchar, length: '36' },
          { name: 'staff_id', type: t.varchar, length: '36' },
          { name: 'notice_version', ...t.int },
          { name: 'decision', type: t.varchar, length: '10' },
          { name: 'method', type: t.varchar, length: '10' },
          { name: 'language', type: t.varchar, length: '2' },
          { name: 'paper_ref', type: t.unicodeVarchar, length: '60', isNullable: true },
          { name: 'recorded_by_id', type: t.varchar, length: '36' },
          { name: 'decided_at', type: t.timestamp },
        ],
        uniques: [{ name: 'uq_privacy_consents_client', columnNames: ['client_uuid'] }],
        checks: [
          {
            name: 'ck_privacy_consents_decision',
            expression: '"decision" IN (\'ACCEPTED\', \'DECLINED\', \'WITHDRAWN\')',
          },
          { name: 'ck_privacy_consents_method', expression: '"method" IN (\'APP\', \'PAPER\')' },
        ],
        foreignKeys: [
          {
            name: 'fk_privacy_consents_staff',
            columnNames: ['staff_id'],
            referencedTableName: 'staff',
            referencedColumnNames: ['id'],
          },
          {
            name: 'fk_privacy_consents_recorder',
            columnNames: ['recorded_by_id'],
            referencedTableName: 'staff',
            referencedColumnNames: ['id'],
          },
        ],
      }),
    );
    await queryRunner.createIndex(
      'privacy_consents',
      new TableIndex({
        name: 'ix_privacy_consents_staff',
        columnNames: ['staff_id', 'decided_at'],
      }),
    );
  }

  async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.dropTable('privacy_consents');
  }
}
