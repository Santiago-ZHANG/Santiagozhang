#!/bin/bash
# Flutter 环境配置脚本
# 用法: chmod +x setup-flutter-env.sh && ./setup-flutter-env.sh

set -e

echo "=========================================="
echo "  卡灵战境 - Flutter 环境配置脚本"
echo "=========================================="
echo ""

# 检测 Flutter 路径
FLUTTER_PATH=""
if [ -d "$HOME/Documents/trae_projects/longxia/flutter" ]; then
    FLUTTER_PATH="$HOME/Documents/trae_projects/longxia/flutter"
elif [ -d "$HOME/flutter" ]; then
    FLUTTER_PATH="$HOME/flutter"
elif command -v flutter &> /dev/null; then
    FLUTTER_PATH=$(which flutter | xargs dirname | xargs dirname)
fi

if [ -z "$FLUTTER_PATH" ]; then
    echo "❌ 未找到 Flutter SDK"
    echo "请先安装 Flutter: https://docs.flutter.dev/get-started/install"
    exit 1
fi

echo "✅ 找到 Flutter: $FLUTTER_PATH"
export PATH="$FLUTTER_PATH/bin:$PATH"

# 配置临时 HOME 避免权限问题
export HOME_TEMP="/tmp/flutter_setup_$$"
mkdir -p "$HOME_TEMP/.config"
export HOME="$HOME_TEMP"
export XDG_CONFIG_HOME="$HOME_TEMP/.config"
export XDG_CACHE_HOME="$HOME_TEMP/.cache"

echo ""
echo "--- 1. Xcode 配置 ---"
if [ -d "/Applications/Xcode.app" ]; then
    echo "✅ Xcode 已安装"
    sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer 2>/dev/null || \
        xcode-select --switch /Applications/Xcode.app/Contents/Developer
    echo "✅ Xcode 命令行工具已配置"
else
    echo "⚠️ Xcode 未安装"
    echo "   请在 App Store 搜索 'Xcode' 免费安装"
    echo "   安装完成后重新运行此脚本"
fi

echo ""
echo "--- 2. Android SDK 配置 ---"
if [ -d "$HOME/Library/Android/sdk" ]; then
    echo "✅ Android SDK 已找到: $HOME/Library/Android/sdk"
    export ANDROID_HOME="$HOME/Library/Android/sdk"
    export ANDROID_SDK_ROOT="$HOME/Library/Android/sdk"
else
    echo "⚠️ Android SDK 未安装"
    echo "   请下载 Android Studio: https://developer.android.com/studio"
    echo "   安装后 Android SDK 会自动配置在 ~/Library/Android/sdk"
fi

echo ""
echo "--- 3. Flutter doctor 检查 ---"
flutter doctor --android-licenses << EOF
y
y
y
y
y
y
y
y
y
EOF

echo ""
echo "--- 4. 检查结果 ---"
flutter doctor

echo ""
echo "=========================================="
echo "  配置完成！"
echo "=========================================="
echo ""
echo "下一步:"
echo "  1. cd ~/.openclaw/workspace/card_realm"
echo "  2. flutter pub get"
echo "  3. flutter run"
echo ""

# 清理
rm -rf "$HOME_TEMP"
