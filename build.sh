#!/bin/bash
# 卡灵战境 - Android APK 构建脚本
# 使用方法: bash build.sh

set -e

PROJECT_DIR="$HOME/.openclaw/workspace/card_realm"
ANDROID_SDK_DIR="$HOME/android-sdk"

echo "=========================================="
echo "  卡灵战境 - Android APK 构建脚本"
echo "=========================================="

cd "$PROJECT_DIR"
echo "📁 项目目录: $(pwd)"

# 检查 Flutter
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter 未找到！请先安装 Flutter SDK"
    echo "   下载地址: https://docs.flutter.dev/get-started/install/macos"
    exit 1
fi

echo "✅ Flutter 版本:"
flutter --version

# 检查 Android SDK
if [ -z "$ANDROID_HOME" ] && [ ! -d "$ANDROID_SDK_DIR" ]; then
    echo ""
    echo "⚠️  Android SDK 未配置，是否自动安装？ [y/N]"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        echo "📥 正在安装 Android SDK..."
        mkdir -p "$ANDROID_SDK_DIR/cmdline-tools"
        cd "$ANDROID_SDK_DIR/cmdline-tools"
        curl -o tools.zip https://dl.google.com/android/repository/commandlinetools-mac-11076708_latest.zip
        unzip -q tools.zip
        mv cmdline-tools latest
        export ANDROID_HOME="$ANDROID_SDK_DIR"
        export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"
        yes | sdkmanager --licenses > /dev/null 2>&1 || true
        sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0"
        echo "✅ Android SDK 安装完成"
        cd "$PROJECT_DIR"
    else
        echo "❌ 请手动配置 Android SDK 后重试"
        exit 1
    fi
fi

if [ -n "$ANDROID_HOME" ]; then
    echo "✅ ANDROID_HOME: $ANDROID_HOME"
fi

# 设置环境变量
export ANDROID_HOME="${ANDROID_HOME:-$ANDROID_SDK_DIR}"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools"

echo ""
echo "🔍 运行 flutter doctor..."
flutter doctor || true

echo ""
echo "📦 获取依赖..."
flutter pub get

echo ""
echo "🔨 开始构建 Debug APK..."
echo "   （首次构建需下载 Gradle，请耐心等待）"
flutter build apk --debug

echo ""
echo "=========================================="
echo "  ✅ 构建完成！"
echo "=========================================="
echo ""
APK_PATH="$PROJECT_DIR/build/app/outputs/flutter-apk/app-debug.apk"
if [ -f "$APK_PATH" ]; then
    APK_SIZE=$(du -h "$APK_PATH" | cut -f1)
    echo "📍 APK 路径: $APK_PATH"
    echo "📦 APK 大小: $APK_SIZE"
    echo ""
    echo "📱 安装到手机:"
    echo "   adb install $APK_PATH"
    echo ""
    echo "💾 或复制到手机:"
    echo "   scp $APK_PATH your_phone:/Download/"
else
    echo "❌ APK 文件未找到"
    exit 1
fi
