# 🚀 5分钟快速构建指南

## 只需3条命令

```bash
cd ~/.openclaw/workspace/card_realm

# 1. 安装依赖
flutter pub get

# 2. 构建 APK
flutter build apk --debug

# 3. 安装到手机
adb install build/app/outputs/flutter-apk/app-debug.apk
```

---

## 如果 Flutter 找不到

```bash
export PATH="$PATH:~/Documents/trae_projects/longxia/flutter/bin"
flutter --version  # 验证
```

---

## 如果 Android SDK 报错

运行自动安装：
```bash
chmod +x ~/.openclaw/workspace/card_realm/setup_env.sh
bash ~/.openclaw/workspace/card_realm/setup_env.sh
```

---

## 构建产物

```
build/app/outputs/flutter-apk/app-debug.apk
```
大小约 30-50MB，直接安装到手机即可测试。
