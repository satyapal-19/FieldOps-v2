import { MigrationInterface, QueryRunner, TableColumn } from 'typeorm';
import { migrationColumnTypes } from '../../shared/database/column-types';

/**
 * A refresh token presented twice within a few minutes (a lost answer on a weak network, or the
 * app and its background job refreshing together) gets the same answer instead of revoking the
 * session, which had sent people back to the sign-in code every day. Keeps the replaced hash.
 */
export class RefreshReplay1797552000000 implements MigrationInterface {
  name = 'RefreshReplay1797552000000';

  async up(queryRunner: QueryRunner): Promise<void> {
    const t = migrationColumnTypes(queryRunner.connection.options.type);
    await queryRunner.addColumns('auth_sessions', [
      new TableColumn({ name: 'prev_refresh_hash', type: t.varchar, length: '64', isNullable: true }),
      new TableColumn({ name: 'prev_valid_until', type: t.timestamp, isNullable: true }),
    ]);
  }

  async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.dropColumn('auth_sessions', 'prev_valid_until');
    await queryRunner.dropColumn('auth_sessions', 'prev_refresh_hash');
  }
}
