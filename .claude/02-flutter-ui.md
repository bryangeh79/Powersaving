# CC Agent 2: Flutter UI 页面 (全部 UI)

## 目标
实现所有 Flutter UI 页面，连接到后台服务。

## 工作目录
C:\AI_WORKSPACE\PowerSaving\app\lib

## 前置条件
- CC Agent 1 已完成: location_service, websocket_service, providers
- 共享 API 合同: ../../shared/API_CONTRACTS.md

## 任务

### 1. 入口 / 路由 (main.dart)
- 检查登录态 -> 进入 App / 登录页
- 路由表:
  /login -> LoginScreen
  /register -> RegisterScreen
  /home -> HomeScreen (地图主页)
  /pair -> PairScreen
  /pair/join -> JoinPairScreen
  /devices -> DeviceListScreen
  /settings -> SettingsScreen
  /subscription -> SubscriptionScreen
  /pricing -> PricingScreen

### 2. 注册 / 登录页面 (screens/)
- LoginScreen: 邮箱 + 密码表单, 登录按钮, 跳注册
- RegisterScreen: 邮箱 + 密码 + 手机号, 发送 OTP, 验证 OTP
- 简洁设计, 白色背景, 圆角输入框
- 登录成功后存储 token, 跳转主页

### 3. 首页 - 地图 (screens/home_screen.dart)
- Google Maps 全屏显示
- 顶部浮动: App 标题 + 设置图标
- 底部浮动: 设备在线状态 + 电池 + 最后更新时间
- 标记 (Marker) 实时更新位置
- 下拉刷新
- 空状态: "请先配对设备"

### 4. 配对页面 (screens/pair_screen.dart)
- 当前配对设备列表 (卡片式)
- 每个设备: 名称, 平台图标, 在线/离线, 电量, 最后位置
- "添加设备" 按钮
- 点击配对进入地图定位此设备

### 5. 创建/加入配对 (screens/)
- CreatePairScreen: 生成 6 位配对码 (大字体显示) + 分享按钮
  * 选择配对模式: 互相可见 / 主从监控
- JoinPairScreen: 输入 6 位配对码 + 确认按钮
  * 成功后显示配对设备信息

### 6. 设置页面 (screens/settings_screen.dart)
- 用户信息 (名称, 邮箱)
- 订阅状态 + 管理按钮 (跳订阅页)
- 已用配额: "3/5 设备对"
- 授权管理: 重新引导定位授权
- 关于 / 版本
- 登出按钮

### 7. 订阅/价格页面 (screens/)
- SubscriptionScreen: 当前套餐, 到期时间, 管理按钮
- PricingScreen: 定价展示
  * 基础月费展示
  * "加购设备对" 滑块 + 价格计算
  * Stripe Checkout 按钮 (跳转浏览器)
  * 当前已加购数量

### 8. Widgets (widgets/)
- DeviceCard: 设备信息卡片 (名称, 电量, 在线状态)
- PairCodeCard: 大号配对码显示 + 分享
- BatteryIndicator: 电池图标 + 百分比
- MapMarkerInfo: 地图标记弹出信息卡片
- LoadingOverlay: 加载遮罩
- ErrorBanner: 错误提示横幅

### 9. 全局 Provider 连接
- AuthProvider -> 登录/注销/Token管理
- LocationProvider -> 位置上报状态, 设备标记
- PairProvider -> 配对列表, 配对/解配操作
- SubscriptionProvider -> 订阅信息, 配额

## 设计风格
- 主色: #7c3aed (紫色, 对应 iOS 定位箭头)
- 辅色: #34c759 (绿色, 在线/活跃)
- 背景: #f2f2f7 (浅灰)
- 卡片: 白底 + 圆角 12px + 阴影
- 字体: system-ui / -apple-system
- 按钮: 主色填充, 圆角 8px

## 成功标准
1. 所有页面可跳转、无白屏、无空错误
2. 地图显示设备标记
3. 配对流程完整
4. UI 符合上述设计风格

## 注意
- 先不用管 responsive, 以手机竖屏为主
- 页面加载时显示 loading, 失败时显示错误 + 重试
- 所有文本先用英文
