# CC Agent 1: Flutter Project + 后台定位 + Google Maps

## 目标
搭建 Flutter 项目脚手架，实现双端后台定位和 Google Maps 集成。

## 工作目录
C:\AI_WORKSPACE\PowerSaving\app

## 前置条件
- Flutter SDK 已安装 (C:\flutter)
- Android SDK 已配置 (C:\Android)
- 共享 API 合同: ../shared/API_CONTRACTS.md

## 任务

### 1. 创建 Flutter 项目
`powershell
cd C:\AI_WORKSPACE\PowerSaving
flutter create --org com.powersaving --project-name power_saving app
`

### 2. pubspec.yaml 必要依赖
- location: ^8.0.0 (跨平台定位)
- google_maps_flutter: ^2.10.0
- web_socket_channel: ^3.0.0
- http: ^1.2.0
- flutter_background_service: ^5.0.0 (Android 前景服务)
- shared_preferences: ^2.3.0
- flutter_local_notifications: ^18.0.0 (iOS 后台常驻通知)
- provider: ^6.1.0 (状态管理)
- jwt_decoder: ^2.0.1

### 3. Android 配置
- android/app/src/main/AndroidManifest.xml:
  * ACCESS_FINE_LOCATION, ACCESS_BACKGROUND_LOCATION
  * FOREGROUND_SERVICE, FOREGROUND_SERVICE_LOCATION
  * RECEIVE_BOOT_COMPLETED
  * REQUEST_INSTALL_PACKAGES (Device Admin)
  * INTERNET 权限
- android/app/build.gradle: minSdk 23, targetSdk 36
- android/app/src/main/kotlin/.../MainActivity.kt:
  * DeviceAdminReceiver 注册

### 4. iOS 配置
- ios/Runner/Info.plist:
  * NSLocationWhenInUseUsageDescription
  * NSLocationAlwaysAndWhenInUseUsageDescription
  * UIBackgroundModes: location, fetch
- ios/Runner.xcodeproj: 最低部署目标 iOS 15.0

### 5. 后台定位服务 (lib/services/location_service.dart)
- 启动 foreground service (Android 显示低显眼度通知)
- 启动 CLLocationManager (iOS always authorization)
- 定时采集: GPS + Network 综合定位
- 频率: Android ~10秒, iOS ~30秒~2分钟
- 携带: latitude, longitude, accuracy, battery, speed, timestamp
- 调用 WebSocket 上报 (location:update)
- 离线缓存: 无网络时存 SharedPreferences, 恢复后补发

### 6. 授权引导服务 (lib/services/permission_service.dart)
- 检查/请求定位权限
- Android: 引导用户加白名单 (自启动/省电例外)
- 状态管理: 追踪当前授权状态

### 7. WebSocket 服务 (lib/services/websocket_service.dart)
- 连接 ws://localhost:3000/ws
- 自动重连 (指数退避)
- 发送: location:update, status:online, status:offline
- 接收: location:relay, pair:request, alert:battery_low
- 携带 auth token 在连接头

### 8. Google Maps 集成 (lib/services/map_service.dart)
- 初始化 Google Maps (API key 后期由用户提供)
- 标记点显示: 根据收到的 location:relay 更新标记
- 多设备同屏显示
- 显示: 设备名, 电量, 最后更新时间
- 跟随模式 (可选)

### 9. Provider 状态管理
- LocationProvider (位置状态, 设备标记)
- AuthProvider (登录态, token, user)
- PairProvider (配对列表, 在线状态)
- SubscriptionProvider (订阅信息, 配额)

### 10. License 校验 (lib/services/license_service.dart)
- 启动时校验本地 JWT (RS256 公钥硬编码)
- 每 6 小时 POST /license/verify
- 过期处理: 过期->弹出付费页 | 宽限期->降级提示

## 成功标准
1. flutter run 可以启动并看到地图 (Google Maps placeholder)
2. Android 上授权后通知栏显示常驻通知
3. 在 Android 上杀掉 App -> 后台仍上报
4. lib/services/ 下所有文件无 lint 错误

## 注意
- 不上架商店, SSL pinning 不需要
- Google Maps API key 先用占位符 "YOUR_API_KEY"
- 后台定位是核心命脉, 质量优先
