import { MigrationInterface, QueryRunner, TableColumn } from 'typeorm';
import { migrationColumnTypes } from '../../shared/database/column-types';

const COLUMNS: [table: string, column: string][] = [
  ['citizen_complaints', 'accuracy_m'],
  ['task_updates', 'accuracy_m'],
  ['messages', 'accuracy_m'],
  ['tamper_events', 'last_accuracy_m'],
];

/**
 * SMKC section 4 asks for latitude, longitude, timestamp and accuracy on every location.
 * Attendance, pings and spot checks had all four; these tables lacked the accuracy (metres).
 * Null for older rows and for devices that report none.
 */
export class GpsAccuracy1797379200000 implements MigrationInterface {
  name = 'GpsAccuracy1797379200000';

  async up(queryRunner: QueryRunner): Promise<void> {
    const t = migrationColumnTypes(queryRunner.connection.options.type);
    for (const [table, name] of COLUMNS) {
      await queryRunner.addColumn(
        table,
        new TableColumn({ name, ...t.decimal(8, 2), isNullable: true }),
      );
    }
  }

  async down(queryRunner: QueryRunner): Promise<void> {
    for (const [table, name] of [...COLUMNS].reverse()) await queryRunner.dropColumn(table, name);
  }
}
