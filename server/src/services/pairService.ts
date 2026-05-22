import { v4 as uuidv4 } from 'uuid';
import { getDb } from '../database';

export interface Pair {
  id: string;
  pairCode: string;
  deviceAId: string;
  deviceBId: string;
  mode: string;
  status: string;
  createdAt: string;
}

function generatePairCode(): string {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  let code = '';
  for (let i = 0; i < 6; i++) {
    code += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return code;
}

export function createPair(userId: string, mode: string): Pair {
  const db = getDb();
  const id = uuidv4();
  const now = new Date().toISOString();
  let pairCode = generatePairCode();

  // Ensure unique pair code
  while (db.prepare('SELECT id FROM pairs WHERE pairCode = ?').get(pairCode)) {
    pairCode = generatePairCode();
  }

  // Get the first active device for this user
  const device = db.prepare('SELECT id FROM devices WHERE userId = ? AND isActive = 1 ORDER BY createdAt ASC LIMIT 1').get(userId) as any;
  if (!device) {
    throw new Error('No active device found. Register a device first.');
  }

  db.prepare(
    'INSERT INTO pairs (id, pairCode, deviceAId, deviceBId, mode, status, createdAt) VALUES (?, ?, ?, ?, ?, ?, ?)'
  ).run(id, pairCode, device.id, '', mode, 'pending', now);

  return db.prepare('SELECT * FROM pairs WHERE id = ?').get(id) as Pair;
}

export function joinPair(userId: string, pairCode: string): Pair {
  const db = getDb();

  const pair = db.prepare('SELECT * FROM pairs WHERE pairCode = ?').get(pairCode) as any;
  if (!pair) {
    throw new Error('Invalid pair code');
  }
  if (pair.status !== 'pending') {
    throw new Error('Pair already has a partner');
  }

  // Get first active device for the joining user
  const device = db.prepare('SELECT id FROM devices WHERE userId = ? AND isActive = 1 ORDER BY createdAt ASC LIMIT 1').get(userId) as any;
  if (!device) {
    throw new Error('No active device found. Register a device first.');
  }

  db.prepare('UPDATE pairs SET deviceBId = ?, status = ? WHERE id = ?').run(device.id, 'active', pair.id);
  return db.prepare('SELECT * FROM pairs WHERE id = ?').get(pair.id) as Pair;
}

export function listPairs(userId: string): Pair[] {
  const db = getDb();
  const userDevices = db.prepare('SELECT id FROM devices WHERE userId = ?').all(userId) as any[];
  const deviceIds = userDevices.map((d: any) => d.id);
  if (deviceIds.length === 0) return [];

  const placeholders = deviceIds.map(() => '?').join(',');
  return db.prepare(
    `SELECT * FROM pairs WHERE (deviceAId IN (${placeholders}) OR deviceBId IN (${placeholders})) ORDER BY createdAt DESC`
  ).all(...deviceIds, ...deviceIds) as Pair[];
}

export function deletePair(userId: string, pairId: string): void {
  const db = getDb();

  const pair = db.prepare('SELECT * FROM pairs WHERE id = ?').get(pairId) as any;
  if (!pair) {
    throw new Error('Pair not found');
  }

  // Check ownership: user must own either deviceA or deviceB
  const userDevices = db.prepare('SELECT id FROM devices WHERE userId = ?').all(userId) as any[];
  const deviceIds = userDevices.map((d: any) => d.id);
  if (!deviceIds.includes(pair.deviceAId) && !deviceIds.includes(pair.deviceBId)) {
    throw new Error('Not authorized to delete this pair');
  }

  db.prepare('DELETE FROM pairs WHERE id = ?').run(pairId);
}
