import express from 'express';
import cors from 'cors';
import http from 'http';
import { config } from './config';
import { getDb } from './database';
import authRoutes from './routes/auth';
import deviceRoutes from './routes/device';
import pairRoutes from './routes/pair';
import locationRoutes from './routes/location';
import subscriptionRoutes from './routes/subscription';
import paymentRoutes from './routes/payment';
import licenseRoutes from './routes/license';
import { setupWebSocket } from './websocket/handler';

const app = express();
const server = http.createServer(app);

// Initialize database
getDb();

// Middleware
app.use(cors());

// Stripe webhook requires the raw request body for signature verification, so
// raw body parsing must be installed BEFORE express.json() on that exact path.
app.use('/api/v1/payment/webhook', express.raw({ type: 'application/json' }));

app.use(express.json());

// Health check
app.get('/health', (_req, res) => {
  res.json({ success: true, data: { status: 'ok', timestamp: new Date().toISOString() } });
});

// Routes
app.use('/api/v1/auth', authRoutes);
app.use('/api/v1/devices', deviceRoutes);
app.use('/api/v1/pair', pairRoutes);
app.use('/api/v1/locations', locationRoutes);
app.use('/api/v1/subscription', subscriptionRoutes);
app.use('/api/v1/payment', paymentRoutes);
app.use('/api/v1/license', licenseRoutes);

// WebSocket
setupWebSocket(server);

// Start
server.listen(config.port, () => {
  console.log(`[Server] PowerSaving server running on port ${config.port}`);
});

export default app;
