import { HttpException, HttpStatus, Injectable, InternalServerErrorException } from '@nestjs/common';
import { createHmac } from 'node:crypto';
import { DatabaseService } from '../database/database.service';

@Injectable()
export class OtpRateLimitService {
  constructor(private readonly database: DatabaseService) {}

  private digest(scope: 'destination' | 'ip', value: string): string {
    const secret = process.env.OTP_RATE_LIMIT_HMAC_SECRET;
    if (!secret || secret.length < 32) {
      throw new InternalServerErrorException('OTP rate limiting is not configured');
    }
    return createHmac('sha256', secret)
      .update(scope)
      .update(':')
      .update(value.trim().toLowerCase())
      .digest('hex');
  }

  hashClientIp(clientIp: string): string {
    return this.digest('ip', clientIp);
  }

  async consume(destination: string, clientIp: string): Promise<string> {
    if (!destination.trim() || !clientIp.trim()) {
      throw new Error('A normalized destination and client IP are required');
    }

    const destinationHash = this.digest('destination', destination);
    const ipHash = this.digest('ip', clientIp);
    const rows = await this.database.query<{ allowed: boolean }>(
      `WITH limits(scope, key_hash, max_requests) AS (
         VALUES ('destination'::varchar, $1::char(64), 5),
                ('ip'::varchar, $2::char(64), 10)
       ),
       updated AS (
         INSERT INTO auth_otp_rate_limits
           (scope, key_hash, window_started_at, request_count)
         SELECT scope, key_hash, date_trunc('hour', now()), 1
         FROM limits
         ON CONFLICT (scope, key_hash) DO UPDATE
         SET request_count = CASE
               WHEN auth_otp_rate_limits.window_started_at < date_trunc('hour', now())
                 THEN 1
               ELSE auth_otp_rate_limits.request_count + 1
             END,
             window_started_at = date_trunc('hour', now())
         RETURNING scope, key_hash, request_count
       )
       SELECT bool_and(updated.request_count <= limits.max_requests) AS allowed
       FROM updated
       JOIN limits USING (scope, key_hash)`,
      [destinationHash, ipHash],
    );

    if (rows.length !== 1 || rows[0].allowed !== true) {
      throw new HttpException('Too many OTP requests. Try again later.', HttpStatus.TOO_MANY_REQUESTS);
    }
    return ipHash;
  }
}
