#!/bin/bash
# Flutter 环境监控脚本
# 每30分钟检查一次，自动配置

LOG="/tmp/flutter-env-monitor.log"
echo "[$(date)] 环境检查开始" >> $LOG

# 1. 检查 Xcode
if [ -d "/Applications/Xcode.app" ]; then
    echo "[Xcode] ✅ 已安装" >> $LOG
    sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer 2>/dev/null && echo "[Xcode] ✅ 命令行工具已配置" >> $LOG
else
    echo "[Xcode] ⏳ 等待安装..." >> $LOG
fi

# 2. 检查 Android Studio
AS_COUNT=$(ls /Applications/ | grep -c "Android Studio" 2>/dev/null || echo "0")
if [ "$AS_COUNT" -gt 0 ]; then
    echo "[Android Studio] ✅ 已安装" >> $LOG
else
    echo "[Android Studio] ⏳ 等待安装..." >> $LOG
fi

# 3. 检查 Android SDK
if [ -d "$HOME/Library/Android/sdk" ]; then
    echo "[Android SDK] ✅ 已就绪" >> $LOG
    export ANDROID_HOME="$HOME/Library/Android/sdk"
    export ANDROID_SDK_ROOT="$HOME/Library/Android/sdk"
else
    echo "[Android SDK] ⏳ 等待 Android Studio 安装后自动配置" >> $LOG
fi

# 4. Flutter 环境检查
FLUTTER_PATH="$HOME/Documents/trae_projects/longxia/flutter"
if [ -d "$FLUTTER_PATH" ]; then
    export PATH="$FLUTTER_PATH/bin:$PATH"
    export HOME_TEMP="/tmp/fmonitor_$$"
    mkdir -p "$HOME_TEMP/.config"
    export HOME="$HOME_TEMP"
    export XDG_CONFIG_HOME="$HOME_TEMP/.config"
    
    echo "[Flutter] 检查环境..." >> $LOG
    flutter doctor 2>&1 | head -20 >> $LOG
    
    # 5. 如果环境就绪，尝试 flutter pub get
    if flutter doctor 2>&1 | grep -q "All checks passed\|Xcode\|Android toolchain"; then
        echo "[Flutter] ✅ 环境就绪，尝试 pub get" >> $LOG
        cd "$HOME/.openclaw/workspace/card_realm"
        flutter pub get >> $LOG 2>&1 || true
    fi
    
    rm -rf "$HOME_TEMP"
fi

echo "[$(date)] 检查完成" >> $LOG
echo "---" >> $LOG
