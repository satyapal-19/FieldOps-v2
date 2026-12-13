import { Role } from '../src/shared/auth/roles';
import { createTestApp, seedStaff, TestApp } from './helpers';

/** OTP_FIXED_CODE: trials before the SMS gateway exists sign in with one known code. */
describe('fixed OTP code (e2e)', () => {
  let t: TestApp;
  let phone: string;

  beforeAll(async () => {
    process.env.OTP_FIXED_CODE = '123456';
    t = await createTestApp();
    phone = (await seedStaff(t.dataSource, { role: Role.WORKER, employeeCode: 'FIXED-OTP-W1' })).phone;
  });

  afterAll(async () => {
    delete process.env.OTP_FIXED_CODE;
    await t.app.close();
  });

  it('signs in with the fixed code after a request, and still refuses a wrong one', async () => {
    await t.http.post('/api/v1/auth/otp/request').send({ phone }).expect(202);
    expect(t.otp.lastCodeFor(phone)).toBe('123456');

    await t.http.post('/api/v1/auth/otp/verify').send({ phone, code: '654321' }).expect(401);
    const ok = await t.http.post('/api/v1/auth/otp/verify').send({ phone, code: '123456' }).expect(200);
    expect(ok.body.staff).toMatchObject({ role: 'WORKER' });
  });

  it('still needs a request first: the code is single-use', async () => {
    await t.http.post('/api/v1/auth/otp/verify').send({ phone, code: '123456' }).expect(401);
  });
});
