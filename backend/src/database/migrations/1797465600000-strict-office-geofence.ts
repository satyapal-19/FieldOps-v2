import { MigrationInterface, QueryRunner } from 'typeorm';

/**
 * Geofences are strict (user decision, 15 Dec 2026): only inside the premises counts. Offices
 * saved with the old 100 m allowance go to 0; an administrator can still set one per office.
 */
export class StrictOfficeGeofence1797465600000 implements MigrationInterface {
  name = 'StrictOfficeGeofence1797465600000';

  async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query('UPDATE "corporation_offices" SET "buffer_meters" = 0');
  }

  async down(): Promise<void> {
    // The earlier allowances are not kept; set them again on the "Wards and offices" page.
  }
}
