# Shared API Contracts — 前后端共享定义

> 所有 CC Agent 必须遵守此文件定义的接口和数据模型。

## API 基础路径

Base URL: http://localhost:3000/api/v1
WebSocket: ws://localhost:3000/ws

## REST 接口

### 认证

| Method | Path | Body | Response |
|---|---|---|---|
| POST | /auth/register | { email, password, phone } | { userId, message } |
| POST | /auth/login | { email, password } | { token, user } |
| POST | /auth/otp/send | { phone } | { message } |
| POST | /auth/otp/verify | { phone, code } | { message } |

### 用户

| Method | Path | Body | Response |
|---|---|---|---|
| GET | /user/profile | — | { id, email, name, timezone } |
| PATCH | /user/profile | { name?, timezone? } | { user } |

### 设备

| Method | Path | Body | Response |
|---|---|---|---|
| GET | /devices | — | { devices: Device[] } |
| POST | /devices/register | { deviceId, platform, model } | { device } |

### 配对

| Method | Path | Body | Response |
|---|---|---|---|
| POST | /pair/create | { mode: 'mutual' | 'master_slave' } | { pairCode, pairId } |
| POST | /pair/join | { pairCode } | { pairId, pairedDevice } |
| GET | /pair/list | — | { pairs: Pair[] } |
| DELETE | /pair/:id | — | { message } |

### 订阅 & License

| Method | Path | Body | Response |
|---|---|---|---|
| GET | /subscription | — | { plan, devicePairLimit, status, periodEnd } |
| POST | /payment/create-checkout | { basePairs, extraPairs } | { checkoutUrl } |
| POST | /payment/webhook | Stripe event | { received: true } |
| POST | /license/verify | { token } | { valid, devicePairLimit, exp } |

### 位置

| Method | Path | Body | Response |
|---|---|---|---|
| GET | /locations/:deviceId | ?from=&to= | { locations: Location[] } |

## WebSocket 事件

### Client -> Server
{ event: 'location:update', data: { latitude, longitude, accuracy, battery, speed, timestamp } }
{ event: 'status:online', data: { deviceId } }
{ event: 'status:offline', data: { deviceId } }

### Server -> Client
{ event: 'location:relay', data: { deviceId, latitude, longitude, accuracy, battery, speed, timestamp, online } }
{ event: 'pair:request', data: { fromDeviceId, fromUserName, pairCode } }
{ event: 'alert:battery_low', data: { deviceId, battery } }

## 数据模型

Device: { id: string, userId: string, deviceId: string, name: string, platform: 'android'|'ios', model: string, isActive: bool, lastSeen: string }
Pair: { id: string, pairedDevice: Device, mode: 'mutual'|'master_slave', status: 'active'|'removed', createdAt: string }
Location: { id: string, deviceId: string, latitude: number, longitude: number, accuracy: number, battery: number, speed: number, timestamp: string }
LicenseToken(JWT): { sub: string, devicePairLimit: number, exp: number, iat: number, jti: string }
Subscription: { status: string, baseDevicePairs: number, extraDevicePairs: number, devicePairLimit: number, historyDays: number, currentPeriodEnd: string, graceEnd: string|null }

## License 验证
1. JWT RS256 签名验证 (公钥内嵌 App)
2. 检查 exp 是否过期
3. 每 6 小时向 Server POST /license/verify 轮询
4. Server 校验: valid -> 续签 | 过期<=3天 -> grace | 过期>3天 -> expired

## 错误格式
{ error: { code: string, message: string } }
常见: UNAUTHORIZED, PAIR_NOT_FOUND, PAIR_EXPIRED, LICENSE_EXPIRED, DEVICE_LIMIT_EXCEEDED, OTP_INVALID, OTP_EXPIRED
