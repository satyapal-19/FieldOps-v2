/**
 * Adds "Test Head Office" (the WCE Sangli campus) to the database of NODE_ENV. Safe to run again.
 *   npm run db:seed:test-office                        (development)
 * On a trial server, with NODE_ENV=production:
 *   node dist/database/seed/run-test-office.js --allow-production
 * Then choose this office for the testers on the Staff page. `npm run db:remove-demo` switches it off.
 */
import '../../shared/config/load-env';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module';
import { OfficesService } from '../../modules/offices/offices.service';
import { AppConfig } from '../../shared/config/app-config';
import { upsertTestHeadOffice } from './test-head-office';

async function run(): Promise<void> {
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error', 'warn'] });
  try {
    if (app.get(AppConfig).isProduction && !process.argv.includes('--allow-production')) {
      throw new Error('This is a production configuration: add --allow-production on a trial server.');
    }
    const o = await upsertTestHeadOffice(app.get(OfficesService));
    process.stdout.write(`${o.code} "${o.name}" is ready (buffer ${o.bufferMeters} m, version ${o.version}).\n`);
  } finally {
    await app.close();
  }
}

run().catch((error: unknown) => {
  process.stderr.write(`Test office seed failed: ${error instanceof Error ? error.stack : String(error)}\n`);
  process.exit(1);
});
