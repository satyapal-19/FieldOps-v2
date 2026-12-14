import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { Clock } from '../../shared/clock/clock';
import { AppConfig } from '../../shared/config/app-config';
import { JobRunner } from '../../shared/jobs/job-runner';
import { slotKey } from '../attendance/jobs.policy';
import { LeaveService } from './leave.service';

/** Every 15 minutes, once across all instances: passes up corrections nobody answered in time. */
@Injectable()
export class LeaveScheduler {
  constructor(
    private readonly leave: LeaveService,
    private readonly runner: JobRunner,
    private readonly config: AppConfig,
    private readonly clock: Clock,
  ) {}

  @Cron('0 12,27,42,57 * * * *', { name: 'appeal-escalation' })
  async escalate(): Promise<void> {
    if (!this.config.jobs.enabled) return;
    try {
      await this.runner.run('appeal-escalation', slotKey(this.clock.now(), 15), 10, () =>
        this.leave.escalateOverdue(),
      );
    } catch {
      // JobRunner logged it and recorded FAILED; the next slot tries again.
    }
  }
}
