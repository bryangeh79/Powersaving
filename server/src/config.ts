import dotenv from 'dotenv';
import path from 'path';

dotenv.config({ path: path.resolve(__dirname, '..', '.env') });

export const config = {
  port: parseInt(process.env.PORT || '3000', 10),
  jwtSecret: process.env.JWT_SECRET || 'powersaving-dev-secret-key-change-in-production',
  dbPath: process.env.DB_PATH || path.resolve(__dirname, '..', 'powersaving.db'),
  env: process.env.NODE_ENV || 'development',
  stripe: {
    secretKey: process.env.STRIPE_SECRET_KEY || '',
    webhookSecret: process.env.STRIPE_WEBHOOK_SECRET || '',
    priceBasePair: process.env.STRIPE_PRICE_BASE_PAIR || '',
    priceExtraPair: process.env.STRIPE_PRICE_EXTRA_PAIR || '',
  },
  licenseGraceDays: 3,
  licenseTtlDays: 30,
};
