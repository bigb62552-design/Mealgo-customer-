import { Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { DatabaseService } from '../database/database.service';
import { OtpService } from './otp.service';
import { OtpRateLimitService } from './otp-rate-limit.service';

export type OtpPurpose = 'sign_in' | 'sign_up' | 'change_phone' | 'reset_access';

export interface NewOtpChallenge {
  accountId?: string | null;
  destination: string;
  purpose: OtpPurpose;
}

/**
 * Persists only an HMAC of the OTP. The plaintext code is returned solely for
 * hand-off to a trusted delivery adapter and must never reach an HTTP response
 * or application logs.
 */
@Injectable()
export class OtpChallengeService {
  constructor(
    private readonly database: DatabaseService,
    private readonly otp: OtpService,
    private readonly rateLimit: OtpRateLimitService,
  ) {}

  async create(
    input: NewOtpChallenge,
    clientIp: string,
  ): Promise<{ challengeId: string; code: string }> {
    const normalizedDestination = input.destination.trim();
    const requestIpHash = await this.rateLimit.consume(normalizedDestination, clientIp);
    const challengeId = randomUUID();
    const code = this.otp.generate();
    const otpHash = this.otp.hash(challengeId, code);

    await this.database.query(
      `INSERT INTO auth_otp_challenges
         (id, account_id, destination, purpose, otp_hash, expires_at, request_ip_hash)
       VALUES ($1, $2, $3, $4, $5, now() + interval '5 minutes', $6)`,
      [
        challengeId,
        input.accountId ?? null,
        normalizedDestination,
        input.purpose,
        otpHash,
        requestIpHash,
      ],
    );

    return { challengeId, code };
  }

  /**
   * Every submitted code consumes one attempt. A correct code is consumed once.
   * The final UPDATE is conditional, so concurrent requests cannot consume the
   * same challenge twice or exceed its attempt limit.
   */
  async verify(challengeId: string, code: string): Promise<boolean> {
    const rows = await this.database.query(
      `SELECT otp_hash
       FROM auth_otp_challenges
       WHERE id = $1
         AND consumed_at IS NULL
         AND expires_at > now()
         AND attempts < max_attempts`,
      [challengeId],
    );
    if (rows.length !== 1) return false;

    const matches = this.otp.verify(
      challengeId,
      code,
      String(rows[0].otp_hash),
    );
    const updated = await this.database.query<{ consumed: boolean }>(
      `UPDATE auth_otp_challenges
       SET attempts = attempts + 1,
           consumed_at = CASE WHEN $2 THEN now() ELSE consumed_at END
       WHERE id = $1
         AND consumed_at IS NULL
         AND expires_at > now()
         AND attempts < max_attempts
       RETURNING consumed_at IS NOT NULL AS consumed`,
      [challengeId, matches],
    );

    return matches && updated.length === 1 && updated[0].consumed === true;
  }
}
