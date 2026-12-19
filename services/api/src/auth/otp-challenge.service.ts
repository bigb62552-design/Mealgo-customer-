import { Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { DatabaseService } from '../database/database.service';
import { OtpService } from './otp.service';

export type OtpPurpose = 'sign_in' | 'sign_up' | 'change_phone' | 'reset_access';

export interface NewOtpChallenge {
  accountId?: string | null;
  destination: string;
  purpose: OtpPurpose;
}

/**
 * Stores only OTP HMACs. The returned code is an internal hand-off for a
 * trusted SMS/email adapter and must never be included in an HTTP response.
 */
@Injectable()
export class OtpChallengeService {
  constructor(
    private readonly database: DatabaseService,
    private readonly otp: OtpService,
  ) {}

  async create(input: NewOtpChallenge): Promise<{ challengeId: string; code: string }> {
    const challengeId = randomUUID();
    const code = this.otp.generate();
    const codeHash = this.otp.hash(challengeId, code);

    await this.database.query(
      `INSERT INTO auth_otp_challenges
        (id, account_id, destination, purpose, otp_hash, expires_at)
       VALUES ($1, $2, $3, $4, $5, now() + interval '5 minutes')`,
      [challengeId, input.accountId ?? null, input.destination, input.purpose, codeHash],
    );

    return { challengeId, code };
  }

  /**
   * Atomically increments failed attempts or consumes a matching challenge.
   * A successful challenge can only be consumed once.
   */
  async verify(challengeId: string, code: string): Promise<boolean> {
    if (
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(challengeId) ||
      !/^\\d{6}$/.test(code)
    ) {
      return false;
    }

    const codeHash = this.otp.hash(challengeId, code);
    const rows = await this.database.query(
      `UPDATE auth_otp_challenges
       SET attempts = attempts + 1,
           consumed_at = CASE WHEN otp_hash = $2 THEN now() ELSE consumed_at END
       WHERE id = $1
         AND consumed_at IS NULL
         AND expires_at > now()
         AND attempts < max_attempts
       RETURNING (otp_hash = $2) AS verified`,
      [challengeId, codeHash],
    );

    return rows.length === 1 && rows[0].verified === true;
  }
}
