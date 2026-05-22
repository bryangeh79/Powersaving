import { Router, Response } from 'express';
import { authMiddleware, AuthRequest } from '../middleware/auth';
import * as locationService from '../services/locationService';

const router = Router();

router.get('/:deviceId', authMiddleware, (req: AuthRequest, res: Response) => {
  try {
    const deviceId = String(req.params.deviceId);
    const { from, to } = req.query;
    const locations = locationService.getLocations(
      deviceId,
      String(from || ""),
      String(to || "")
    );
    res.json({ success: true, data: locations });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

export default router;

