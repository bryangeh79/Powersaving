import { Server as HttpServer } from 'http';
import { WebSocketServer, WebSocket } from 'ws';
import url from 'url';
import jwt from 'jsonwebtoken';
import { config } from '../config';
import { getDb } from '../database';

interface AuthenticatedSocket extends WebSocket {
  userId?: string;
  isAlive?: boolean;
}

const connections = new Map<string, Set<AuthenticatedSocket>>();

function getPairDevices(userId: string): string[] {
  const db = getDb();
  const userDevices = db.prepare('SELECT id FROM devices WHERE userId = ?').all(userId) as any[];
  const deviceIds = userDevices.map((d: any) => d.id);
  if (deviceIds.length === 0) return [];

  const placeholders = deviceIds.map(() => '?').join(',');
  const pairs = db.prepare(
    `SELECT * FROM pairs WHERE (deviceAId IN (${placeholders}) OR deviceBId IN (${placeholders})) AND status = 'active'`
  ).all(...deviceIds) as any[];

  const pairedDeviceIds = new Set<string>();
  for (const pair of pairs) {
    if (pair.deviceAId && !deviceIds.includes(pair.deviceAId)) pairedDeviceIds.add(pair.deviceAId);
    if (pair.deviceBId && !deviceIds.includes(pair.deviceBId)) pairedDeviceIds.add(pair.deviceBId);
  }

  // Find user IDs for paired devices
  if (pairedDeviceIds.size === 0) return [];

  const pdPlaceholders = Array.from(pairedDeviceIds).map(() => '?').join(',');
  const pairedUsers = db.prepare(
    `SELECT DISTINCT userId FROM devices WHERE id IN (${pdPlaceholders}) AND userId != ?`
  ).all(...Array.from(pairedDeviceIds), userId) as any[];

  return pairedUsers.map((u: any) => u.userId);
}

function sendToUser(userId: string, message: any) {
  const userSockets = connections.get(userId);
  if (!userSockets) return;

  const data = JSON.stringify(message);
  for (const ws of userSockets) {
    if (ws.readyState === WebSocket.OPEN) {
      ws.send(data);
    }
  }
}

export function setupWebSocket(server: HttpServer): WebSocketServer {
  const wss = new WebSocketServer({ server, path: '/ws' });

  const heartbeatInterval = setInterval(() => {
    wss.clients.forEach((ws) => {
      const sock = ws as AuthenticatedSocket;
      if (sock.isAlive === false) {
        sock.terminate();
        return;
      }
      sock.isAlive = false;
      sock.ping();
    });
  }, 30000);

  wss.on('close', () => {
    clearInterval(heartbeatInterval);
  });

  wss.on('connection', (ws: AuthenticatedSocket, req) => {
    ws.isAlive = true;

    ws.on('pong', () => {
      ws.isAlive = true;
    });

    // Auth via ?token= URL param
    const query = url.parse(req.url || '', true).query;
    const token = query.token as string;
    if (!token) {
      ws.close(4001, 'Authentication required');
      return;
    }

    try {
      const decoded = jwt.verify(token, config.jwtSecret) as { userId: string; email: string };
      ws.userId = decoded.userId;

      // Add to connection map
      if (!connections.has(decoded.userId)) {
        connections.set(decoded.userId, new Set());
      }
      connections.get(decoded.userId)!.add(ws);

      console.log(`[WS] User ${decoded.userId} connected`);
    } catch (err) {
      ws.close(4001, 'Invalid token');
      return;
    }

    ws.on('message', (raw: Buffer) => {
      try {
        const msg = JSON.parse(raw.toString());

        switch (msg.type) {
          case 'location:update': {
            // Relay location to paired devices
            const pairedUserIds = getPairDevices(ws.userId!);
            for (const pairedUserId of pairedUserIds) {
              sendToUser(pairedUserId, {
                type: 'location:update',
                fromUserId: ws.userId,
                data: msg.data,
              });
            }
            break;
          }
          case 'status:ping': {
            ws.send(JSON.stringify({ type: 'status:pong' }));
            break;
          }
          default:
            break;
        }
      } catch (err) {
        console.error('[WS] Message parse error:', err);
      }
    });

    ws.on('close', () => {
      if (ws.userId) {
        const userSockets = connections.get(ws.userId);
        if (userSockets) {
          userSockets.delete(ws);
          if (userSockets.size === 0) {
            connections.delete(ws.userId);
          }
        }
        console.log(`[WS] User ${ws.userId} disconnected`);
      }
    });
  });

  return wss;
}
