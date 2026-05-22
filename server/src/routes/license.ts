import { Router, Request, Response } from 'express';
import * as licenseService from '../services/licenseService';

const router = Router();

router.post('/verify', (req: Request, res: Response) => {
  try {
    const { token } = req.body || {};
    if (!token || typeof token !== 'string') {
      res.status(400).json({ success: false, error: 'token is required' });
      return;
    }
    const result = licenseService.verifyLicenseToken(token);
    res.json({ success: true, data: result });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

export default router;
