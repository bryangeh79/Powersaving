# 启动指南 — PowerSaving

## 环境要求
- Node.js >= 20
- Flutter 3.x (C:\flutter)
- JDK 21 (C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot)
- Android SDK (C:\Android)

## 启动 4 个 Claude Code Agent

打开 4 个终端, 分别运行:

### 终端 1: Flutter Core (后台定位 + Maps)
`powershell
cd C:\AI_WORKSPACE\PowerSaving\app
claude .claude/01-flutter-core.md
`

### 终端 2: Flutter UI (所有页面)
`powershell
cd C:\AI_WORKSPACE\PowerSaving\app
claude .claude/02-flutter-ui.md
`

### 终端 3: Node.js 后端
`powershell
cd C:\AI_WORKSPACE\PowerSaving\server
claude .claude/03-node-backend.md
`

### 终端 4: Stripe + License
`powershell
cd C:\AI_WORKSPACE\PowerSaving\server\src
claude .claude/04-stripe-license.md
`

## Phase 1 交付物检查表
- [ ] Flutter 项目可编译 (flutter build apk --debug)
- [ ] Android 后台定位持续上报 (划掉 App 仍在跑)
- [ ] iOS 后台定位可运行 (紫色箭头出现)
- [ ] Node.js Server 启动, 3000 端口可访问
- [ ] WebSocket 实时转发位置
- [ ] 用户注册/登录/OTP 完整
- [ ] 设备配对流程完整
- [ ] License 签发 + 校验 + 过期处理
- [ ] Stripe Checkout + Webhook 集成
- [ ] 配对列表 + 地图实时更新

## 架构图
project structure:
  app/               - Flutter 跨平台 App
  server/            - Node.js 后端 Server
  shared/            - API 合同 (所有 Agent 共享)
  .claude/           - Claude Code task specs
  scripts/           - 开发工具脚本
