import {
  BadRequestException, ConflictException, Controller, ForbiddenException,
  NotFoundException, Post, Body, Req, ServiceUnavailableException,
} from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { DatabaseService } from '../database/database.service';
import { AccessTokenService } from './access-token.service';
import { RequestOtpDto, VerifyOtpDto } from './auth.dto';
import { OtpChallengeService } from './otp-challenge.service';
import { SmsDeliveryService } from './sms-delivery.service';
import { AuthenticatedAccount } from './jwt-auth.guard';

type AuthRequest = { socket?: { remoteAddress?: string }; ip?: string };

@Controller('auth/otp')
export class AuthController {
  constructor(
    private readonly db: DatabaseService,
    private readonly challenges: OtpChallengeService,
    private readonly sms: SmsDeliveryService,
    private readonly tokens: AccessTokenService,
  ) {}

  @Post('request')
  async requestCode(@Body() body: RequestOtpDto, @Req() request: AuthRequest) {
    const phone = body.phoneE164.trim();
    const clientIp = request.socket?.remoteAddress ?? request.ip ?? '';
    if (!clientIp) throw new BadRequestException('Client network address is unavailable');

    const existing = await this.db.query<{ id: string; role: string; status: string }>(
      'SELECT id, role, status FROM accounts WHERE phone_e164 = $1 LIMIT 1', [phone],
    );
    if (body.purpose === 'sign_up' && existing.length > 0) {
      throw new ConflictException('An account already uses this phone number');
    }
    if (body.purpose === 'sign_in' &&
        (!existing[0] || !['customer', 'merchant', 'rider', 'admin'].includes(existing[0].role) || existing[0].status !== 'active')) {
      throw new NotFoundException('No active customer account was found for this phone number');
    }

    const challenge = await this.challenges.create({
      accountId: existing[0]?.id ?? null, destination: phone, purpose: body.purpose,
    }, clientIp);

    try {
      await this.sms.sendOtp(phone, challenge.code);
    } catch {
      await this.db.query(
        'UPDATE auth_otp_challenges SET consumed_at = now() WHERE id = $1 AND consumed_at IS NULL',
        [challenge.challengeId],
      );
      throw new ServiceUnavailableException('SMS delivery is temporarily unavailable');
    }

    return { data: {
      challengeId: challenge.challengeId,
      destination: phone.replace(/(\+\d{2})\d+(\d{3})$/, '$1••••••$2'),
      expiresIn: 300,
      delivery: 'sent',
    } };
  }

  @Post('verify')
  async verifyCode(@Body() body: VerifyOtpDto) {
    const rows = await this.db.query<{
      destination: string; purpose: string; accountId: string | null;
    }>(
      `SELECT destination, purpose, account_id AS "accountId"
       FROM auth_otp_challenges
       WHERE id = $1 AND consumed_at IS NULL AND expires_at > now()`,
      [body.challengeId],
    );
    const challenge = rows[0];
    if (!challenge) throw new BadRequestException('The code is invalid or expired');
    if (challenge.purpose === 'sign_up' && !body.fullName?.trim()) {
      throw new BadRequestException('Full name is required to finish registration');
    }
    if (!(await this.challenges.verify(body.challengeId, body.code))) {
      throw new BadRequestException('The code is invalid or expired');
    }

    let account: { id: string; role: string; status: string } | undefined;
    if (challenge.purpose === 'sign_up') {
      const fullName = body.fullName?.trim();
      const created = await this.db.query<{ id: string; role: string; status: string }>(
        `INSERT INTO accounts (id, role, status, full_name, phone_e164)
         VALUES ($1, 'customer', 'active', $2, $3)
         ON CONFLICT (phone_e164) DO NOTHING
         RETURNING id, role, status`,
        [randomUUID(), fullName, challenge.destination],
      );
      account = created[0];
      if (!account) throw new ConflictException('An account already uses this phone number');
    } else if (challenge.purpose === 'sign_in') {
      const found = await this.db.query<{ id: string; role: string; status: string }>(
        `SELECT id, role, status FROM accounts
         WHERE id = $1 AND phone_e164 = $2 AND role IN ('customer', 'merchant', 'rider', 'admin') AND status = 'active'`,
        [challenge.accountId, challenge.destination],
      );
      account = found[0];
    } else {
      throw new ForbiddenException('This OTP purpose is not available through this endpoint');
    }

    if (!account || account.status !== 'active' || !['customer', 'merchant', 'rider', 'admin'].includes(account.role)) {
      throw new ForbiddenException('This account cannot sign in');
    }
    const token = this.tokens.issue({ id: account.id, role: account.role as AuthenticatedAccount['role'] });
    return { data: { account: { id: account.id, role: account.role }, ...token } };
  }
}
