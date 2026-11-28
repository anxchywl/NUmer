import { MailDeliveryError, MailMessage, MailSender } from './types';

const retryDelayMs = 1000;

function waitBeforeRetry(): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, retryDelayMs));
}

function isRetryable({ status }: MailDeliveryError): boolean {
  return status === 0 || status === 429 || status >= 500;
}

export async function sendWithRetry(sender: MailSender, message: MailMessage, wait = waitBeforeRetry): Promise<void> {
  try {
    await sender.send(message);
  } catch (error) {
    if (!(error instanceof MailDeliveryError) || !isRetryable(error)) {
      throw error;
    }
    await wait();
    await sender.send(message);
  }
}
