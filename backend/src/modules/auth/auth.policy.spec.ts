import {
  checkOtpUsable,
  formatRefreshToken,
  generateOtp,
  hashSecret,
  loginLockMinutesLeft,
  newRefreshSecret,
  parseRefreshToken,
  passwordProblems,
  refreshDecision,
  rotatedRefreshSecret,
  sameHash,
  sessionsToEvict,
} from './auth.policy';

const SID = '3f2a9c1e-5b7d-4e8a-9c21-7d4e5f6a8b90';

describe('auth.policy', () => {
  describe('loginLockMinutesLeft', () => {
    const now = new Date('2026-11-09T06:00:00Z');
    it.each([
      ['never locked', null, 0],
      ['lock ended earlier', new Date('2026-11-09T05:59:00Z'), 0],
      ['lock ends this instant', now, 0],
      ['one second left rounds up', new Date('2026-11-09T06:00:01Z'), 1],
      ['exactly fifteen minutes', new Date('2026-11-09T06:15:00Z'), 15],
    ])('%s', (_name, lockedUntil, minutes) => {
      expect(loginLockMinutesLeft(lockedUntil, now)).toBe(minutes);
    });
  });

  it('generates 6-digit codes', () => {
    for (let i = 0; i < 200; i++) expect(generateOtp()).toMatch(/^\d{6}$/);
  });

  it('hashes with a key and purpose, compares in constant time', () => {
    const a = hashSecret('k', 'otp', '9812345678:123456');
    expect(a).toMatch(/^[0-9a-f]{64}$/);
    expect(sameHash(a, hashSecret('k', 'otp', '9812345678:123456'))).toBe(true);
    expect(sameHash(a, hashSecret('k2', 'otp', '9812345678:123456'))).toBe(false);
    expect(sameHash(a, hashSecret('k', 'refresh', '9812345678:123456'))).toBe(false);
    expect(sameHash(a, 'abc')).toBe(false);
  });

  it('round-trips refresh tokens', () => {
    const secret = newRefreshSecret();
    expect(parseRefreshToken(formatRefreshToken(SID, secret))).toEqual({ sessionId: SID, secret });
  });

  it.each(['', 'abc', `${SID}`, `${SID}.short`, `not-a-uuid.${'a'.repeat(43)}`, `${SID}.${'a'.repeat(43)}.x`])(
    'rejects malformed refresh token %s',
    (token) => {
      expect(parseRefreshToken(token)).toBeNull();
    },
  );

  const now = new Date('2026-11-01T00:30:00Z');
  const later = new Date('2026-11-01T00:35:00Z');
  it.each([
    [{ expiresAt: later, attempts: 0, consumedAt: null }, 'usable'],
    [{ expiresAt: later, attempts: 4, consumedAt: null }, 'usable'],
    [{ expiresAt: later, attempts: 5, consumedAt: null }, 'too_many_attempts'],
    [{ expiresAt: now, attempts: 0, consumedAt: null }, 'expired'],
    [{ expiresAt: later, attempts: 0, consumedAt: now }, 'consumed'],
  ] as const)('otp %o is %s', (otp, expected) => {
    expect(checkOtpUsable(otp, now, 5)).toBe(expected);
  });

  it.each([
    [0, 5, 0],
    [4, 5, 0],
    [5, 5, 1],
    [7, 5, 3],
  ])('with %i active sessions and max %i, evict %i', (active, max, evict) => {
    expect(sessionsToEvict(active, max)).toBe(evict);
  });

  const identity = { employeeCode: 'SMK-A-0001', phone: '9812345678' };
  it.each([
    ['Sangli2026Miraj', 0],
    ['short1', 1],
    ['onlyletterslong', 1],
    ['12345678901', 1],
    ['smk-a-0001xyz9', 1],
    ['pass9812345678', 1],
    ['a1' + 'x'.repeat(80), 1],
  ])('password %s has %i problem(s)', (pw, count) => {
    expect(passwordProblems(pw, identity)).toHaveLength(count);
  });
});

describe('refresh rotation and replay', () => {
  const key = 'k'.repeat(32);
  const h = (v: string) => hashSecret(key, 'refresh', v);
  const now = new Date('2026-12-19T06:00:00Z');
  const old = 'a'.repeat(43);
  const next = rotatedRefreshSecret(key, SID, old);
  const later = new Date(now.getTime() + 60_000);

  it('derives the same well-formed new secret from the same old one', () => {
    expect(rotatedRefreshSecret(key, SID, old)).toBe(next);
    expect(rotatedRefreshSecret(key, SID, 'b'.repeat(43))).not.toBe(next);
    expect(parseRefreshToken(formatRefreshToken(SID, next))).toEqual({ sessionId: SID, secret: next });
  });

  const afterRotation = { refreshHash: h(next), prevRefreshHash: h(old), prevValidUntil: later };

  it.each([
    ['the current token rotates', afterRotation, h(next), h(rotatedRefreshSecret(key, SID, next)), now, 'ROTATE'],
    ['the token just replaced, in the grace window, replays', afterRotation, h(old), h(next), now, 'REPLAY'],
    ['the token just replaced, after the grace window, is reuse', afterRotation, h(old), h(next), new Date(later.getTime() + 1), 'REUSE'],
    ['the replaced token after a further rotation is reuse', { ...afterRotation, refreshHash: h('c'.repeat(43)) }, h(old), h(next), now, 'REUSE'],
    ['an unknown token is reuse', afterRotation, h('d'.repeat(43)), h(next), now, 'REUSE'],
    ['no previous token: reuse', { refreshHash: h(next), prevRefreshHash: null, prevValidUntil: null }, h(old), h(next), now, 'REUSE'],
  ] as const)('%s', (_name, session, presented, expected, at, decision) => {
    expect(refreshDecision(session, presented, expected, at)).toBe(decision);
  });
});
