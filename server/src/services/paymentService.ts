import Stripe from 'stripe';
import { config } from '../config';
import * as subscriptionService from './subscriptionService';

// Stripe v22 default import is a callable/constructable namespace; for instance
// and resource types we cast through `any` rather than reach into the SDK's
// internal namespace layout, which differs across minor versions.
let stripeClient: any | null = null;

function getStripe(): any {
  if (!stripeClient) {
    if (!config.stripe.secretKey) {
      throw new Error('Stripe secret key is not configured');
    }
    stripeClient = new (Stripe as any)(config.stripe.secretKey);
  }
  return stripeClient;
}

export interface CreateCheckoutResult {
  checkoutUrl: string;
  sessionId: string;
}

export async function createCheckoutSession(
  userId: string,
  basePairs: number,
  extraPairs: number,
  successUrl: string,
  cancelUrl: string
): Promise<CreateCheckoutResult> {
  const stripe = getStripe();

  const lineItems: any[] = [];

  if (config.stripe.priceBasePair) {
    lineItems.push({
      price: config.stripe.priceBasePair,
      quantity: Math.max(1, basePairs),
    });
  } else {
    lineItems.push({
      quantity: Math.max(1, basePairs),
      price_data: {
        currency: 'usd',
        recurring: { interval: 'month' },
        product_data: { name: 'PowerSaving Base Plan (device pair)' },
        unit_amount: 499,
      },
    });
  }

  if (extraPairs > 0) {
    if (config.stripe.priceExtraPair) {
      lineItems.push({
        price: config.stripe.priceExtraPair,
        quantity: extraPairs,
      });
    } else {
      lineItems.push({
        quantity: extraPairs,
        price_data: {
          currency: 'usd',
          recurring: { interval: 'month' },
          product_data: { name: 'PowerSaving Extra Device Pair' },
          unit_amount: 199,
        },
      });
    }
  }

  const session = await stripe.checkout.sessions.create({
    mode: 'subscription',
    line_items: lineItems,
    success_url: successUrl,
    cancel_url: cancelUrl,
    metadata: {
      userId,
      basePairs: String(basePairs),
      extraPairs: String(extraPairs),
    },
  });

  if (!session.url) {
    throw new Error('Stripe did not return a checkout URL');
  }

  return { checkoutUrl: session.url as string, sessionId: session.id as string };
}

export interface WebhookResult {
  received: true;
  type: string;
}

export async function handleWebhook(rawBody: Buffer, signature: string): Promise<WebhookResult> {
  const stripe = getStripe();

  if (!config.stripe.webhookSecret) {
    throw new Error('Stripe webhook secret is not configured');
  }

  let event: any;
  try {
    event = stripe.webhooks.constructEvent(rawBody, signature, config.stripe.webhookSecret);
  } catch (err: any) {
    throw new Error(`Webhook signature verification failed: ${err.message}`);
  }

  switch (event.type) {
    case 'checkout.session.completed': {
      const session = event.data.object;
      const userId: string | undefined = session.metadata?.userId;
      const basePairs = parseInt(session.metadata?.basePairs || '1', 10);
      const extraPairs = parseInt(session.metadata?.extraPairs || '0', 10);
      const stripeSubId = typeof session.subscription === 'string' ? session.subscription : session.subscription?.id || '';
      const stripeCusId = typeof session.customer === 'string' ? session.customer : session.customer?.id || '';

      if (userId) {
        const existing = subscriptionService.getSubscription(userId);
        if (existing) {
          subscriptionService.updateSubscription(userId, {
            status: 'active',
            baseDevicePairs: basePairs,
            extraDevicePairs: extraPairs,
            stripeSubId,
            stripeCusId,
          });
        } else {
          subscriptionService.createSubscription(userId, stripeSubId, stripeCusId, basePairs);
          if (extraPairs > 0) {
            subscriptionService.updateSubscription(userId, { extraDevicePairs: extraPairs });
          }
        }
      }
      break;
    }

    case 'invoice.paid': {
      const invoice = event.data.object;
      const stripeSubId = typeof invoice.subscription === 'string' ? invoice.subscription : invoice.subscription?.id;
      const periodEnd: number | undefined = invoice.period_end;

      if (stripeSubId && periodEnd) {
        const { getDb } = await import('../database');
        const db = getDb();
        const row = db.prepare('SELECT userId FROM subscriptions WHERE stripeSubId = ?').get(stripeSubId) as { userId: string } | undefined;
        if (row) {
          subscriptionService.updateSubscription(row.userId, {
            status: 'active',
            currentPeriodEnd: new Date(periodEnd * 1000).toISOString(),
            graceEnd: null,
          });
        }
      }
      break;
    }

    case 'customer.subscription.updated': {
      const sub = event.data.object;
      const status: string = sub.status;
      const periodEnd: number | undefined = sub.current_period_end;
      const cancelAtPeriodEnd: boolean = !!sub.cancel_at_period_end;

      const { getDb } = await import('../database');
      const db = getDb();
      const row = db.prepare('SELECT userId FROM subscriptions WHERE stripeSubId = ?').get(sub.id) as { userId: string } | undefined;
      if (row) {
        const updates: any = {
          status: cancelAtPeriodEnd ? 'canceling' : status,
        };
        if (periodEnd) {
          updates.currentPeriodEnd = new Date(periodEnd * 1000).toISOString();
          const grace = new Date(periodEnd * 1000);
          grace.setUTCDate(grace.getUTCDate() + config.licenseGraceDays);
          updates.graceEnd = grace.toISOString();
        }
        subscriptionService.updateSubscription(row.userId, updates);
      }
      break;
    }

    default:
      break;
  }

  return { received: true, type: event.type };
}
