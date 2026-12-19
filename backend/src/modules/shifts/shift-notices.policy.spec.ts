import {
  SHIFT_NOTICE,
  shiftChanged,
  signInReminder,
  signInReminderDue,
  signOutReminder,
  signOutReminderDue,
} from './shift-notices.policy';

const at = (hhmm: string) => new Date(`2026-12-19T${hhmm}:00+05:30`);

describe('shift-notices.policy', () => {
  const start = at('07:00');
  const end = at('15:00');

  it.each([
    ['06:44', false],
    ['06:45', true],
    ['07:00', true],
    ['07:14', true],
    ['07:15', false],
  ])('check-in reminder at %s -> %p', (now, due) => {
    expect(signInReminderDue(start, at(now))).toBe(due);
  });

  it.each([
    ['14:49', false],
    ['14:50', true],
    ['15:29', true],
    ['15:30', false],
  ])('check-out reminder at %s -> %p', (now, due) => {
    expect(signOutReminderDue(end, at(now))).toBe(due);
  });

  it('reminders name the time and carry a reference that keeps them to one per shift', () => {
    const inMsg = signInReminder('2026-12-19', '07:00:00');
    expect(inMsg).toMatchObject({ kind: 'SYSTEM', priority: 'NORMAL', refType: SHIFT_NOTICE.SIGN_IN, refId: '2026-12-19' });
    expect(inMsg.title).toContain('07:00');
    expect(inMsg.titleMr).toContain('07:00');
    const outMsg = signOutReminder('log-1', '15:00');
    expect(outMsg).toMatchObject({ refType: SHIFT_NOTICE.SIGN_OUT, refId: 'log-1' });
    expect(outMsg.title).toContain('15:00');
  });

  const by = { en: 'A. Patil', mr: 'अ. पाटील' };

  it.each([
    [{ date: '2026-12-20', startTime: '14:00', endTime: '22:00', by }, ['2026-12-20', '14:00–22:00', 'A. Patil']],
    [{ date: null, startTime: '06:00', endTime: '14:00', by }, ['usual', '06:00–14:00']],
    [{ date: '2026-12-20', startTime: null, endTime: null, by }, ['removed', '2026-12-20']],
  ])('a shift change says what changed (%#)', (change, words) => {
    const m = shiftChanged('staff-1', change);
    expect(m).toMatchObject({ refType: SHIFT_NOTICE.CHANGED, refId: 'staff-1', kind: 'SYSTEM' });
    for (const w of words) expect(m.body).toContain(w);
    expect(m.bodyMr).toContain('अ. पाटील');
  });
});
