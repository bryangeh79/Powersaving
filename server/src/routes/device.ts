import { Router, Response } from 'express';
import { authMiddleware, AuthRequest } from '../middleware/auth';
import * as deviceService from '../services/deviceService';

const router = Router();

router.post('/register', authMiddleware, (req: AuthRequest, res: Response) => {
  try {
    const { deviceId, platform, model } = req.body;
    if (!deviceId) {
      res.status(400).json({ success: false, error: 'deviceId is required' });
      return;
    }
    const device = deviceService.registerDevice(req.user!.userId, deviceId, platform || '', model || '');
    res.json({ success: true, data: device });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

router.get('/', authMiddleware, (req: AuthRequest, res: Response) => {
  try {
    const devices = deviceService.listDevices(req.user!.userId);
    res.json({ success: true, data: devices });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

export default router;
