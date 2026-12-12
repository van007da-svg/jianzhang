# 简账家庭版：私人安装版原生壳

此目录为 iOS / Android 私人安装版的 Capacitor 工程基础。当前网页版继续保留在 `/family/`，不会覆盖旧版主站。

## 目标
- 使用 Capacitor 将现有家庭账本打包为 iOS 与 Android 应用。
- 继续连接现有 Supabase 项目与家庭账号。
- 不迁移、不清空、不重建现有账单数据库。
- Web 版和原生版共用相同数据模型与云端账本。

## 本地构建要求
- Node.js 20 或更新版本
- iOS：macOS + Xcode；真机安装需要 Apple 开发者签名配置
- Android：Android Studio + Android SDK

## 初始化
```bash
cd native
npm install
npm run cap:sync
npx cap add ios
npx cap add android
npx cap sync
```

## 打开原生工程
```npm run ios```
```npm run android```

## 数据安全说明
此工程不包含数据库重置、数据迁移或删除脚本。首次安装时，应用应使用现有家庭账号登录；不要使用新建数据库或清理浏览器/应用数据来“修复同步”。

## 当前状态
这是原生工程脚手架，不是已签名的 IPA / APK。iOS 和 Android 项目需要在具备对应原生开发环境的机器上生成、编译、签名和安装。原生端跨设备同步仍依赖现有 Supabase 后端，需继续完成真实设备验证。
