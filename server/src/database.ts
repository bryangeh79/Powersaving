import Database from 'better-sqlite3';
import path from 'path';

let db: Database.Database | null = null;

export function getDb(): Database.Database {
  if (db) return db;

  const dbPath = path.resolve(__dirname, '..', 'powersaving.db');
  db = new Database(dbPath);

  db.pragma('journal_mode = WAL');
  db.pragma('foreign_keys = ON');

  db.exec(`
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      email TEXT UNIQUE,
      password TEXT,
      phone TEXT,
      name TEXT,
      timezone TEXT DEFAULT '+08:00',
      isVerified INTEGER DEFAULT 0,
      createdAt TEXT
    );

    CREATE TABLE IF NOT EXISTS devices (
      id TEXT PRIMARY KEY,
      userId TEXT,
      deviceId TEXT,
      name TEXT,
      platform TEXT,
      model TEXT,
      isActive INTEGER DEFAULT 1,
      lastSeen TEXT,
      createdAt TEXT
    );

    CREATE TABLE IF NOT EXISTS pairs (
      id TEXT PRIMARY KEY,
      pairCode TEXT UNIQUE,
      deviceAId TEXT,
      deviceBId TEXT,
      mode TEXT CHECK(mode IN ('mutual','master_slave')),
      status TEXT DEFAULT 'pending',
      createdAt TEXT
    );

    CREATE TABLE IF NOT EXISTS locations (
      id TEXT PRIMARY KEY,
      deviceId TEXT,
      latitude REAL,
      longitude REAL,
      accuracy REAL,
      battery INTEGER,
      speed REAL,
      timestamp TEXT
    );

    CREATE INDEX IF NOT EXISTS idx_locations_device_ts ON locations(deviceId, timestamp DESC);

    CREATE TABLE IF NOT EXISTS otp_codes (
      id TEXT PRIMARY KEY,
      phone TEXT,
      code TEXT,
      expiresAt TEXT,
      verified INTEGER DEFAULT 0,
      createdAt TEXT
    );

    CREATE TABLE IF NOT EXISTS subscriptions (
      id TEXT PRIMARY KEY,
      userId TEXT UNIQUE,
      status TEXT DEFAULT 'active',
      baseDevicePairs INTEGER DEFAULT 1,
      extraDevicePairs INTEGER DEFAULT 0,
      devicePairLimit INTEGER DEFAULT 1,
      stripeSubId TEXT,
      stripeCusId TEXT,
      currentPeriodEnd TEXT,
      graceEnd TEXT,
      createdAt TEXT
    );

    CREATE TABLE IF NOT EXISTS subscription_addons (
      id TEXT PRIMARY KEY,
      subscriptionId TEXT,
      addonType TEXT,
      quantity INTEGER,
      stripeAddonId TEXT,
      createdAt TEXT
    );
  `);

  return db;
}
