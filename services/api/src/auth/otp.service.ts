import { Injectable, InternalServerErrorException } from '@nestjs/common';
import { createHmac, randomInt, timingSafeEqual } from 'node:crypto';

/**
 * Cryptographic OTP primitives. Persistence, rate limiting and delivery belong
 * to the authentication workflow; callers must never return the code to clients.
 */
@Injectable()
export class OtpService {
  generate(): string {
    return randomInt(0, 1_000_000).toString().padStart(6, '0');
  }

  hash(challengeId: string, code: string): string {
    if (!/^\\d{6}$/.test(code)) {
      throw new Error('OTP must contain exactly six digits');
    }
    const secret = process.env.OTP_HMAC_SECRET;
    if (!secret || secret.length < 32) {
      throw new InternalServerErrorException('OTP hashing is not configured');
    }
    return createHmac('sha256', secret)
      .update(challengeId)
      .update(':')
      .update(code)
      .digest('hex');
  }

  verify(challengeId: string, code: string, expectedHash: string): boolean {
    if (!/^\\d{6}$/.test(code) || !/^[a-f0-9]{64}$/i.test(expectedHash)) {
      return false;
    }
    const actual = Buffer.from(this.hash(challengeId, code), 'hex');
    const expected = Buffer.from(expectedHash, 'hex');
    return timingSafeEqual(actual, expected);
  }
}
