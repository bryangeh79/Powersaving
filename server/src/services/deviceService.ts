import { v4 as uuidv4 } from 'uuid';
import { getDb } from '../database';

export interface Device {
  id: string;
  userId: string;
  deviceId: string;
  name: string;
  platform: string;
  model: string;
  isActive: number;
  lastSeen: string;
  createdAt: string;
}

export function registerDevice(userId: string, deviceId: string, platform: string, model: string): Device {
  const db = getDb();
  const id = uuidv4();
  const now = new Date().toISOString();

  const existing = db.prepare('SELECT id FROM devices WHERE userId = ? AND deviceId = ?').get(userId, deviceId) as any;
  if (existing) {
    db.prepare('UPDATE devices SET isActive = 1, lastSeen = ?, platform = ?, model = ? WHERE id = ?')
      .run(now, platform, model, existing.id);
    return db.prepare('SELECT * FROM devices WHERE id = ?').get(existing.id) as Device;
  }

  db.prepare(
    'INSERT INTO devices (id, userId, deviceId, name, platform, model, isActive, lastSeen, createdAt) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)'
  ).run(id, userId, deviceId, model, platform, model, 1, now, now);

  return db.prepare('SELECT * FROM devices WHERE id = ?').get(id) as Device;
}

export function listDevices(userId: string): Device[] {
  const db = getDb();
  return db.prepare('SELECT * FROM devices WHERE userId = ? ORDER BY createdAt DESC').all(userId) as Device[];
}
