import { MigrationInterface, QueryRunner, TableCheck, TableColumn } from 'typeorm';
import { migrationColumnTypes } from '../../shared/database/column-types';

const OLD = `'BATTERY_DEAD', 'APP_CRASH', 'FIELD_RESCUE_DUTY', 'OUT_OF_NETWORK', 'OTHER'`;

const reasons = (list: string) =>
  new TableCheck({ name: 'ck_regularize_reason', expression: `"reason_type" IN (${list})` });

/**
 * Appeals when the system fails a worker: reasons for a failed face or GPS check, and when an
 * unanswered request was passed up (once) because its time limit ran out.
 */
export class AppealTimeLimit1797292800000 implements MigrationInterface {
  name = 'AppealTimeLimit1797292800000';

  async up(queryRunner: QueryRunner): Promise<void> {
    const t = migrationColumnTypes(queryRunner.connection.options.type);
    await queryRunner.addColumn(
      'regularization_requests',
      new TableColumn({ name: 'escalated_at', type: t.timestamp, isNullable: true }),
    );
    await queryRunner.dropCheckConstraint('regularization_requests', 'ck_regularize_reason');
    await queryRunner.createCheckConstraint(
      'regularization_requests',
      reasons(`${OLD}, 'FACE_NOT_MATCHED', 'GPS_FAILED'`),
    );
  }

  async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.dropCheckConstraint('regularization_requests', 'ck_regularize_reason');
    await queryRunner.createCheckConstraint('regularization_requests', reasons(OLD));
    await queryRunner.dropColumn('regularization_requests', 'escalated_at');
  }
}
