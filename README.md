# 卡灵战境 (Kaling Battle)

**AI+AR 集换式卡牌对战手游**

## 🎮 游戏特色

- ⚔️ **AI 智能对战** — 3路战场，策略为王
- 🔍 **万物成卡** — 扫描真实物品，AI 生成专属卡牌
- ⚡ **全力一击** — SNAP加倍机制，惊险翻盘
- ✨ **顶级召唤演出** — SNAP风格能量聚集爆发特效
- 📖 **6章节剧情** — 桃园结义到赤壁之战

## 🛠️ 开发环境

- **Flutter SDK**: `~/Documents/trae_projects/longxia/flutter/`
- **Dart SDK**: 3.5.3+
- **目标平台**: Android（iOS需Mac+Xcode）

## 📦 构建 APK

```bash
# 安装依赖
flutter pub get

# Debug 构建
flutter build apk --debug

# Release 构建
flutter build apk --release
```

详细指南：参见 [BUILD_GUIDE.md](BUILD_GUIDE.md)

## 📁 项目结构

```
lib/
├── main.dart              # 入口
├── app.dart               # 主题配置
├── core/                  # 核心逻辑
│   ├── battle_system.dart # 对战引擎
│   ├── card_generator.dart # 卡牌生成
│   └── ai_card_generator.dart
├── game/                  # Flame 2D 引擎
│   ├── battle_game.dart  # 战场渲染
│   ├── effects.dart      # 战斗特效
│   └── procedural_sounds.dart # 程序化音效
├── providers/             # Provider 状态管理
├── screens/              # UI 界面
└── models/               # 数据模型

android/                   # Android 平台文件
assets/                    # 静态资源
```

## 🎨 技术栈

- Flutter 3.x + Provider
- Flame 2D 游戏引擎
- Google ML Kit 图像识别
- 7元素克制体系（N/R/SR/SSR/UR稀有度）

## 📊 完成度

**~95% MVP** | 目标：6个月内上线，月盈利 ¥2000+

## 📜 许可证

私有项目
