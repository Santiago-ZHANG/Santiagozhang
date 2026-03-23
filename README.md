# 卡灵战境 (Kaling Battle)

AI + AR 集换式卡牌对战手游 —— 万物皆可成卡，实景对战。

## 核心玩法

1. **拍照生成卡牌** - 用相机扫描现实物体，AI 自动识别并生成专属对战卡牌
2. **龙珠 Scouter 风格** - 绿色 HUD 界面，战斗力数字跳动，沉浸式扫描体验
3. **3 线路即时对战** - 占领 2 条线路即可获胜，5-10 分钟一局

## 技术栈

- **Flutter 3.x** - 跨平台 iOS/Android
- **Provider** - 状态管理
- **Google ML Kit** - 设备端图像识别
- **SharedPreferences** - 本地持久化

## 项目结构

```
lib/
├── main.dart                 # 应用入口 + Provider 注册
├── app.dart                  # 主题配置
├── models/
│   ├── card.dart            # 卡牌/技能/词条模型
│   └── user.dart            # 用户数据模型
├── core/
│   ├── battle_system.dart    # 对战核心逻辑
│   └── ai_card_generator.dart # AI 卡牌生成
├── providers/
│   ├── card_collection.dart  # 卡牌收藏管理
│   ├── user_provider.dart    # 用户状态
│   └── battle_provider.dart  # 对战状态
├── screens/
│   ├── home_screen.dart      # 主页
│   ├── scanner_screen.dart   # 龙珠扫描仪
│   ├── battle_screen.dart    # 对战界面
│   ├── deck_screen.dart      # 卡牌收藏
│   ├── shop_screen.dart      # 商店
│   └── card_detail_screen.dart # 卡牌详情
├── services/
│   └── image_analysis_service.dart # 图像分析
└── widgets/
    └── card_widget.dart      # 卡牌 UI 组件

demo/
└── index.html                # 可视化原型演示
```

## 环境配置

### 方式一：自动配置（推荐）

安装完 Xcode 和 Android Studio 后，运行：
```bash
~/.openclaw/workspace/card_realm/setup-flutter-env.sh
```

### 方式二：手动配置

1. **安装 Xcode**（Mac App Store 免费）
2. **安装 Android Studio**（android.com/studio 免费）
3. 配置 Xcode：`sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer`
4. 接受协议：`flutter doctor --android-licenses`

## 开发命令

```bash
cd ~/.openclaw/workspace/card_realm

# 安装依赖
flutter pub get

# 运行开发版
flutter run

# 构建
flutter build web        # Web 版本
flutter build apk        # Android APK
flutter build ios        # iOS（需 Xcode）
```

## 卡牌系统

| 稀有度 | 总属性上限 | 固定属性比 | 自由分配 |
|--------|-----------|-----------|---------|
| N      | 500       | 80%       | 20%     |
| R      | 800       | 70%       | 30%     |
| SR     | 1200      | 65%       | 35%     |
| SSR    | 2000      | 60%       | 40%     |
| UR     | 3000      | 60%       | 40%     |

## 对战规则

- **3 线路战场**，每路最多 5 张单位卡
- **法力水晶**初始 1，每回合 +1，上限 10
- **胜利条件**：占领 2 条线路 OR 对方生命归零
- 单位按**速度**排序自动攻击

## 商业化

- 新用户赠送 50 次免费制作
- 商店：制作次数包 / 月卡 / 战令 / 外观
- **零氪友好**：每日/每周任务稳定产出免费次数
- **公平竞技**：付费不影响任何对战属性

## 版本

- v1.0.0 - MVP 完成，核心玩法闭环
