# CC Agent 3: Node.js 后端 (完整的 Server)

## 目标
搭建完整的 Node.js/TypeScript 后端: WebSocket relay + REST API + Auth + License。

## 工作目录
C:\AI_WORKSPACE\PowerSaving\server

## 前置条件
- Node.js v25.8.1
- 项目目录已存在
- 共享 API 合同: ../shared/API_CONTRACTS.md

## 任务

### 1. 初始化项目
`powershell
cd C:\AI_WORKSPACE\PowerSaving\server
npm init -y
npm install express ws pg jsonwebtoken bcryptjs cors dotenv uuid stripe twilio better-sqlite3
npm install -D typescript @types/node @types/express @types/ws @types/bcryptjs @types/cors @types/uuid ts-node nodemon
npx tsc --init
`

### 2. tsconfig.json
- target: ES2022
- module: commonjs
- outDir: ./dist
- rootDir: ./src
- strict: true

### 3. 项目结构 (src/)
src/
  index.ts          # 入口, Express + WS 服务器启动
  config.ts         # 环境变量: PORT, JWT_SECRET, DB_PATH, STRIPE_KEY, TWILIO_SID
  database.ts       # SQLite 初始化 (dev 期) / PostgreSQL 预留 (prod)
  middleware/
    auth.ts         # JWT 验证中间件
    rateLimit.ts    # 速率限制
  routes/
    auth.ts         # 注册/登录/OTP
    user.ts         # 用户资料
    device.ts       # 设备注册/列表
    pair.ts         # 配对创建/加入/列表/删除
    location.ts     # 位置历史
    subscription.ts # 订阅查询
    license.ts      # License 验证
    payment.ts      # Stripe Checkout + Webhook
  websocket/
    handler.ts      # WebSocket 连接管理
    location.ts     # 位置上报 + 转发
    status.ts       # 在线/离线
  services/
    authService.ts      # 注册, 登录, JWT 签发
    otpService.ts       # OTP 生成, 验证, 过期
    pairService.ts      # 配对码生成, 配对逻辑
    licenseService.ts   # Token 签发, 验证, 宽限期
    stripeService.ts    # Stripe Checkout, Webhook
    locationService.ts  # 位置存储, 查询

### 4. 数据库 Schema (SQLite, database.ts)
- users: id, email, password(bcrypt), phone, name, timezone, isVerified, createdAt
- devices: id, userId, deviceId, name, platform, model, isActive, lastSeen, createdAt
- pairs: id, pairCode, deviceAId, deviceBId, mode, status, createdAt
- locations: id, deviceId, latitude, longitude, accuracy, battery, speed, timestamp
  * INDEX on (deviceId, timestamp DESC)
- subscriptions: id, userId, status, baseDevicePairs, extraDevicePairs, devicePairLimit, historyDays, stripeSubId, stripeCusId, currentPeriodEnd, graceEnd, createdAt
- subscription_addons: id, subscriptionId, addonType, quantity, stripeAddonId, createdAt
- otp_codes: id, phone, code, expiresAt, verified

### 5. REST 路由实现
参考 shared/API_CONTRACTS.md 所有接口

关键实现:
- auth.ts: 注册 bcrypt 哈希, 登录签发 JWT (RS256), OTP 6 位随机 + 5分钟过期
- pair.ts: 6 位配对码 (字母+数字), 24h 过期, 检查 devicePairLimit
- license.ts: 验证 JWT 签名 + 过期 + 设备配额
- payment.ts: Stripe Checkout Session 创建 + Webhook 处理订阅事件
- subscription.ts: 按用量计算 devicePairLimit = basePairs + extraPairs

### 6. WebSocket 实现 (websocket/)
- 连接认证: 从 URL query param ?token=xxx 读取 JWT
- 连接映射: Map<userId, Set<WebSocket>>
- 位置转发: 收到 location:update -> 查询所有配对此 device 的用户 -> 转发 location:relay
- 在线状态: 连接建立 -> status:online | 断开 -> status:offline
- 心跳: 每 30 秒 ping/pong

### 7. Stripe 集成
- checkout: 创建 Stripe Checkout Session (mode=subscription)
  * basePairs 作为 quantity, extraPairs 作为 addon
- webhook: 监听 checkout.session.completed, invoice.paid, customer.subscription.updated
  * 更新数据库 subscriptions 状态和配额

### 8. License 系统
- 签发: 用户付费/续费后, 签发 RS256 JWT
- 校验: POST /license/verify
  * 有效 -> 返回 { valid: true, devicePairLimit, exp }
  * 过期 <= 3 天 -> 返回 { valid: true, status: 'grace' }
  * 过期 > 3 天 -> 返回 { valid: false }
- 宽限期在 subscription.graceEnd 字段管理

### 9. 环境变量 (.env 文件)
PORT=3000
JWT_PRIVATE_KEY=... (RS256 private key)
JWT_PUBLIC_KEY=... (RS256 public key)
DB_PATH=./data/powersaving.db
STRIPE_SECRET_KEY=...
STRIPE_WEBHOOK_SECRET=...
TWILIO_ACCOUNT_SID=...
TWILIO_AUTH_TOKEN=...
TWILIO_PHONE_NUMBER=...

### 10. package.json scripts
- "dev": "nodemon --exec ts-node src/index.ts"
- "build": "tsc"
- "start": "node dist/index.js"
- "seed": "ts-node src/seed.ts" (生成测试数据)

## 成功标准
1. npm run dev 启动后 3000 端口可访问
2. POST /auth/register 返回成功
3. WebSocket 连接 ws://localhost:3000/ws 可握手
4. POST /pair/create 返回 6 位配对码
5. WebSocket 收到 location:update 后转发给配对设备
6. Stripe webhook 能正确处理订阅 (可先 mock)

## 注意
- 开发期用 SQLite (better-sqlite3), 生产迁移到 PostgreSQL
- OTP 发送先 console.log (实际集成 Twilio)
- 支付先 mock checkout URL, 最后集成 Stripe
- 保存日志: console.log + 错误栈
