#!/bin/bash
# 卡灵战境 - Android SDK 安装脚本（仅 Mac）
# 使用方法: bash setup_env.sh

set -e

ANDROID_SDK_DIR="$HOME/android-sdk"

echo "=========================================="
echo "  卡灵战境 - Android SDK 安装"
echo "=========================================="

# 检查是否已有 SDK
if [ -d "$ANDROID_SDK_DIR/cmdline-tools/latest" ]; then
    echo "✅ Android SDK 已存在于 $ANDROID_SDK_DIR"
    echo "   跳过安装步骤"
else
    echo "📥 正在下载 Android command-line tools..."
    mkdir -p "$ANDROID_SDK_DIR/cmdline-tools"
    cd "$ANDROID_SDK_DIR/cmdline-tools"

    curl -L -o tools.zip \
        "https://dl.google.com/android/repository/commandlinetools-mac-11076708_latest.zip"

    echo "📂 解压中..."
    unzip -q tools.zip
    mv cmdline-tools latest

    echo "✅ SDK tools 安装完成"
fi

# 设置环境变量
export ANDROID_HOME="$ANDROID_SDK_DIR"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"

# 接受协议
echo "📜 接受 Android SDK 协议..."
yes | sdkmanager --licenses > /dev/null 2>&1 || true

# 安装必要组件
echo "📦 安装 Android SDK 组件..."
sdkmanager \
    "platform-tools" \
    "platforms;android-34" \
    "build-tools;34.0.0" \
    "ndk;26.1.10909125" \
    "cmake;3.22.1"

echo ""
echo "=========================================="
echo "  ✅ Android SDK 安装完成！"
echo "=========================================="
echo ""
echo "📍 SDK 路径: $ANDROID_HOME"
echo ""
echo "请将以下内容添加到 ~/.zshrc :"
echo ""
echo 'export ANDROID_HOME="'"$ANDROID_SDK_DIR"'"'
echo 'export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"'
echo ""
echo "然后运行: source ~/.zshrc"
