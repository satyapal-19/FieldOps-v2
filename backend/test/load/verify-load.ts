/** After a k6 run: exactly one attendance row per person and date, and what was stored. */
import '../../src/shared/config/load-env';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { DataSource } from 'typeorm';
import { AppModule } from '../../src/app.module';
import { AttendanceLog } from '../../src/modules/attendance/entities/attendance-log.entity';
import { LocationPing } from '../../src/modules/attendance/entities/location-ping.entity';

async function run(): Promise<void> {
  if (process.env.NODE_ENV !== 'test') throw new Error('Runs with NODE_ENV=test only.');
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error'] });
  const ds = app.get(DataSource);
  const logs = ds.getRepository(AttendanceLog);
  const total = await logs.count();
  const people = await logs
    .createQueryBuilder('a')
    .select('a.staffId', 'staffId')
    .addSelect('a.attendanceDate', 'date')
    .groupBy('a.staffId')
    .addGroupBy('a.attendanceDate')
    .getRawMany();
  const pings = await ds.getRepository(LocationPing).count();
  await app.close();
  process.stdout.write(
    `attendance rows ${total}, distinct person-days ${people.length}, duplicates ${total - people.length}, pings ${pings}\n`,
  );
  if (total !== people.length) process.exit(1);
}

run().catch((error: unknown) => {
  process.stderr.write(`Verify failed: ${String(error)}\n`);
  process.exit(1);
});
