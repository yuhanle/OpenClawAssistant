#!/bin/bash

# 文希管理器构建脚本
# Wenxi Manager Build Script

set -e

echo "🐱 文希管理器构建脚本"
echo "======================"

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 检查 Xcode
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ 错误: 未找到 Xcode，请先安装 Xcode"
    exit 1
fi

echo "✅ 找到 Xcode"

# 创建构建目录
BUILD_DIR="$SCRIPT_DIR/build"
mkdir -p "$BUILD_DIR"

# 清理之前的构建
echo "🧹 清理之前的构建..."
rm -rf "$BUILD_DIR"

# 构建项目
echo "🔨 开始构建..."
xcodebuild \
    -project "WenxiManager.xcodeproj" \
    -scheme "WenxiManager" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    CONFIGURATION_BUILD_DIR="$BUILD_DIR/Release" \
    build

# 检查构建结果
APP_PATH="$BUILD_DIR/Release/WenxiManager.app"
if [ -d "$APP_PATH" ]; then
    echo ""
    echo "✅ 构建成功!"
    echo ""
    echo "📦 应用位置: $APP_PATH"
    echo ""
    echo "🚀 启动方式:"
    echo "   1. 双击打开: open \"$APP_PATH\""
    echo "   2. 或拖到应用程序文件夹后从启动台打开"
    echo ""
    echo "📝 提示: 首次运行可能需要在系统设置 > 隐私与安全性中允许应用运行"
    echo ""
    
    # 询问是否复制到应用程序文件夹
    read -p "是否复制到应用程序文件夹? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        cp -R "$APP_PATH" "/Applications/"
        echo "✅ 已复制到 /Applications/WenxiManager.app"
        echo "🎉 现在可以从启动台打开文希管理器了!"
    fi
else
    echo "❌ 构建失败，未找到应用文件"
    exit 1
fi