import { OtpSender } from '../src/modules/auth/otp/otp-sender';
import { TwilioVerifyOtpSender } from '../src/modules/auth/otp/twilio-verify.sender';
import { Role } from '../src/shared/auth/roles';
import { createTestApp, seedStaff, TestApp } from './helpers';

/** OTP_SENDER=twilio_verify: Twilio (faked here) makes and checks the code, we keep the limits. */
describe('Twilio Verify sign-in (e2e)', () => {
  const twilioCode = '042917';
  let t: TestApp;
  let fetchMock: jest.SpyInstance;

  beforeAll(async () => {
    fetchMock = jest.spyOn(global, 'fetch').mockImplementation(async (url, init) => {
      const typed = (init!.body as URLSearchParams).get('Code');
      const sending = String(url).endsWith('/Verifications');
      const status = !sending && typed === twilioCode ? 'approved' : 'pending';
      return new Response(JSON.stringify({ status }), { status: sending ? 201 : 200 });
    });
    t = await createTestApp((builder) =>
      builder.overrideProvider(OtpSender).useValue(
        new TwilioVerifyOtpSender({ accountSid: 'AC', authToken: 't', serviceSid: 'VA', timeoutMs: 1000 }),
      ),
    );
  });

  afterAll(async () => {
    fetchMock.mockRestore();
    await t.app.close();
  });

  const verify = (phone: string, code: string) => t.http.post('/api/v1/auth/otp/verify').send({ phone, code });

  it('signs in once with the code Twilio approves', async () => {
    const { phone } = await seedStaff(t.dataSource, { role: Role.WORKER, employeeCode: 'TWILIO-W1' });
    await t.http.post('/api/v1/auth/otp/request').send({ phone }).expect(202);
    const bad = await verify(phone, '111111').expect(401);
    expect(bad.body).toMatchObject({ code: 'AUTH_OTP_INVALID', details: { attemptsLeft: 4 } });
    const ok = await verify(phone, twilioCode).expect(200);
    expect(ok.body.staff).toMatchObject({ role: 'WORKER' });
    await verify(phone, twilioCode).expect(401);
  });

  it('stops asking Twilio after the attempt limit', async () => {
    const { phone } = await seedStaff(t.dataSource, { role: Role.WORKER, employeeCode: 'TWILIO-W2' });
    await t.http.post('/api/v1/auth/otp/request').send({ phone }).expect(202);
    for (let i = 0; i < 5; i += 1) await verify(phone, '111111').expect(401);
    const calls = fetchMock.mock.calls.length;
    await verify(phone, twilioCode).expect(429);
    expect(fetchMock.mock.calls.length).toBe(calls);
  });

  it('never contacts Twilio for a number that is not staff', async () => {
    const calls = fetchMock.mock.calls.length;
    await t.http.post('/api/v1/auth/otp/request').send({ phone: '7000000001' }).expect(202);
    await verify('7000000001', twilioCode).expect(401);
    expect(fetchMock.mock.calls.length).toBe(calls);
  });
});
