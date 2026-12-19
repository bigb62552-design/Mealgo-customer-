import { Injectable, InternalServerErrorException } from '@nestjs/common';
import * as jwt from 'jsonwebtoken';
import { AuthenticatedAccount } from './jwt-auth.guard';

const ROLES = new Set(['customer', 'merchant', 'rider', 'admin']);

@Injectable()
export class AccessTokenService {
  issue(account: AuthenticatedAccount): { accessToken: string; tokenType: 'Bearer'; expiresIn: number } {
    const secret = process.env.ACCESS_TOKEN_SECRET;
    if (!secret || secret.length < 32) {
      throw new InternalServerErrorException('Access token signing is not configured');
    }
    if (!account.id || !ROLES.has(account.role)) {
      throw new InternalServerErrorException('Cannot issue a token for this account');
    }

    const expiresIn = 15 * 60;
    const accessToken = jwt.sign(
      { role: account.role },
      secret,
      {
        algorithm: 'HS256',
        subject: account.id,
        issuer: 'mealgo-api',
        audience: 'mealgo-client',
        expiresIn,
      },
    );

    return { accessToken, tokenType: 'Bearer', expiresIn };
  }
}
