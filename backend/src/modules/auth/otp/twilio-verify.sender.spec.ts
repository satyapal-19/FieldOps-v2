import { Logger } from '@nestjs/common';
import { TwilioVerifyOtpSender } from './twilio-verify.sender';

const phone = '9812345678';
const message = { phone, code: '111111', validMinutes: 5 };

describe('TwilioVerifyOtpSender', () => {
  const sender = new TwilioVerifyOtpSender({
    accountSid: 'ACtest',
    authToken: 'token',
    serviceSid: 'VAtest',
    timeoutMs: 1000,
  });
  let fetchMock: jest.SpyInstance;
  let logged: jest.SpyInstance;

  beforeEach(() => {
    fetchMock = jest.spyOn(global, 'fetch');
    logged = jest.spyOn(Logger.prototype, 'error').mockImplementation();
  });
  afterEach(() => jest.restoreAllMocks());

  const answer = (status: number, body: object) =>
    fetchMock.mockResolvedValue(new Response(JSON.stringify(body), { status }));
  const sentBody = () => Object.fromEntries(fetchMock.mock.calls[0][1].body as URLSearchParams);

  it('asks Twilio to text the +91 number, without our own code', async () => {
    answer(201, { status: 'pending' });
    await sender.send(message);
    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toBe('https://verify.twilio.com/v2/Services/VAtest/Verifications');
    expect(init.headers.authorization).toBe(`Basic ${Buffer.from('ACtest:token').toString('base64')}`);
    expect(sentBody()).toEqual({ To: '+919812345678', Channel: 'sms' });
  });

  it.each([
    [429, 60203, 'AUTH_OTP_RATE_LIMITED'],
    [429, 60202, 'AUTH_OTP_RATE_LIMITED'],
    [401, 20003, 'AUTH_OTP_DELIVERY_UNAVAILABLE'],
    [404, 20404, 'AUTH_OTP_DELIVERY_UNAVAILABLE'],
    [403, 21608, 'AUTH_OTP_DELIVERY_UNAVAILABLE'],
  ])('send: HTTP %i error %i becomes %s', async (status, code, expected) => {
    answer(status, { status, code, message: `problem with +91${phone}` });
    await expect(sender.send(message)).rejects.toMatchObject({ code: expected });
    expect(JSON.stringify(logged.mock.calls)).not.toContain(phone);
  });

  it.each([
    ['approved', true],
    ['pending', false],
  ])('check: status %s gives %s', async (status, expected) => {
    answer(200, { status });
    await expect(sender.check(phone, '042917')).resolves.toBe(expected);
    expect(fetchMock.mock.calls[0][0]).toMatch(/\/VerificationCheck$/);
    expect(sentBody()).toEqual({ To: '+919812345678', Code: '042917' });
  });

  it.each([
    [404, 20404, 'AUTH_OTP_EXPIRED'],
    [429, 60202, 'AUTH_OTP_TOO_MANY_ATTEMPTS'],
    [500, 20500, 'AUTH_OTP_DELIVERY_UNAVAILABLE'],
  ])('check: HTTP %i error %i becomes %s', async (status, code, expected) => {
    answer(status, { status, code });
    await expect(sender.check(phone, '042917')).rejects.toMatchObject({ code: expected });
  });

  it('never signs anyone in when Twilio cannot be reached', async () => {
    fetchMock.mockRejectedValue(new Error('timeout'));
    await expect(sender.check(phone, '042917')).rejects.toMatchObject({ code: 'AUTH_OTP_DELIVERY_UNAVAILABLE' });
  });
});
