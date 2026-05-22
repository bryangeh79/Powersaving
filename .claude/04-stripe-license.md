# CC Agent 4: Stripe 支付 + License 系统 (专项)

## 目标
实现完整的 Stripe 支付集成和 License Token 签发/验证系统, 确保商业闭环。

## 工作目录
C:\AI_WORKSPACE\PowerSaving\server\src

## 前置条件
- CC Agent 3 已完成基础后端框架 (Express, 路由, 数据库)
- 共享 API 合同: ../../shared/API_CONTRACTS.md

## 任务

### 1. Stripe 配置 (services/stripeService.ts)
- 初始化 Stripe SDK (API key 从环境变量读取)
- 产品/定价:
  * 基础订阅 (每个 base_device_pair 单位)
  * 附加设备对 (extra_device_pair addon)
- 创建 Checkout Session:
  `	ypescript
  async function createCheckoutSession(userId: string, basePairs: number, extraPairs: number): Promise<string>
  `
  * mode: 'subscription'
  * line_items: 基础 + 附加
  * metadata: { userId, basePairs, extraPairs }
  * success_url: 'powersaving://payment/success'
  * cancel_url: 'powersaving://payment/cancel'

### 2. Stripe Webhook (routes/payment.ts)
- 端点: POST /payment/webhook
- 验证签名 (stripe webhook secret)
- 事件处理:
  * checkout.session.completed:
    - 创建/更新 subscriptions 表
    - 设置 status='active', currentPeriodEnd
    - 调用 licenseService.issueToken(userId)
  * invoice.paid:
    - 续期 currentPeriodEnd
    - 重置 graceEnd = null
  * customer.subscription.updated:
    - 同步 quantity 变更到 extraDevicePairs
  * customer.subscription.deleted:
    - 设置 status='cancelled'

### 3. License Token 服务 (services/licenseService.ts)

`	ypescript
// 生成 RSA 密钥对 (首次运行自动生成)
function generateKeyPair(): { publicKey: string, privateKey: string }

// 签发 Token
function issueToken(userId: string, devicePairLimit: number): string
// JWT payload: { sub: userId, devicePairLimit, exp: now+30d, iat: now, jti: uuid }

// 验证 Token
function verifyToken(token: string): { valid: boolean, payload?: LicensePayload, status?: 'active'|'grace'|'expired' }

// 公钥导出 (给 App 端嵌入)
function getPublicKey(): string
`

### 4. License 路由 (routes/license.ts)
- POST /license/verify:
  * 输入: { token: string }
  * 查询 subscriptions 表确认最新状态
  * 返回设备配额和到期信息
  * 宽限期逻辑: 过期 <= 3 天仍返回 valid, 标记 grace

### 5. 订阅路由 (routes/subscription.ts)
- GET /subscription: 返回当前订阅详情
- POST /subscription/change: 变更设备对数量
  * 重新计算价格 -> Stripe 创建新的 Invoice
- POST /subscription/cancel: 取消订阅

### 6. 公钥管理
- 项目启动时检查 keys/ 目录
- 如果不存在 RSA 密钥对, 自动生成
- 公钥保存为 JSON, 用于 App 端 JWT 验证
- 导出文件: keys/public.key (供 App 端嵌入)

### 7. 免费试用策略 (临时, 直到定价确定)
- 新用户注册时自动创建试用 subscription
- 14 天试用期, devicePairLimit = 2
- 试用到期自动转入 'expired' 状态

### 8. 测试工具 (scripts/test-payment.ts)
- 模拟 Stripe Checkout 创建
- 模拟 Webhook 事件
- 测试 License 签发和验证流程

## 数据流

用户支付:
  App -> POST /payment/create-checkout -> Stripe Checkout URL
  -> 用户浏览器支付 -> Stripe -> Webhook -> 签发 License Token -> App 收到 token

License 校验:
  App 启动 -> 校验本地 JWT -> 每 6 小时 POST /license/verify -> Server 校验 -> 返回状态

## 注意
- Stripe 测试先用 test mode API key
- Webhook 本地测试用 stripe listen (Stripe CLI) 或 ngrok
- 密钥文件 keys/ 不要提交到 git
- RSA 密钥至少 2048 bit
