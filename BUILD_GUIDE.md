# 卡灵战境 — Android APK 构建指南
**最后更新：2026-04-06 01:00**

---

## ⚠️ 重要说明

Android 平台文件已准备好，但仍需要 **Flutter SDK** 来完成构建。
- Mac mini 必须有 Flutter SDK（路径：`~/Documents/trae_projects/longxia/flutter/`）
- Android SDK 需要安装（如未安装，下方有自动安装脚本）

---

## 第一步：在 Mac mini 上执行

### 方式 A：一键构建（推荐）

```bash
cd ~/.openclaw/workspace/card_realm

# 给脚本添加执行权限
chmod +x build.sh
chmod +x setup_env.sh

# 如果没有 Android SDK，先运行安装脚本
bash setup_env.sh

# 然后构建
bash build.sh
```

### 方式 B：手动构建

```bash
cd ~/.openclaw/workspace/card_realm

# 1. 设置 Flutter 路径（如果还没加到 PATH）
export PATH="$PATH:~/Documents/trae_projects/longxia/flutter/bin"

# 2. 设置 Android SDK 路径（如已安装）
export ANDROID_HOME=~/android-sdk  # 或 ~/Library/Android/sdk

# 3. 获取依赖
flutter pub get

# 4. 构建 Debug APK（约5-15分钟）
flutter build apk --debug

# 5. 查看 APK
ls -la build/app/outputs/flutter-apk/
```

---

## 第二步：安装到手机

```bash
# 方法1：ADB 安装（推荐）
adb install build/app/outputs/flutter-apk/app-debug.apk

# 方法2：复制到手机后手动安装
scp build/app/outputs/flutter-apk/app-debug.apk your_phone:/Download/
```

---

## 方式三：Codemagic 云构建（无需本地环境）

### 1. 推送到 GitHub

```bash
cd ~/.openclaw/workspace/card_realm
git init
git add .
git commit -m "卡灵战境 v1.0.0"
git remote add origin https://github.com/YOUR_USERNAME/card_realm.git
git push -u origin main
```

### 2. 配置 Codemagic

1. 访问 https://codemagic.io 注册（用 GitHub 账号）
2. 点击 "Add app"，选择 GitHub 仓库
3. 选择 `card_realm` 项目
4. `codemagic.yaml` 已自动识别
5. 点击 "Start build"

### 3. 下载 APK

构建完成后，APK 会发布到 Codemagic  downloads 页面。

---

## 方式四：GitHub Actions（免费）

项目已包含 `.github/workflows/android.yml`。

1. 推送到 GitHub 公开仓库
2. 在 GitHub → Settings → Secrets 添加 `KEYSTORE_BASE64`（如需发布签名）
3. Actions 会自动构建

---

## 环境检查清单

```bash
# 检查 Flutter
flutter --version
# 期望输出：Flutter 3.x.x

# 检查 Android SDK
echo $ANDROID_HOME
# 期望输出：类似 /Users/santiago/android-sdk 或 /Users/santiago/Library/Android/sdk

# 完整诊断
flutter doctor -v
```

---

## 常见问题

### Q: `flutter: command not found`
```bash
export PATH="$PATH:~/Documents/trae_projects/longxia/flutter/bin"
```

### Q: Android SDK 报 "cmdline-tools not found"
```bash
# 运行安装脚本
bash setup_env.sh
```

### Q: 首次构建很慢（下载 Gradle）
正常现象，首次需要下载 ~100MB。后续会快。

### Q: Google MLKit 警告
```
[MLKit] Warning: Expected slot count...
```
不影响运行，忽略即可。

---

## 构建产物

| 产物 | 路径 | 用途 |
|------|------|------|
| Debug APK | `build/app/outputs/flutter-apk/app-debug.apk` | 测试安装 |
| Release APK | `build/app/outputs/flutter-apk/app-release.apk` | 正式发布 |

---

## 下一步

APK 安装到手机后测试：
1. ⚔️ 对战系统（全力一击、召唤演出）
2. 🔍 扫描功能（需要相机权限）
3. 📖 剧情模式
4. 🔊 音效播放

如有问题，查看 `flutter doctor -v` 输出或截图发给我。
