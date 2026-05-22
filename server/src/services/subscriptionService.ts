import { v4 as uuidv4 } from 'uuid';
import { getDb } from '../database';

export interface Subscription {
  id: string;
  userId: string;
  status: string;
  baseDevicePairs: number;
  extraDevicePairs: number;
  devicePairLimit: number;
  stripeSubId: string | null;
  stripeCusId: string | null;
  currentPeriodEnd: string | null;
  graceEnd: string | null;
  createdAt: string;
}

export interface SubscriptionAddon {
  id: string;
  subscriptionId: string;
  addonType: string;
  quantity: number;
  stripeAddonId: string | null;
  createdAt: string;
}

export function getSubscription(userId: string): Subscription | null {
  const db = getDb();
  const row = db.prepare('SELECT * FROM subscriptions WHERE userId = ?').get(userId) as Subscription | undefined;
  return row || null;
}

export function createSubscription(
  userId: string,
  stripeSubId: string,
  stripeCusId: string,
  basePairs: number
): Subscription {
  const db = getDb();
  const id = uuidv4();
  const now = new Date().toISOString();

  db.prepare(
    `INSERT INTO subscriptions
      (id, userId, status, baseDevicePairs, extraDevicePairs, devicePairLimit, stripeSubId, stripeCusId, currentPeriodEnd, graceEnd, createdAt)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
  ).run(id, userId, 'active', basePairs, 0, basePairs, stripeSubId, stripeCusId, null, null, now);

  return db.prepare('SELECT * FROM subscriptions WHERE id = ?').get(id) as Subscription;
}

export function updateSubscription(
  userId: string,
  updates: Partial<Omit<Subscription, 'id' | 'userId' | 'createdAt'>>
): Subscription | null {
  const db = getDb();
  const existing = getSubscription(userId);
  if (!existing) return null;

  const allowed: (keyof typeof updates)[] = [
    'status',
    'baseDevicePairs',
    'extraDevicePairs',
    'devicePairLimit',
    'stripeSubId',
    'stripeCusId',
    'currentPeriodEnd',
    'graceEnd',
  ];

  const fields: string[] = [];
  const values: any[] = [];
  for (const key of allowed) {
    if (key in updates && updates[key] !== undefined) {
      fields.push(`${key} = ?`);
      values.push(updates[key]);
    }
  }

  const base = updates.baseDevicePairs ?? existing.baseDevicePairs;
  const extra = updates.extraDevicePairs ?? existing.extraDevicePairs;
  if (!('devicePairLimit' in updates)) {
    fields.push('devicePairLimit = ?');
    values.push(base + extra);
  }

  if (fields.length === 0) return existing;

  values.push(userId);
  db.prepare(`UPDATE subscriptions SET ${fields.join(', ')} WHERE userId = ?`).run(...values);

  return getSubscription(userId);
}

export function getDevicePairLimit(userId: string): number {
  const db = getDb();
  const sub = getSubscription(userId);
  if (!sub) return 0;

  const addonRow = db
    .prepare(
      `SELECT COALESCE(SUM(quantity), 0) AS total
       FROM subscription_addons
       WHERE subscriptionId = ? AND addonType = 'extra_pair'`
    )
    .get(sub.id) as { total: number };

  const extraFromAddons = Number(addonRow?.total || 0);
  const effectiveExtra = Math.max(sub.extraDevicePairs || 0, extraFromAddons);

  return (sub.baseDevicePairs || 0) + effectiveExtra;
}
