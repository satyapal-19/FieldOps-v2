// 4,000-user scale test (action plan, Phase 5): the 06:00 check-in burst and steady pings together.
// Targets: 50 punches/s sustained, punch p95 < 500 ms, ping batch p95 < 300 ms, zero duplicates.
//   k6 run -e BASE=http://localhost:3100 test/load/checkin-burst.k6.js
import { check } from 'k6';
import exec from 'k6/execution';
import http from 'k6/http';
import { Counter, Rate, Trend } from 'k6/metrics';
import { SharedArray } from 'k6/data';

const BASE = `${__ENV.BASE || 'http://localhost:3100'}/api/v1`;
const RATE = Number(__ENV.RATE || 50);
const users = new SharedArray('users', () => JSON.parse(open('../../storage/load/users.json')));
const BURST_SECONDS = Math.ceil(users.length / RATE);
const PINGS_PER_SECOND = 7;

const punchTime = new Trend('punch_ms', true);
const challengeTime = new Trend('challenge_ms', true);
const pingTime = new Trend('ping_batch_ms', true);
const punchFailed = new Rate('punch_failed');
const pingFailed = new Rate('ping_failed');
const replays = new Counter('punch_replays_ok');

export const options = {
  setupTimeout: '10m',
  discardResponseBodies: false,
  scenarios: {
    checkin_burst: {
      executor: 'constant-arrival-rate',
      exec: 'checkIn',
      rate: RATE,
      timeUnit: '1s',
      duration: `${BURST_SECONDS}s`,
      preAllocatedVUs: RATE * 4,
      maxVUs: RATE * 20,
    },
    pings: {
      executor: 'constant-arrival-rate',
      exec: 'ping',
      rate: PINGS_PER_SECOND,
      timeUnit: '1s',
      duration: `${BURST_SECONDS + 60}s`,
      startTime: '10s',
      preAllocatedVUs: 30,
      maxVUs: 100,
    },
  },
  thresholds: {
    punch_ms: ['p(95)<500'],
    ping_batch_ms: ['p(95)<300'],
    punch_failed: ['rate<0.01'],
    ping_failed: ['rate<0.01'],
  },
};

function uuid() {
  return 'xxxxxxxx-xxxx-4xxx-8xxx-xxxxxxxxxxxx'.replace(/x/g, () => ((Math.random() * 16) | 0).toString(16));
}

const JSON_HEADERS = { 'Content-Type': 'application/json' };

export function setup() {
  const tokens = [];
  for (let i = 0; i < users.length; i += 100) {
    const batch = users.slice(i, i + 100).map((u) => [
      'POST',
      `${BASE}/auth/test-login`,
      JSON.stringify({ identifier: u.code }),
      { headers: JSON_HEADERS },
    ]);
    for (const res of http.batch(batch)) {
      if (res.status !== 200) throw new Error(`Sign-in failed: ${res.status} ${res.body}`);
      tokens.push(res.json('accessToken'));
    }
  }
  return { tokens };
}

export function checkIn(data) {
  const n = exec.scenario.iterationInTest;
  if (n >= users.length) return;
  const user = users[n];
  const headers = { ...JSON_HEADERS, Authorization: `Bearer ${data.tokens[n]}` };

  const c = http.post(`${BASE}/attendance/challenges`, '{}', { headers });
  challengeTime.add(c.timings.duration);
  if (c.status !== 201) {
    punchFailed.add(true);
    console.error(`challenge ${c.status} ${c.body}`);
    return;
  }

  const body = JSON.stringify({
    clientUuid: uuid(),
    type: 'CHECK_IN',
    challengeId: c.json('challengeId'),
    latitude: user.lat,
    longitude: user.lng,
    accuracyM: 12,
    faceImageBase64: 'ZmFjZQ==',
  });
  const p = http.post(`${BASE}/attendance/punches`, body, { headers });
  punchTime.add(p.timings.duration);
  const ok = p.status === 200 || p.status === 201;
  punchFailed.add(!ok);
  if (!ok) console.error(`punch ${p.status} ${p.body}`);

  // One punch in 50 is retried, as a phone does after a timeout: it must not count twice.
  if (ok && n % 50 === 0) {
    const again = http.post(`${BASE}/attendance/punches`, body, { headers });
    if (check(again, { 'retry returns the same punch': (r) => r.json('replayed') === true })) replays.add(1);
  }
}

export function ping(data) {
  // Only people the burst has already checked in; it advances at about RATE people per second.
  const done = Math.min(users.length, Math.floor(((exec.instance.currentTestRunDuration - 2000) / 1000) * RATE * 0.5));
  if (done < 1) return;
  const n = Math.floor(Math.random() * done);
  const user = users[n];
  const now = Date.now();
  const pings = [0, 1].map((k) => ({
    clientUuid: uuid(),
    latitude: user.lat + Math.random() * 0.001,
    longitude: user.lng + Math.random() * 0.001,
    accuracyM: 15,
    recordedAt: new Date(now - k * 60000).toISOString(),
  }));
  const res = http.post(`${BASE}/attendance/pings`, JSON.stringify({ pings }), {
    headers: { ...JSON_HEADERS, Authorization: `Bearer ${data.tokens[n]}` },
  });
  pingTime.add(res.timings.duration);
  const ok = res.status === 200 || res.status === 201;
  pingFailed.add(!ok);
  if (!ok) console.error(`ping ${res.status} ${res.body}`);
}
