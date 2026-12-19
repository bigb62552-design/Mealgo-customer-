import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import * as jwt from 'jsonwebtoken';

export interface AuthenticatedAccount {
  id: string;
  role: 'customer' | 'merchant' | 'rider' | 'admin';
}

interface AccessTokenClaims extends jwt.JwtPayload {
  sub: string;
  role: AuthenticatedAccount['role'];
}

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;
const ROLES = new Set(['customer', 'merchant', 'rider', 'admin']);

@Injectable()
export class JwtAuthGuard implements CanActivate {
  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest<{
      headers: { authorization?: string };
      user?: AuthenticatedAccount;
    }>();
    const authorization = request.headers.authorization;
    const match = authorization?.match(/^Bearer\s+(.+)$/i);
    const secret = process.env.ACCESS_TOKEN_SECRET;

    if (!match || !secret || secret.length < 32) {
      throw new UnauthorizedException('A valid access token is required');
    }

    try {
      const claims = jwt.verify(match[1], secret, {
        algorithms: ['HS256'],
        issuer: 'mealgo-api',
        audience: 'mealgo-client',
      }) as AccessTokenClaims;

      if (
        typeof claims.sub !== 'string' ||
        !UUID_PATTERN.test(claims.sub) ||
        !ROLES.has(claims.role)
      ) {
        throw new UnauthorizedException('Invalid access token claims');
      }

      request.user = { id: claims.sub, role: claims.role };
      return true;
    } catch {
      throw new UnauthorizedException('Invalid or expired access token');
    }
  }
}