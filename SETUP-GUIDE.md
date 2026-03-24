# Flutter 环境配置指南

## 你的 Mac mini 当前状态

| 项目 | 状态 | 说明 |
|------|------|------|
| Flutter SDK | ✅ 已有 | `~/Documents/trae_projects/longxia/flutter` |
| Dart SDK | ✅ 已有 | Flutter 自带 |
| Xcode | ❌ 未安装 | App Store 免费下载 |
| Android SDK | ❌ 未安装 | Android Studio 自动带 |

---

## 第一步：安装 Xcode（Mac App Store 免费）

**点击下方链接，或手动操作：**

1. 打开 Mac App Store（底部 Dock 栏）
2. 搜索 **Xcode**
3. 点击「获取」→「安装」

或直接终端运行，我已为你打开页面：
```bash
open "https://apps.apple.com/us/app/xcode/id497799835"
```

**安装完成后**，终端运行：
```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
```
（输入密码时输入你 Mac 的登录密码）

---

## 第二步：安装 Android Studio（免费）

**下载链接（已为你打开浏览器）：**
```
https://developer.android.com/studio
```
或直接访问（国内镜像）：
```
https://developer.android.google.cn/studio
```

**安装步骤：**
1. 下载 dmg 文件（约 1.4GB）
2. 打开 dmg → 拖动 Android Studio 到 Applications
3. 首次打开会提示安装 Android SDK，确认即可
4. SDK 会自动安装到 `~/Library/Android/sdk`

---

## 第三步：一键配置（5分钟）

Android Studio 安装完成后，终端运行：

```bash
chmod +x ~/.openclaw/workspace/card_realm/setup-flutter-env.sh && ~/.openclaw/workspace/card_realm/setup-flutter-env.sh
```

这会自动：
- 配置 Xcode 命令行工具
- 配置 Android SDK 路径
- 接受 Android 协议
- 检查 Flutter 环境

---

## 第四步：构建卡灵战境

```bash
cd ~/.openclaw/workspace/card_realm
flutter pub get
flutter build web        # 先测试 web 版本
flutter build apk        # Android APK
flutter build ios        # iOS（需要 Xcode）
```

---

## 快速验证（安装前可先运行）

```bash
# 检查当前环境
flutter doctor
```

---

## 成本汇总

| 项目 | 费用 | 链接 |
|------|------|------|
| Android Studio | **免费** | android.com/studio |
| Xcode | **免费**（Mac App Store）| App Store 搜索 Xcode |
| Flutter | **免费**（已有）| — |

**总计：0 元**
