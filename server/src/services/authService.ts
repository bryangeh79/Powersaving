import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { v4 as uuidv4 } from 'uuid';
import { getDb } from '../database';
import { config } from '../config';

export interface User {
  id: string;
  email: string;
  phone: string;
  name: string;
  timezone: string;
  isVerified: number;
  createdAt: string;
}

export async function register(email: string, password: string, phone: string): Promise<string> {
  const db = getDb();
  const id = uuidv4();
  const hashedPassword = await bcrypt.hash(password, 10);
  const createdAt = new Date().toISOString();

  const existing = db.prepare('SELECT id FROM users WHERE email = ?').get(email);
  if (existing) {
    throw new Error('Email already registered');
  }

  db.prepare(
    'INSERT INTO users (id, email, password, phone, name, timezone, isVerified, createdAt) VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
  ).run(id, email, hashedPassword, phone, '', '+08:00', 1, createdAt);

  return id;
}

export async function login(email: string, password: string): Promise<{ token: string; user: Omit<User, 'password'> }> {
  const db = getDb();
  const row = db.prepare('SELECT * FROM users WHERE email = ?').get(email) as any;
  if (!row) {
    throw new Error('Invalid email or password');
  }

  const valid = await bcrypt.compare(password, row.password);
  if (!valid) {
    throw new Error('Invalid email or password');
  }

  const token = jwt.sign(
    { userId: row.id, email: row.email },
    config.jwtSecret,
    { expiresIn: '7d' }
  );

  const { password: _, ...user } = row;
  return { token, user };
}

export function sendOtp(phone: string): void {
  const db = getDb();
  const code = Math.floor(100000 + Math.random() * 900000).toString();
  const id = uuidv4();
  const now = new Date();
  const expiresAt = new Date(now.getTime() + 5 * 60 * 1000).toISOString();
  const createdAt = now.toISOString();

  db.prepare(
    'INSERT INTO otp_codes (id, phone, code, expiresAt, verified, createdAt) VALUES (?, ?, ?, ?, ?, ?)'
  ).run(id, phone, code, expiresAt, 0, createdAt);

  console.log(`[OTP] Code for ${phone}: ${code}`);
}

export function verifyOtp(phone: string, code: string): boolean {
  const db = getDb();
  const row = db.prepare(
    'SELECT * FROM otp_codes WHERE phone = ? AND code = ? AND verified = 0 AND expiresAt > ? ORDER BY createdAt DESC LIMIT 1'
  ).get(phone, code, new Date().toISOString()) as any;

  if (!row) {
    throw new Error('Invalid or expired OTP');
  }

  db.prepare('UPDATE otp_codes SET verified = 1 WHERE id = ?').run(row.id);
  return true;
}
