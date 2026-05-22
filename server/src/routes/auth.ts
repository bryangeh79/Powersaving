import { Router, Request, Response } from 'express';
import * as authService from '../services/authService';

const router = Router();

router.post('/register', async (req: Request, res: Response) => {
  try {
    const { email, password, phone } = req.body;
    if (!email || !password) {
      res.status(400).json({ success: false, error: 'Email and password are required' });
      return;
    }
    const userId = await authService.register(email, password, phone || '');
    res.json({ success: true, data: { userId } });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

router.post('/login', async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      res.status(400).json({ success: false, error: 'Email and password are required' });
      return;
    }
    const result = await authService.login(email, password);
    res.json({ success: true, data: result });
  } catch (err: any) {
    res.status(401).json({ success: false, error: err.message });
  }
});

router.post('/otp/send', (req: Request, res: Response) => {
  try {
    const { phone } = req.body;
    if (!phone) {
      res.status(400).json({ success: false, error: 'Phone number is required' });
      return;
    }
    authService.sendOtp(phone);
    res.json({ success: true, data: { message: 'OTP sent' } });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

router.post('/otp/verify', (req: Request, res: Response) => {
  try {
    const { phone, code } = req.body;
    if (!phone || !code) {
      res.status(400).json({ success: false, error: 'Phone and code are required' });
      return;
    }
    const result = authService.verifyOtp(phone, code);
    res.json({ success: true, data: { verified: result } });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

export default router;
