import { Logger } from '@nestjs/common';
import { AppError } from '../../../shared/errors/app-error';
import { ErrorCode } from '../../../shared/errors/error-codes';
import { maskPhone } from '../../staff/staff.policy';
import { OtpMessage, OtpSender } from './otp-sender';

export interface TwilioVerifySettings {
  accountSid: string;
  authToken: string;
  serviceSid: string;
  timeoutMs: number;
}

interface TwilioAnswer {
  httpStatus: number;
  /** Twilio's `status`, e.g. pending or approved. On an error Twilio repeats the HTTP status here. */
  status?: string | number;
  /** Twilio's error number, e.g. 60203. */
  code?: number;
}

const MAX_CHECKS_REACHED = 60202;
const MAX_SENDS_REACHED = 60203;

/** What an administrator should look at, for the mistakes a first set-up makes. */
const HINTS: Record<number, string> = {
  20003: 'check TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN',
  20404: 'check TWILIO_VERIFY_SERVICE_SID',
  21608: 'a trial account only sends to numbers verified in the Twilio console',
};

/**
 * Twilio Verify, until SMKC's own SMS gateway is approved. Twilio writes the message, makes the
 * code and checks it; our server never sees the code before the user types it. Only the phone
 * number and the typed code leave our server. The staff lookup, expiry, attempt limit and
 * single use stay with AuthService.
 */
export class TwilioVerifyOtpSender extends OtpSender {
  readonly name = 'twilio_verify';
  private readonly logger = new Logger('OtpSender');

  constructor(private readonly settings: TwilioVerifySettings) {
    super();
  }

  async send({ phone }: OtpMessage): Promise<void> {
    const answer = await this.post('Verifications', phone, { Channel: 'sms' });
    if (isSuccess(answer)) return;
    this.logFailure('send', phone, answer);
    // Twilio keeps one verification per number for 10 minutes and caps its sends and checks.
    if (answer.code === MAX_SENDS_REACHED || answer.code === MAX_CHECKS_REACHED) {
      throw new AppError(ErrorCode.AUTH_OTP_RATE_LIMITED);
    }
    throw new AppError(ErrorCode.AUTH_OTP_DELIVERY_UNAVAILABLE);
  }

  override async check(phone: string, code: string): Promise<boolean> {
    const answer = await this.post('VerificationCheck', phone, { Code: code });
    if (isSuccess(answer)) return answer.status === 'approved';
    // Twilio forgets a verification once it expires or is used.
    if (answer.httpStatus === 404) throw new AppError(ErrorCode.AUTH_OTP_EXPIRED);
    if (answer.code === MAX_CHECKS_REACHED) throw new AppError(ErrorCode.AUTH_OTP_TOO_MANY_ATTEMPTS);
    this.logFailure('check', phone, answer);
    throw new AppError(ErrorCode.AUTH_OTP_DELIVERY_UNAVAILABLE);
  }

  private async post(resource: string, phone: string, fields: Record<string, string>): Promise<TwilioAnswer> {
    const { accountSid, authToken, serviceSid, timeoutMs } = this.settings;
    try {
      const res = await fetch(`https://verify.twilio.com/v2/Services/${serviceSid}/${resource}`, {
        method: 'POST',
        headers: { authorization: `Basic ${Buffer.from(`${accountSid}:${authToken}`).toString('base64')}` },
        body: new URLSearchParams({ To: `+91${phone}`, ...fields }),
        signal: AbortSignal.timeout(timeoutMs),
      });
      const body = (await res.json().catch(() => ({}))) as Pick<TwilioAnswer, 'status' | 'code'>;
      return { httpStatus: res.status, status: body.status, code: body.code };
    } catch (error) {
      this.logger.error(`Twilio Verify not reached for ${maskPhone(phone)}: ${(error as Error).message}`);
      throw new AppError(ErrorCode.AUTH_OTP_DELIVERY_UNAVAILABLE);
    }
  }

  /** Twilio's own message is left out: it can contain the full phone number. */
  private logFailure(step: string, phone: string, { httpStatus, code }: TwilioAnswer): void {
    const hint = code ? HINTS[code] : undefined;
    this.logger.error(
      `Twilio Verify ${step} for ${maskPhone(phone)} failed: HTTP ${httpStatus}, ` +
        `error ${code ?? 'unknown'}${hint ? ` (${hint})` : ''}`,
    );
  }
}

function isSuccess({ httpStatus }: TwilioAnswer): boolean {
  return httpStatus >= 200 && httpStatus < 300;
}
