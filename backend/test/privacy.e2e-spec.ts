/** Privacy notice and consent: who may answer for whom, and that "no" really erases face data. */
import { PRIVACY_NOTICE_VERSION } from '../src/modules/privacy/privacy-notice';
import { randomUUID } from 'node:crypto';
import { AttendanceJobsService } from '../src/modules/attendance/attendance-jobs.service';
import { FaceTemplate } from '../src/modules/face/entities/face-template.entity';
import { FaceEngine, type FaceAnalysis } from '../src/modules/face/local/local-face.verifier';
import { PrivacyConsent } from '../src/modules/privacy/entities/privacy-consent.entity';
import { Staff } from '../src/modules/staff/entities/staff.entity';
import { AuditLog } from '../src/shared/audit/audit-log.entity';
import { Role, type StaffRole } from '../src/shared/auth/roles';
import { bearerFor, createTestApp, insertWard, seedStaff, TestApp } from './helpers';

const IMAGE = Buffer.alloc(200, 1).toString('base64');

class FakeFaceEngine extends FaceEngine {
  async analyse(): Promise<FaceAnalysis> {
    return { faceCount: 1, livenessScore: 0.9, embedding: [1, 0, 0, 0] };
  }
}

describe('privacy notice and consent (e2e)', () => {
  let t: TestApp;
  let http: TestApp['http'];
  const s: Record<string, Staff> = {};
  const tok: Record<string, string> = {};

  beforeAll(async () => {
    t = await createTestApp((b) => b.overrideProvider(FaceEngine).useClass(FakeFaceEngine));
    http = t.http;
    const w1 = await insertWard(t.dataSource, 'PV1');
    const w2 = await insertWard(t.dataSource, 'PV2');
    const people: [string, StaffRole, string | null, string | null][] = [
      ['ADM', Role.ADMIN, null, null],
      ['WI1', Role.WARD_INSPECTOR, w1, 'ADM'],
      ['WI2', Role.WARD_INSPECTOR, w2, 'ADM'],
      ['IN1', Role.INSPECTOR, w1, 'WI1'],
      ['WK1', Role.WORKER, w1, 'IN1'],
      ['WK2', Role.WORKER, w1, 'IN1'],
      ['WK3', Role.WORKER, w1, 'IN1'],
      ['WK4', Role.WORKER, w1, 'IN1'],
    ];
    for (const [key, role, homeWardId, manager] of people) {
      s[key] = await seedStaff(t.dataSource, {
        role,
        employeeCode: `PV-${key}`,
        homeWardId,
        reportsToId: manager ? s[manager].id : null,
      });
      tok[key] = await bearerFor(http, `PV-${key}`);
    }
  });

  afterAll(async () => {
    await t?.app.close();
  });

  const body = (over: Record<string, unknown> = {}) => ({
    clientUuid: randomUUID(),
    noticeVersion: PRIVACY_NOTICE_VERSION,
    decision: 'ACCEPTED',
    language: 'mr',
    ...over,
  });
  const answer = (who: string, over: Record<string, unknown> = {}) =>
    http.post('/api/v1/privacy/consents/me').set('Authorization', tok[who]).send(body(over));
  const paper = (who: string, staffKey: string, over: Record<string, unknown> = {}) =>
    http
      .post(`/api/v1/privacy/consents/${s[staffKey].id}/paper`)
      .set('Authorization', tok[who])
      .send(body({ paperRef: 'File 1, no. 7', ...over }));
  const enrol = (staffKey: string) =>
    http
      .post('/api/v1/face/enrolments')
      .set('Authorization', tok.ADM)
      .send({ staffId: s[staffKey].id, imageBase64: IMAGE });
  const templates = (staffKey: string) =>
    t.dataSource.getRepository(FaceTemplate).countBy({ staffId: s[staffKey].id });

  it('publishes the notice without sign-in, in four languages', async () => {
    const res = await http.get('/api/v1/public/privacy-notice').expect(200);
    expect(res.body.version).toBe(PRIVACY_NOTICE_VERSION);
    expect(res.body.texts.map((x: { language: string }) => x.language)).toEqual([
      'mr',
      'hi',
      'en',
      'kn',
    ]);
  });

  it('needs a signed-in caller for answers', async () => {
    await http.get('/api/v1/privacy/consents/me').expect(401);
    await http.post('/api/v1/privacy/consents/me').send(body()).expect(401);
    await http.get(`/api/v1/privacy/consents/${s.WK1.id}`).expect(401);
    await http.post(`/api/v1/privacy/consents/${s.WK1.id}/paper`).send(body()).expect(401);
  });

  it('enrols nobody before they agree', async () => {
    const mine = await http
      .get('/api/v1/privacy/consents/me')
      .set('Authorization', tok.WK1)
      .expect(200);
    expect(mine.body).toMatchObject({ status: 'NONE', needsAnswer: true, hasConsent: false });
    const refused = await enrol('WK1').expect(422);
    expect(refused.body.code).toBe('PRIVACY_CONSENT_MISSING');

    const res = await answer('WK1').expect(200);
    expect(res.body).toMatchObject({
      status: 'ACCEPTED',
      needsAnswer: false,
      hasConsent: true,
      method: 'APP',
    });
    await enrol('WK1').expect(201);
  });

  it('refuses agreement to a notice that is not in force, and a bad request', async () => {
    const stale = await answer('WK2', { noticeVersion: PRIVACY_NOTICE_VERSION + 1 }).expect(409);
    expect(stale.body.code).toBe('PRIVACY_NOTICE_CHANGED');
    await answer('WK2', { decision: 'MAYBE' }).expect(400);
  });

  it('stores one answer however often it is sent, and never another person’s', async () => {
    const same = body();
    const send = (who: string) =>
      http.post('/api/v1/privacy/consents/me').set('Authorization', tok[who]).send(same);
    const results = await Promise.all([send('WK2'), send('WK2'), send('WK2')]);
    results.forEach((r) => expect(r.status).toBe(200));
    expect(
      await t.dataSource.getRepository(PrivacyConsent).countBy({ clientUuid: same.clientUuid }),
    ).toBe(1);
    await send('WK1').expect(409);
  });

  it('withdrawal erases the face data in the same step and is audited', async () => {
    expect(await templates('WK1')).toBe(1);
    const res = await answer('WK1', { decision: 'WITHDRAWN' }).expect(200);
    expect(res.body).toMatchObject({ status: 'WITHDRAWN', needsAnswer: false, hasConsent: false });
    expect(await templates('WK1')).toBe(0);
    await enrol('WK1').expect(422);
    const audit = await t.dataSource
      .getRepository(AuditLog)
      .findOneByOrFail({ action: 'PRIVACY_WITHDRAWN', entityId: s.WK1.id });
    expect(JSON.parse(audit.detailsJson!)).toMatchObject({ erasedTemplates: 1, method: 'APP' });
  });

  it('a paper form cannot overturn a no given in the app; the person can', async () => {
    const res = await paper('WI1', 'WK1').expect(409);
    expect(res.body.code).toBe('PRIVACY_OWN_ANSWER_STANDS');
    await answer('WK1').expect(200);
  });

  it.each([
    ['a worker', 'WK2'],
    ['their inspector', 'IN1'],
    ['a ward inspector of another ward', 'WI2'],
  ])('paper forms and lookups are refused to %s', async (_name, who) => {
    await paper(who, 'WK3').expect(403);
    await http
      .get(`/api/v1/privacy/consents/${s.WK3.id}`)
      .set('Authorization', tok[who])
      .expect(403);
  });

  it('records a signed paper form with its file reference, but not for oneself', async () => {
    await paper('WI1', 'WK3', { paperRef: '' }).expect(400);
    await paper('ADM', 'ADM').expect(403);
    const res = await paper('WI1', 'WK3').expect(200);
    expect(res.body).toMatchObject({
      status: 'ACCEPTED',
      method: 'PAPER',
      paperRef: 'File 1, no. 7',
    });
    await enrol('WK3').expect(201);
  });

  it('erases the face data of someone who leaves, and enrols no leaver', async () => {
    expect(await templates('WK3')).toBe(1);
    await http
      .patch(`/api/v1/staff/${s.WK3.id}`)
      .set('Authorization', tok.ADM)
      .send({ expectedVersion: 1, isActive: false })
      .expect(200);
    expect(await templates('WK3')).toBe(0);
    const res = await enrol('WK3').expect(403);
    expect(res.body.code).toBe('AUTH_ACCOUNT_INACTIVE');
  });

  it('the nightly purge erases face data left behind by earlier leavers only', async () => {
    await answer('WK4').expect(200);
    await enrol('WK4').expect(201);
    await enrol('WK2').expect(201);
    // Deactivated before face data was erased on leaving.
    await t.dataSource.getRepository(Staff).update({ id: s.WK4.id }, { isActive: false });
    expect(await t.app.get(AttendanceJobsService).purge()).toContain('face data of 1 leavers');
    expect(await templates('WK4')).toBe(0);
    expect(await templates('WK2')).toBe(1);
  });
});
