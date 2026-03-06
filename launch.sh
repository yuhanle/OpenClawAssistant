#!/bin/bash

# 文希管理器快速启动脚本

echo "🐱 启动文希管理器..."

APP_PATH="$HOME/Projects/WenxiManager/build/Debug/WenxiManager.app"

if [ ! -d "$APP_PATH" ]; then
    echo "❌ 错误: 找不到应用"
    echo "请先用 build.sh 构建应用"
    exit 1
fi

echo "✅ 找到应用: $APP_PATH"
echo "🚀 正在启动..."

open "$APP_PATH"

echo "✨ 文希管理器已启动！"