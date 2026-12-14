import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { Clock } from '../../shared/clock/clock';
import { AppConfig } from '../../shared/config/app-config';
import { JobRunner } from '../../shared/jobs/job-runner';
import { dayToPlan } from './rosters.policy';
import { RostersService } from './rosters.service';

/**
 * Places the standing squads for the next day every evening, so nobody is locked out of check-in
 * because a ward inspector forgot. Each day is planned once (the lock's key is that day): whoever a
 * ward inspector removes afterwards stays removed. It keeps trying until morning if it fails.
 */
@Injectable()
export class RostersScheduler {
  constructor(
    private readonly rosters: RostersService,
    private readonly runner: JobRunner,
    private readonly config: AppConfig,
    private readonly clock: Clock,
  ) {}

  @Cron('0 5,35 * * * *', { name: 'daily-placements' })
  async placeSquads(): Promise<void> {
    if (!this.config.jobs.enabled) return;
    const day = dayToPlan(this.clock.now());
    if (!day) return;
    try {
      await this.runner.run('daily-placements', day, 25, () => this.rosters.placeAllSquads(day));
    } catch {
      // JobRunner logged it and recorded FAILED; the next slot tries again.
    }
  }
}
