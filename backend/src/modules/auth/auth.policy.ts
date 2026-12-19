/**
 * Pure sign-in rules: OTP codes, secret hashing, refresh-token format, OTP attempt
 * decisions and password strength. No database, no Nest.
 */
import { createHmac, randomBytes, randomInt, timingSafeEqual } from 'node:crypto';

export const OTP_LENGTH = 6;

/** A uniformly random 6-digit code from the OS CSPRNG. */
export function generateOtp(): string {
  return String(randomInt(0, 10 ** OTP_LENGTH)).padStart(OTP_LENGTH, '0');
}

/** Keyed hash (HMAC-SHA256, hex). OTPs and refresh secrets are stored only as this. */
export function hashSecret(key: string, purpose: string, value: string): string {
  return createHmac('sha256', key).update(`${purpose}:${value}`).digest('hex');
}

/** Constant-time comparison of two hex digests. */
export function sameHash(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  return timingSafeEqual(Buffer.from(a, 'hex'), Buffer.from(b, 'hex'));
}

/** Refresh token = "<sessionId>.<random secret>". Only the secret's hash is stored. */
export function newRefreshSecret(): string {
  return randomBytes(32).toString('base64url');
}

/**
 * The secret that replaces `presented` at a refresh. Derived (keyed), not random, so presenting
 * the same token twice within the grace window returns the same new token: a phone whose answer
 * was lost on a weak network, or two parts of the app refreshing at once, end up with one token
 * instead of being treated as a stolen copy.
 */
export function rotatedRefreshSecret(key: string, sessionId: string, presented: string): string {
  return createHmac('sha256', key).update(`rotate:${sessionId}:${presented}`).digest('base64url');
}

/** How long the token just replaced may be presented again for the same answer. */
export const REFRESH_REPLAY_GRACE_SECONDS = 300;

export type RefreshDecision = 'ROTATE' | 'REPLAY' | 'REUSE';

/**
 * What a presented refresh token gets. ROTATE: it is the current one. REPLAY: it is the one just
 * replaced, within the grace window, and nothing has rotated since (`expectedCurrentHash`, the
 * hash of the secret it would rotate to, is still current): answer with that same new token.
 * Anything else is reuse of an old token, which revokes the session.
 */
export function refreshDecision(
  session: { refreshHash: string; prevRefreshHash: string | null; prevValidUntil: Date | null },
  presentedHash: string,
  expectedCurrentHash: string,
  now: Date,
): RefreshDecision {
  if (sameHash(session.refreshHash, presentedHash)) return 'ROTATE';
  const replay =
    session.prevRefreshHash !== null &&
    session.prevValidUntil !== null &&
    now.getTime() <= session.prevValidUntil.getTime() &&
    sameHash(session.prevRefreshHash, presentedHash) &&
    sameHash(session.refreshHash, expectedCurrentHash);
  return replay ? 'REPLAY' : 'REUSE';
}

export function formatRefreshToken(sessionId: string, secret: string): string {
  return `${sessionId}.${secret}`;
}

export function parseRefreshToken(token: string): { sessionId: string; secret: string } | null {
  const match = /^([0-9a-f-]{36})\.([A-Za-z0-9_-]{32,64})$/i.exec(token.trim());
  return match ? { sessionId: match[1], secret: match[2] } : null;
}

export interface OtpState {
  expiresAt: Date;
  attempts: number;
  consumedAt: Date | null;
}

export type OtpCheck = 'usable' | 'expired' | 'too_many_attempts' | 'consumed';

export function checkOtpUsable(otp: OtpState, now: Date, maxAttempts: number): OtpCheck {
  if (otp.consumedAt) return 'consumed';
  if (otp.attempts >= maxAttempts) return 'too_many_attempts';
  if (now.getTime() >= otp.expiresAt.getTime()) return 'expired';
  return 'usable';
}

/** Whole minutes left on a sign-in lock (rounded up), or 0 when the account is not locked. */
export function loginLockMinutesLeft(lockedUntil: Date | null, now: Date): number {
  if (!lockedUntil) return 0;
  const ms = lockedUntil.getTime() - now.getTime();
  return ms > 0 ? Math.ceil(ms / 60_000) : 0;
}

/** How many sessions to revoke (oldest first) so a new one fits under the limit. */
export function sessionsToEvict(activeCount: number, maxSessions: number): number {
  return Math.max(0, activeCount - maxSessions + 1);
}

/**
 * Web dashboard passwords: 10-72 characters (bcrypt reads at most 72 bytes),
 * at least one letter and one digit, and not the employee code or phone.
 * Returns problems; empty means acceptable.
 */
export function passwordProblems(password: string, identity: { employeeCode: string; phone: string }): string[] {
  const problems: string[] = [];
  if (password.length < 10) problems.push('Use at least 10 characters');
  if (Buffer.byteLength(password, 'utf8') > 72) problems.push('Use at most 72 bytes');
  if (!/[A-Za-z]/.test(password) || !/\d/.test(password)) problems.push('Use letters and digits');
  const lower = password.toLowerCase();
  if (lower.includes(identity.employeeCode.toLowerCase()) || lower.includes(identity.phone)) {
    problems.push('Do not use your employee code or phone number');
  }
  return problems;
}
