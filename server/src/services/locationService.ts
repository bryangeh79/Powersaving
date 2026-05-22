import { v4 as uuidv4 } from 'uuid';
import { getDb } from '../database';

export interface Location {
  id: string;
  deviceId: string;
  latitude: number;
  longitude: number;
  accuracy: number;
  battery: number;
  speed: number;
  timestamp: string;
}

export function saveLocation(
  deviceId: string,
  latitude: number,
  longitude: number,
  accuracy: number,
  battery: number,
  speed: number
): Location {
  const db = getDb();
  const id = uuidv4();
  const timestamp = new Date().toISOString();

  db.prepare(
    'INSERT INTO locations (id, deviceId, latitude, longitude, accuracy, battery, speed, timestamp) VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
  ).run(id, deviceId, latitude, longitude, accuracy, battery, speed, timestamp);

  return db.prepare('SELECT * FROM locations WHERE id = ?').get(id) as Location;
}

export function getLocations(deviceId: string, from?: string, to?: string): Location[] {
  const db = getDb();

  if (from && to) {
    return db.prepare(
      'SELECT * FROM locations WHERE deviceId = ? AND timestamp >= ? AND timestamp <= ? ORDER BY timestamp DESC'
    ).all(deviceId, from, to) as Location[];
  } else if (from) {
    return db.prepare(
      'SELECT * FROM locations WHERE deviceId = ? AND timestamp >= ? ORDER BY timestamp DESC'
    ).all(deviceId, from) as Location[];
  } else if (to) {
    return db.prepare(
      'SELECT * FROM locations WHERE deviceId = ? AND timestamp <= ? ORDER BY timestamp DESC'
    ).all(deviceId, to) as Location[];
  }

  return db.prepare(
    'SELECT * FROM locations WHERE deviceId = ? ORDER BY timestamp DESC LIMIT 100'
  ).all(deviceId) as Location[];
}
