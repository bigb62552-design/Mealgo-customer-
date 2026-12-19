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
    const challenges = await this.database.query(
      `SELECT otp_hash
       FROM auth_otp_challenges
       WHERE id = $1
         AND consumed_at IS NULL
         AND expires_at > now()
         AND attempts < max_attempts`,
      [challengeId],
    );
    if (challenges.length !== 1) return false;

    // Compare hashes in constant time in the application process.
    const matches = this.otp.verify(challengeId, code, String(challenges[0].otp_hash));
    const updated = await this.database.query(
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
