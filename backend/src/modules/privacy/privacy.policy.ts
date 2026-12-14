/** Consent rules as pure functions (no database, clock or Nest). */
import type { ConsentDecision, ConsentMethod } from './entities/privacy-consent.entity';

export type ConsentStatus = 'NONE' | ConsentDecision;

export interface ConsentAnswer {
  decision: ConsentDecision;
  noticeVersion: number;
  method: ConsentMethod;
}

/** Face data may be enrolled only under an acceptance of the notice in force. */
export function hasCurrentConsent(latest: ConsentAnswer | null, currentVersion: number): boolean {
  return latest?.decision === 'ACCEPTED' && latest.noticeVersion >= currentVersion;
}

/** The app asks when nobody answered yet, or when the notice changed since the answer. */
export function needsAnswer(latest: ConsentAnswer | null, currentVersion: number): boolean {
  return latest === null || latest.noticeVersion < currentVersion;
}

/** Saying no always stands at once: stored face data goes and tracking has no basis. */
export function isOptOut(decision: ConsentDecision): boolean {
  return decision !== 'ACCEPTED';
}

export type ConsentProblem = 'NOTICE_CHANGED' | 'OWN_ANSWER_STANDS';

/**
 * - Agreeing needs the notice in force; refusing or withdrawing works against any version.
 * - A paper form cannot overturn a "no" the person gave on their own phone.
 */
export function consentProblem(
  latest: ConsentAnswer | null,
  next: ConsentAnswer,
  currentVersion: number,
): ConsentProblem | null {
  if (next.decision !== 'ACCEPTED') return null;
  if (next.noticeVersion !== currentVersion) return 'NOTICE_CHANGED';
  if (next.method === 'PAPER' && latest?.method === 'APP' && isOptOut(latest.decision)) {
    return 'OWN_ANSWER_STANDS';
  }
  return null;
}

/** Answers of one person are strictly ordered in time, so "the newest" is never ambiguous. */
export function answerTime(now: Date, latestAt: Date | null): Date {
  return latestAt && latestAt.getTime() >= now.getTime() ? new Date(latestAt.getTime() + 1) : now;
}
