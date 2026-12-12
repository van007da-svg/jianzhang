#!/bin/bash
set -euo pipefail

REPO_URL="https://github.com/van007da-svg/jianzhang.git"
BRANCH="native-private-app"
WORK_DIR="$HOME/JianZhang-iOS"

echo "=== 简账家庭版 iOS 工程准备 ==="

if ! command -v git >/dev/null 2>&1; then
  echo "未检测到 Git。请先安装 Xcode Command Line Tools：在终端运行 xcode-select --install"
  read -r -p "安装完成后按回车继续..."
fi

if ! command -v node >/dev/null 2>&1; then
  echo "未检测到 Node.js 20+。请先从 https://nodejs.org 安装 LTS 版本，然后重新运行本脚本。"
  read -r -p "按回车退出..."
  exit 1
fi

NODE_MAJOR="$(node -p 'Number(process.versions.node.split(".")[0])')"
if [ "$NODE_MAJOR" -lt 20 ]; then
  echo "当前 Node.js 版本低于 20，请升级到 Node.js 20 或更新版本。"
  read -r -p "按回车退出..."
  exit 1
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "未检测到 Xcode 命令行环境。请先安装并首次打开 Xcode，接受许可协议后重新运行。"
  read -r -p "按回车退出..."
  exit 1
fi

if [ -d "$WORK_DIR/.git" ]; then
  cd "$WORK_DIR"
  git fetch origin
  git checkout "$BRANCH"
  git pull --ff-only origin "$BRANCH"
else
  git clone --branch "$BRANCH" --single-branch "$REPO_URL" "$WORK_DIR"
  cd "$WORK_DIR"
fi

cd native
npm install
npm run cap:sync

if [ ! -d "ios" ]; then
  npx cap add ios
fi

npx cap sync ios

if [ ! -d "ios/App/App.xcworkspace" ]; then
  echo "iOS 工程未能生成，请检查上方错误信息。"
  read -r -p "按回车退出..."
  exit 1
fi

echo ""
echo "工程已准备好，正在打开 Xcode。"
open ios/App/App.xcworkspace

echo ""
echo "在 Xcode 中："
echo "1. 选择左侧 App 项目，再进入 Signing & Capabilities。"
echo "2. 勾选 Automatically manage signing。"
echo "3. Team 选择你的 Personal Team（先在 Xcode > Settings > Accounts 登录 Apple 账号）。"
echo "4. 将 iPhone 连接 Mac，解锁并信任此电脑。"
echo "5. 顶部运行设备选择你的 iPhone，点击 ▶ Run。"
echo ""
echo "首次运行可能需要在 iPhone：设置 > 隐私与安全性 > 开发者模式 中开启开发者模式。"
echo "注意：免费个人签名有有效期限制；这不是长期免维护安装包。"
read -r -p "按回车关闭..."
