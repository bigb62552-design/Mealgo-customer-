import { Injectable, ServiceUnavailableException } from '@nestjs/common';

@Injectable()
export class SmsDeliveryService {
  async sendOtp(destination: string, code: string): Promise<void> {
    const endpoint = process.env.SMS_GATEWAY_URL;
    const token = process.env.SMS_GATEWAY_TOKEN;
    const senderId = process.env.SMS_SENDER_ID;
    if (!endpoint || !token || !senderId) {
      throw new ServiceUnavailableException('SMS delivery is not configured');
    }
    let url: URL;
    try { url = new URL(endpoint); } catch {
      throw new ServiceUnavailableException('SMS gateway configuration is invalid');
    }
    if (url.protocol !== 'https:') {
      throw new ServiceUnavailableException('SMS gateway must use HTTPS');
    }
    try {
      const response = await fetch(url, {
        method: 'POST',
        headers: { authorization: 'Bearer ' + token, 'content-type': 'application/json', accept: 'application/json' },
        body: JSON.stringify({
          to: destination,
          senderId,
          message: 'Your MealGo verification code is ' + code + '. It expires in 5 minutes. Do not share it.',
        }),
        signal: AbortSignal.timeout(10_000),
      });
      if (!response.ok) throw new Error('SMS gateway returned HTTP ' + response.status);
    } catch {
      throw new ServiceUnavailableException('Could not deliver verification SMS. Please try again.');
    }
  }
}
