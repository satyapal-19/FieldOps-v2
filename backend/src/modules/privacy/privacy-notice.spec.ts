import { createHash } from 'node:crypto';
import { NOTICE_LANGUAGES, noticeTexts, PRIVACY_NOTICE_VERSION } from './privacy-notice';

const texts = noticeTexts({ pingDays: 90, voiceDays: 90, backupMonths: 12 });

describe('privacy notice', () => {
  it('has the same sections in every language, with every number filled in', () => {
    expect(texts.map((t) => t.language)).toEqual([...NOTICE_LANGUAGES]);
    const keys = texts[0].sections.map((s) => s.key);
    for (const t of texts) {
      expect(t.sections.map((s) => s.key)).toEqual(keys);
      const words = [t.title, t.consent, ...t.sections.flatMap((s) => [s.heading, s.body])];
      expect(words.every((w) => w.length > 0)).toBe(true);
      expect(words.join(' ')).not.toMatch(/[{}]|undefined|NaN/);
    }
  });

  it("states this server's retention period", () => {
    const body = (language: string) =>
      noticeTexts({ pingDays: 30, voiceDays: 90, backupMonths: 12 })
        .find((t) => t.language === language)!
        .sections.find((s) => s.key === 'retention')!.body;
    expect(body('en')).toContain('Location points: 30 days');
    expect(body('mr')).toContain('३० दिवस');
  });

  // Changed the text? If its meaning changed, raise PRIVACY_NOTICE_VERSION (everyone is asked
  // again); for a typo keep the version. Then store the new fingerprint here.
  it('changes only together with a decision about its version', () => {
    const fingerprint = createHash('sha256')
      .update(JSON.stringify(texts))
      .digest('hex')
      .slice(0, 16);
    expect({ version: PRIVACY_NOTICE_VERSION, fingerprint }).toEqual({
      version: 1,
      fingerprint: '54d732a0a6cb3fc5',
    });
  });
});
