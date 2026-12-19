/**
 * Shift notices as pure functions (owner decision, 19 Dec 2026): everyone is reminded to mark
 * attendance when their shift starts and to check out when it ends, and a person whose shift or
 * timings a senior changes is told. When each reminder is due, and the text in English and Marathi.
 * No database, clock or network.
 */
import type { OutgoingMessage } from '../notifications/notifications.policy';

const MINUTE = 60_000;

/** The check-in reminder goes from this long before the shift starts... */
export const SIGN_IN_REMIND_BEFORE_MINUTES = 15;
/** ...until this long after (a run missed while the server restarted still reminds). */
export const SIGN_IN_REMIND_UNTIL_MINUTES = 15;
/** The check-out reminder goes from this long before the shift ends... */
export const SIGN_OUT_REMIND_BEFORE_MINUTES = 10;
/** ...until this long after (auto check-out comes an hour after the end). */
export const SIGN_OUT_REMIND_UNTIL_MINUTES = 30;

/** Inbox reference types, so the app can tell shift notices apart (kind stays SYSTEM). */
export const SHIFT_NOTICE = {
  SIGN_IN: 'SHIFT_IN',
  SIGN_OUT: 'SHIFT_OUT',
  CHANGED: 'SHIFT_CHANGE',
} as const;

function within(now: Date, at: Date, beforeMin: number, afterMin: number): boolean {
  const t = now.getTime();
  return t >= at.getTime() - beforeMin * MINUTE && t < at.getTime() + afterMin * MINUTE;
}

export function signInReminderDue(startsAt: Date, now: Date): boolean {
  return within(now, startsAt, SIGN_IN_REMIND_BEFORE_MINUTES, SIGN_IN_REMIND_UNTIL_MINUTES);
}

export function signOutReminderDue(endsAt: Date, now: Date): boolean {
  return within(now, endsAt, SIGN_OUT_REMIND_BEFORE_MINUTES, SIGN_OUT_REMIND_UNTIL_MINUTES);
}

const hhmm = (time: string) => time.slice(0, 5);

/** `refId` is the shift's IST date: one check-in reminder per person per shift. */
export function signInReminder(date: string, startTime: string): OutgoingMessage {
  return {
    kind: 'SYSTEM',
    priority: 'NORMAL',
    title: `Your shift starts at ${hhmm(startTime)}`,
    titleMr: `तुमची शिफ्ट ${hhmm(startTime)} वाजता सुरू होते`,
    body: 'Mark your attendance in FieldOps when you reach your work area.',
    bodyMr: 'कामाच्या ठिकाणी पोहोचल्यावर FieldOps मध्ये हजेरी लावा.',
    refType: SHIFT_NOTICE.SIGN_IN,
    refId: date,
  };
}

/** `refId` is the attendance record: one check-out reminder per shift worked. */
export function signOutReminder(attendanceId: string, endTime: string): OutgoingMessage {
  return {
    kind: 'SYSTEM',
    priority: 'NORMAL',
    title: `Your shift ends at ${hhmm(endTime)}`,
    titleMr: `तुमची शिफ्ट ${hhmm(endTime)} वाजता संपते`,
    body: 'Check out in FieldOps before you leave your work area.',
    bodyMr: 'कामाचे ठिकाण सोडण्यापूर्वी FieldOps मध्ये चेक-आउट करा.',
    refType: SHIFT_NOTICE.SIGN_OUT,
    refId: attendanceId,
  };
}

export interface ShiftChange {
  /** The day changed, or null when the person's usual timings changed. */
  date: string | null;
  /** The new times, or null when a day's change was removed (usual timings apply again). */
  startTime: string | null;
  endTime: string | null;
  by: { en: string; mr: string };
}

/** Tells a person a senior changed their shift. `refId` is the person (they open their shift). */
export function shiftChanged(staffId: string, c: ShiftChange): OutgoingMessage {
  const times = c.startTime && c.endTime ? `${hhmm(c.startTime)}–${hhmm(c.endTime)}` : null;
  let body: string;
  let bodyMr: string;
  if (c.date === null) {
    body = `${c.by.en} changed your usual shift timings to ${times}.`;
    bodyMr = `${c.by.mr} यांनी तुमची नेहमीची शिफ्ट वेळ ${times} केली.`;
  } else if (times) {
    body = `${c.by.en} set your shift on ${c.date} to ${times}.`;
    bodyMr = `${c.by.mr} यांनी ${c.date} रोजीची तुमची शिफ्ट ${times} केली.`;
  } else {
    body = `${c.by.en} removed the change to your shift on ${c.date}; your usual timings apply.`;
    bodyMr = `${c.by.mr} यांनी ${c.date} रोजीच्या शिफ्टमधील बदल काढला; नेहमीची वेळ लागू.`;
  }
  return {
    kind: 'SYSTEM',
    priority: 'NORMAL',
    title: 'Your shift was changed',
    titleMr: 'तुमची शिफ्ट बदलली आहे',
    body,
    bodyMr,
    refType: SHIFT_NOTICE.CHANGED,
    refId: staffId,
  };
}
