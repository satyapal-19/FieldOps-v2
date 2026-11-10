import { MigrationInterface, QueryRunner, TableColumn } from 'typeorm';
import { migrationColumnTypes } from '../../shared/database/column-types';

/**
 * Temporary lock after repeated wrong passwords (SMKC section 6, login security). The count lives
 * in the database, so it holds across API processes, unlike the per-process rate limit.
 */
export class StaffLoginLock1793750400000 implements MigrationInterface {
  name = 'StaffLoginLock1793750400000';

  async up(queryRunner: QueryRunner): Promise<void> {
    const t = migrationColumnTypes(queryRunner.connection.options.type);
    await queryRunner.addColumns('staff', [
      new TableColumn({ name: 'failed_logins', ...t.int, default: 0 }),
      new TableColumn({ name: 'locked_until', type: t.timestamp, isNullable: true }),
    ]);
  }

  async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.dropColumn('staff', 'locked_until');
    await queryRunner.dropColumn('staff', 'failed_logins');
  }
}
