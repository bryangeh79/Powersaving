import jwt from 'jsonwebtoken';
import { v4 as uuidv4 } from 'uuid';
import { config } from '../config';
import * as subscriptionService from './subscriptionService';

export interface LicenseTokenPayload {
  sub: string;
  userId: string;
  devicePairLimit: number;
  jti: string;
  iat: number;
  exp: number;
}

export interface VerifyResult {
  valid: boolean;
  devicePairLimit: number;
  exp?: string;
  grace?: boolean;
  reason?: string;
}

export function generateLicenseToken(userId: string): string {
  const devicePairLimit = subscriptionService.getDevicePairLimit(userId) || 1;
  const ttlSeconds = config.licenseTtlDays * 24 * 60 * 60;

  return jwt.sign(
    {
      sub: userId,
      userId,
      devicePairLimit,
      jti: uuidv4(),
    },
    config.jwtSecret,
    { expiresIn: ttlSeconds }
  );
}

export function verifyLicenseToken(token: string): VerifyResult {
  let decoded: LicenseTokenPayload | null = null;
  let expiredPayload: LicenseTokenPayload | null = null;

  try {
    decoded = jwt.verify(token, config.jwtSecret) as LicenseTokenPayload;
  } catch (err: any) {
    if (err && err.name === 'TokenExpiredError') {
      // Decode without verification to recover the payload so we can apply the grace rule.
      const raw = jwt.decode(token) as LicenseTokenPayload | null;
      if (!raw) {
        return { valid: false, devicePairLimit: 0, reason: 'malformed' };
      }
      expiredPayload = raw;
    } else {
      return { valid: false, devicePairLimit: 0, reason: 'invalid_signature' };
    }
  }

  if (decoded) {
    const userId = decoded.userId || decoded.sub;
    const sub = subscriptionService.getSubscription(userId);
    const devicePairLimit = subscriptionService.getDevicePairLimit(userId) || decoded.devicePairLimit;

    if (sub && sub.status === 'canceled') {
      return { valid: false, devicePairLimit, reason: 'subscription_canceled' };
    }

    return {
      valid: true,
      devicePairLimit,
      exp: new Date(decoded.exp * 1000).toISOString(),
    };
  }

  // Expired path: apply grace policy.
  const payload = expiredPayload!;
  const userId = payload.userId || payload.sub;
  const expiredAt = payload.exp * 1000;
  const now = Date.now();
  const ageMs = now - expiredAt;
  const graceMs = config.licenseGraceDays * 24 * 60 * 60 * 1000;

  const sub = subscriptionService.getSubscription(userId);
  const subscriptionActive = !!sub && sub.status === 'active';
  const devicePairLimit = subscriptionService.getDevicePairLimit(userId) || payload.devicePairLimit;

  if (subscriptionActive) {
    return {
      valid: true,
      devicePairLimit,
      exp: new Date(expiredAt).toISOString(),
    };
  }

  if (ageMs <= graceMs) {
    return {
      valid: true,
      grace: true,
      devicePairLimit,
      exp: new Date(expiredAt).toISOString(),
      reason: 'grace',
    };
  }

  return {
    valid: false,
    devicePairLimit,
    exp: new Date(expiredAt).toISOString(),
    reason: 'expired',
  };
}
