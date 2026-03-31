#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# 卡灵战境 · 一键构建 APK 脚本
# 使用方法：bash build_apk.sh
# 运行环境：Mac mini（需要 Flutter SDK）
# ═══════════════════════════════════════════════════════════════════════════

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "════════════════════════════════════════════════════"
echo "  🎮  卡灵战境  APK 构建脚本"
echo "════════════════════════════════════════════════════"
echo ""

# 1. 检查 Flutter
if ! command -v flutter &> /dev/null; then
    echo "❌ 未找到 flutter，请先安装 Flutter SDK"
    echo "   参考：https://docs.flutter.dev/get-started/install/macos"
    exit 1
fi

# 2. 检查 Flutter 版本
echo "📦 Flutter 版本："
flutter --version
echo ""

# 3. 清理旧构建
echo "🧹 清理旧构建..."
flutter clean
rm -rf build/

# 4. 获取依赖
echo "📥 获取依赖（需要联网）..."
flutter pub get
echo ""

# 5. 生成音效文件（如果没有的话）
if [ ! -d "assets/sounds" ] || [ -z "$(ls -A assets/sounds/*.wav 2>/dev/null)" ]; then
    echo "🔊 生成游戏音效..."
    python3 tools/generate_sounds.py
    echo ""
fi

# 6. 构建 APK
echo "🔨 开始构建 APK（Debug版）..."
echo "   这可能需要 3-10 分钟，请耐心等待..."
echo ""

flutter build apk --debug

# 7. 检查结果
APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
if [ -f "$APK_PATH" ]; then
    APK_SIZE=$(du -h "$APK_PATH" | cut -f1)
    echo ""
    echo "════════════════════════════════════════════════════"
    echo "  ✅ 构建成功！"
    echo "════════════════════════════════════════════════════"
    echo ""
    echo "  📦 APK 路径：$APK_PATH"
    echo "  📏 APK 大小：$APK_SIZE"
    echo ""
    echo "  安装到手机："
    echo "    adb install -r build/app/outputs/flutter-apk/app-debug.apk"
    echo ""
else
    echo "❌ 构建失败，请检查上方错误信息"
    exit 1
fi
