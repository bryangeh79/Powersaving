import { Router, Request, Response } from 'express';
import express from 'express';
import { authMiddleware, AuthRequest } from '../middleware/auth';
import { config } from '../config';
import * as paymentService from '../services/paymentService';

const router = Router();

// Webhook MUST be registered with raw body parser BEFORE express.json runs on it.
// Apply the raw body parser locally to this route to ensure signature verification works
// regardless of where this router is mounted relative to global json() middleware.
router.post(
  '/webhook',
  express.raw({ type: 'application/json' }),
  async (req: Request, res: Response) => {
    try {
      const signature = req.headers['stripe-signature'];
      if (!signature || Array.isArray(signature)) {
        res.status(400).json({ success: false, error: 'Missing stripe-signature header' });
        return;
      }
      const rawBody = req.body as Buffer;
      await paymentService.handleWebhook(rawBody, signature);
      res.json({ received: true });
    } catch (err: any) {
      res.status(400).json({ success: false, error: err.message });
    }
  }
);

router.post('/create-checkout', express.json(), authMiddleware, async (req: AuthRequest, res: Response) => {
  try {
    const { basePairs, extraPairs } = req.body || {};
    const base = typeof basePairs === 'number' ? basePairs : parseInt(basePairs ?? '1', 10);
    const extra = typeof extraPairs === 'number' ? extraPairs : parseInt(extraPairs ?? '0', 10);

    if (!Number.isFinite(base) || base < 1) {
      res.status(400).json({ success: false, error: 'basePairs must be >= 1' });
      return;
    }
    if (!Number.isFinite(extra) || extra < 0) {
      res.status(400).json({ success: false, error: 'extraPairs must be >= 0' });
      return;
    }

    const host = config.env === 'production' ? 'localhost' : '10.0.2.2';
    const successUrl = `http://${host}:${config.port}/payment/success?session_id={CHECKOUT_SESSION_ID}`;
    const cancelUrl = `http://${host}:${config.port}/payment/cancel`;

    const result = await paymentService.createCheckoutSession(
      req.user!.userId,
      base,
      extra,
      successUrl,
      cancelUrl
    );

    res.json({ success: true, data: { checkoutUrl: result.checkoutUrl } });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

export default router;
