/**
 * Loads two weeks of dummy work (see dummy-data.ts). Stop the API first, then:
 *   npm run db:seed:dummy
 * Web sign-ins get SEED_WEB_PASSWORD from .env.development, or --password (10+ letters and digits).
 */
process.env.JOBS_ENABLED = 'false'; // before the environment file is read: the clock is moved
import '../../shared/config/load-env';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module';
import { AppConfig } from '../../shared/config/app-config';
import { seedDummyData } from './dummy-data';

function argument(name: string): string | undefined {
  const at = process.argv.indexOf(`--${name}`);
  return at >= 0 ? process.argv[at + 1] : undefined;
}

async function run(): Promise<void> {
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error'] });
  try {
    const webPassword = argument('password') || app.get(AppConfig).seedWebPassword;
    if (!webPassword) throw new Error('Set SEED_WEB_PASSWORD in .env.development, or pass --password');
    const summary = await seedDummyData(app, { webPassword, days: Number(argument('days') ?? 14) });
    process.stdout.write(`Dummy data loaded:\n${JSON.stringify(summary, null, 2)}\n`);
  } finally {
    await app.close();
  }
}

run().catch((error: unknown) => {
  process.stderr.write(`Dummy seed failed: ${error instanceof Error ? error.stack : String(error)}\n`);
  process.exit(1);
});
