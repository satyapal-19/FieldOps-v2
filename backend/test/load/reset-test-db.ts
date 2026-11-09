/** Empties the test database, for exporting clean sample data. Refuses any other environment. */
import '../../src/shared/config/load-env';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { DataSource } from 'typeorm';
import { AppModule } from '../../src/app.module';
import { resetDatabase } from '../helpers';

async function run(): Promise<void> {
  if (process.env.NODE_ENV !== 'test') throw new Error('Only with NODE_ENV=test.');
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error'] });
  await resetDatabase(app.get(DataSource));
  await app.close();
}

void run();
