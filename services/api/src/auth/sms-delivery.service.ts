import { Injectable, ServiceUnavailableException } from '@nestjs/common';

type AfricaTalkingRecipient = { status?: string; statusCode?: number; number?: string; messageId?: string };
type AfricaTalkingResponse = { SMSMessageData?: { Message?: string; Recipients?: AfricaTalkingRecipient[] } };

@Injectable()
export class SmsDeliveryService {
  async sendOtp(destination: string, code: string): Promise<void> {
    const username = process.env.AT_USERNAME;
    const apiKey = process.env.AT_API_KEY;
    const environment = process.env.AT_ENVIRONMENT ?? 'sandbox';
    const senderId = process.env.AT_SENDER_ID?.trim();
    if (!username || !apiKey) throw new ServiceUnavailableException('Africa\'s Talking SMS is not configured');
    if (environment !== 'sandbox' && environment !== 'production') throw new ServiceUnavailableException('Invalid Africa\'s Talking environment');
    if (!/^\\+[1-9]\\d{7,14}$/.test(destination)) throw new ServiceUnavailableException('SMS destination must be E.164');
    const endpoint = environment === 'production' ? 'https://api.africastalking.com/version1/messaging' : 'https://api.sandbox.africastalking.com/version1/messaging';
    const form = new URLSearchParams({ username, to: destination, message: 'Your MealGo verification code is ' + code + '. It expires in 5 minutes. Do not share it.' });
    if (senderId) form.set('from', senderId);
    try {
      const response = await fetch(endpoint, { method: 'POST', headers: { apiKey, 'content-type': 'application/x-www-form-urlencoded', accept: 'application/json' }, body: form.toString(), signal: AbortSignal.timeout(10000) });
      if (!response.ok) throw new Error('Provider HTTP error');
      const result = await response.json() as AfricaTalkingResponse;
      const recipients = result.SMSMessageData?.Recipients;
      if (!Array.isArray(recipients) || recipients.length !== 1 || typeof recipients[0].statusCode !== 'number' || recipients[0].statusCode >= 400) throw new Error('Provider did not accept recipient');
    } catch { throw new ServiceUnavailableException('Could not deliver verification SMS. Please try again.'); }
  }
}
