import { Router, Response } from 'express';
import { authMiddleware, AuthRequest } from '../middleware/auth';
import * as pairService from '../services/pairService';

const router = Router();

router.post('/create', authMiddleware, (req: AuthRequest, res: Response) => {
  try {
    const { mode } = req.body;
    if (!mode || !['mutual', 'master_slave'].includes(mode)) {
      res.status(400).json({ success: false, error: 'Mode must be mutual or master_slave' });
      return;
    }
    const pair = pairService.createPair(req.user!.userId, mode);
    res.json({ success: true, data: pair });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

router.post('/join', authMiddleware, (req: AuthRequest, res: Response) => {
  try {
    const { pairCode } = req.body;
    if (!pairCode) {
      res.status(400).json({ success: false, error: 'pairCode is required' });
      return;
    }
    const pair = pairService.joinPair(req.user!.userId, pairCode);
    res.json({ success: true, data: pair });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

router.get('/list', authMiddleware, (req: AuthRequest, res: Response) => {
  try {
    const pairs = pairService.listPairs(req.user!.userId);
    res.json({ success: true, data: pairs });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

router.delete('/:id', authMiddleware, (req: AuthRequest, res: Response) => {
  try {
    pairService.deletePair(req.user!.userId, String(req.params.id));
    res.json({ success: true, data: { message: 'Pair deleted' } });
  } catch (err: any) {
    res.status(400).json({ success: false, error: err.message });
  }
});

export default router;

