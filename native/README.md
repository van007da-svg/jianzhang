# 简账家庭版：iOS 私人安装版

此目录为 iPhone / iPad 私人安装版的 Capacitor 工程。**本项目只开发 iOS，不开发 Android。** 当前网页版继续保留在 `/family/`，不会覆盖旧版主站。

## 目标
- 使用 Capacitor 将现有家庭账本封装为 iOS 应用。
- 继续连接现有 Supabase 项目与家庭账号。
- 不迁移、不清空、不重建现有账单数据库。
- 网页版和 iOS 版共用同一家庭账号及云端账本。

## 本地构建要求
- Node.js 20 或更新版本
- macOS + Xcode
- iPhone / iPad 真机安装需要有效的 Apple 签名配置；可使用 Xcode 的个人团队签名进行有限期限的个人设备测试，或使用 Apple Developer Program 进行更方便的 TestFlight / 分发。

## 初始化
```bash
cd native
npm install
npm run cap:sync
npx cap add ios
npx cap sync ios
npm run ios
```

## 数据安全说明
工程不包含数据库重置、数据迁移或删除脚本。安装后应使用现有家庭账号登录。不要为了排查问题清空云端数据或重建家庭账号。

## 当前状态
这是 iOS 原生工程脚手架，不是已签名的 IPA，也不是可直接安装的成品。需要在 macOS + Xcode 环境中生成 iOS 项目、编译、签名并安装。现有家庭账本同步仍依赖 Supabase，需在真机上验证登录、历史数据完整性、离线记录和同步冲突后，才能作为日常使用版本交付。
