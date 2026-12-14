import {
  answerTime,
  consentProblem,
  ConsentAnswer,
  hasCurrentConsent,
  needsAnswer,
} from './privacy.policy';

const V = 2;
const a = (
  decision: ConsentAnswer['decision'],
  noticeVersion = V,
  method: ConsentAnswer['method'] = 'APP',
): ConsentAnswer => ({ decision, noticeVersion, method });

describe('consent state', () => {
  it.each<[string, ConsentAnswer | null, boolean, boolean]>([
    ['no answer', null, false, true],
    ['accepted the current notice', a('ACCEPTED'), true, false],
    ['accepted an older notice', a('ACCEPTED', 1), false, true],
    ['declined the current notice', a('DECLINED'), false, false],
    ['declined an older notice', a('DECLINED', 1), false, true],
    ['withdrew', a('WITHDRAWN'), false, false],
  ])('%s', (_name, latest, consent, ask) => {
    expect(hasCurrentConsent(latest, V)).toBe(consent);
    expect(needsAnswer(latest, V)).toBe(ask);
  });
});

describe('consentProblem', () => {
  it.each<[string, ConsentAnswer | null, ConsentAnswer, string | null]>([
    ['first acceptance', null, a('ACCEPTED'), null],
    ['accepting an old notice', null, a('ACCEPTED', 1), 'NOTICE_CHANGED'],
    ['accepting a version that does not exist yet', null, a('ACCEPTED', 3), 'NOTICE_CHANGED'],
    ['declining an old notice', null, a('DECLINED', 1), null],
    ['withdrawing against an old notice', a('ACCEPTED', 1), a('WITHDRAWN', 1), null],
    ['changing one’s mind on the phone', a('WITHDRAWN'), a('ACCEPTED'), null],
    ['paper yes after an app no', a('DECLINED'), a('ACCEPTED', V, 'PAPER'), 'OWN_ANSWER_STANDS'],
    ['paper yes after an app withdrawal', a('WITHDRAWN'), a('ACCEPTED', V, 'PAPER'), 'OWN_ANSWER_STANDS'],
    ['paper yes after a paper no', a('DECLINED', V, 'PAPER'), a('ACCEPTED', V, 'PAPER'), null],
    ['paper withdrawal after an app yes', a('ACCEPTED'), a('WITHDRAWN', V, 'PAPER'), null],
  ])('%s', (_name, latest, next, expected) => {
    expect(consentProblem(latest, next, V)).toBe(expected);
  });
});

describe('answerTime', () => {
  const now = new Date('2026-12-14T06:00:00.000Z');
  it.each<[string, Date | null, string]>([
    ['first answer', null, '2026-12-14T06:00:00.000Z'],
    ['later answer', new Date('2026-12-14T05:00:00.000Z'), '2026-12-14T06:00:00.000Z'],
    ['same millisecond', now, '2026-12-14T06:00:00.001Z'],
    ['clock stepped back', new Date('2026-12-14T06:00:05.000Z'), '2026-12-14T06:00:05.001Z'],
  ])('%s', (_name, latest, expected) => {
    expect(answerTime(now, latest).toISOString()).toBe(expected);
  });
});
