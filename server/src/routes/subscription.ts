import { Router, Response } from 'express';
import { authMiddleware, AuthRequest } from '../middleware/auth';
import * as subscriptionService from '../services/subscriptionService';

const router = Router();

router.get('/', authMiddleware, (req: AuthRequest, res: Response) => {
  try {
    const sub = subscriptionService.getSubscription(req.user!.userId);
    if (!sub) {
      res.json({ success: true, data: null });
      return;
    }
    const devicePairLimit = subscriptionService.getDevicePairLimit(req.user!.userId);
    res.json({
      success: true,
      data: {
        status: sub.status,
        baseDevicePairs: sub.baseDevicePairs,
        extraDevicePairs: sub.extraDevicePairs,
        devicePairLimit,
        currentPeriodEnd: sub.currentPeriodEnd,
        graceEnd: sub.graceEnd,
      },
    });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

export default router;
