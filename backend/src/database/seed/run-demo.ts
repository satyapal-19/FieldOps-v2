/**
 * Loads the demo data (see demo-data.ts):
 *   npm run db:seed:demo -- --phone 9999999999 --name "Demo Main Worker" --password Demo@123456
 * Add --allow-production to run it against a production configuration (trial servers only).
 */
import '../../shared/config/load-env';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../../app.module';
import { seedDemoData } from './demo-data';

function argument(name: string): string | undefined {
  const at = process.argv.indexOf(`--${name}`);
  return at >= 0 ? process.argv[at + 1] : undefined;
}

async function run(): Promise<void> {
  const mainPhone = argument('phone');
  const webPassword = argument('password');
  if (!mainPhone || !webPassword) throw new Error('Pass --phone 10-digit-number --password web-password');
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error', 'warn'] });
  try {
    const summary = await seedDemoData(app, {
      mainPhone,
      mainName: argument('name') ?? 'Demo Main Worker',
      webPassword,
      allowProduction: process.argv.includes('--allow-production'),
    });
    process.stdout.write(`Demo data loaded:\n${JSON.stringify(summary, null, 2)}\n`);
  } finally {
    await app.close();
  }
}

run().catch((error: unknown) => {
  process.stderr.write(`Demo seed failed: ${error instanceof Error ? error.stack : String(error)}\n`);
  process.exit(1);
});
