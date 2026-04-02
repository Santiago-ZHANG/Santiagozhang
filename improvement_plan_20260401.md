# 卡灵战境 · 项目精准优化方案
## 2026-04-01 15:00 · 第2次精度更新

---

## 一、当前项目状态

| 项目 | 状态 |
|------|------|
| Phase 1 MVP | 96%（基本完成） |
| 最近更新 | 2026-04-01 01:14 · c5877bb |
| 技术栈 | Flutter 3.x + Flame 1.18 + Provider |
| 文件数 | 54 Dart源文件 |
| 核心功能 | AI卡牌生成、对战系统、故事模式、成就 |

---

## 二、竞品横向对比

### 三大竞品核心优势

| 维度 | 游戏王DL | 炉石传说 | 漫威Snap | 卡灵战境 |
|------|---------|---------|---------|---------|
| **战斗模式** | 3线+额外格 | 单线+法力曲线 | 6位置+位置机制 | 3线路（已实现） |
| **单局时长** | 3-5分钟 | 8-15分钟 | 3分钟 | 可快可慢 |
| **剧情体验** | 动画+角色剧情 | 冒险模式+佣兵 | 无剧情 | 6章故事（需增强） |
| **收集深度** | 抽卡+技能训练 | 扩展包+冒险奖励 | 卡池锁定 | 万物生成（差异化） |
| **社交/竞技** | KC/队伍赛 | 天梯/竞技场 | 排名+季奖励 | 无（待开发） |
| **视觉表现** | 3D召唤动画 | 精美卡牌+粒子 | 扁平风格 | Flame动画（待完善） |
| **音效沉浸** | 全程日语配音 | 顶级BGM | 无配音 | 框架就绪（缺资源） |
| **商业化** | 技能+卡包月卡 | 扩展包+战令 | 卡池+季票 | 次数包+月卡+战令 |

### 卡灵战境核心差距
1. **无真实内容填充** — 卡牌是模拟数据，无真实卡池深度
2. **无ML Kit集成** — 核心差异化功能缺失
3. **无后端** — 无法联机、排行、好友
4. **音效/配音空白** — 沉浸感严重不足
5. **画面精细度** — vs 竞品3D动画仍有差距

### 卡灵战境独有优势（竞品没有）
1. **拍照即成卡** — 实物卡牌，差异化最强点
2. **文物/建筑扫描** — 文化属性，无直接竞品
3. **中国历史题材** — 文化壁垒，难以被海外抄

---

## 三、不足清单与改进方案

### 🔴 P0 — 核心功能缺失

#### 1. ML Kit 真实图像识别（最优先）
**现状**：使用模拟数据，无法真实扫描
**改进**：
```dart
// 使用 google_mlkit_image_labeling 设备端识别
// 已在pubspec.yaml中声明，未集成
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

Future<CardModel> scanObject(String imagePath) async {
  final InputImage input = InputImage.fromFilePath(imagePath);
  final ImageLabeler labeler = ImageLabeler(confidenceThreshold: 0.7);
  final labels = await labeler.processImage(input);
  
  // 根据标签判断稀有度和类型
  final rarity = _calcRarity(labels);
  final cardType = _detectCardType(labels);
  return AI.generateCard(labels, rarity, cardType);
}
```
**预计工时**：2-3天
**价值**：★★★★★（核心差异化）

---

#### 2. 音效资源填充
**现状**：flame_audio 框架已集成，但 WAV 文件缺失
**改进方案**：
- 使用 Sonniss GameAudioGDC 免费商用音效包
- 或 Freesound.org CC0 音效
- 重点填充：扫描音效、战斗打击、技能释放、胜利/失败音乐
**预计工时**：1-2天
**价值**：★★★★☆（沉浸感关键）

---

#### 3. 构建环境问题
**现状**：Mac mini 无 Xcode/Android SDK，无法本地构建
**改进方案**：
```yaml
# .github/workflows/flutter_build.yml
name: Flutter CI
on: [push, pull_request]
jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter build apk --release
      - run: flutter build ios --release --no-codesign
```
**预计工时**：1天
**价值**：★★★★☆（能否上线的前提）

---

### 🟠 P1 — 体验增强

#### 4. 战斗动画精细化（对标炉石）
**现状**：Flame基础动画已有，需精细化
**改进**：
- **卡牌出场**：从手牌飞入战场，带拖尾粒子
- **攻击动画**：卡牌突进→命中→弹回，带震屏
- **伤害数字**：弹出+上浮+消散，稀有度决定颜色大小
- **护盾/治疗**：光环扩散+数字飘字
- **击杀**：卡牌碎裂粒子+消失动画
- **胜利/失败**：全屏特效+背景音乐切换
**预计工时**：3-5天
**价值**：★★★★☆（玩家留存关键）

---

#### 5. 剧情机制增强（对标游戏王DL）
**现状**：6章节文字剧情 + 对话框，较简单
**改进**：
```
故事系统 v2:
├── 角色立绘 · 每章节3-5个角色头像
│   └── 已通过 MiniMax image-01 生成8角色PNG
├── 章节选择界面 · 章节封面+进度展示
│   └── 地图探索模式（点击解锁下一关）
├── 战斗嵌入 · 剧情中触发战斗（非独立场景）
│   └── Boss血条 + 技能演出
├── 语音旁白 · 关键台词日语/中文配音（后期）
│   └── 前期：文字转语音(TTS)方案
└── 结局动画 · 每章通关CG动画
```
**预计工时**：3-4天（界面+流程）
**价值**：★★★☆☆（文化差异化的核心）

---

#### 6. 卡牌稀有度池扩展
**现状**：12张测试卡牌，实际可用卡少
**改进**：
```dart
// 预置卡池扩展方案
static const int BASE_POOL_SIZE = 200;  // 目标卡池
static const int PER_CHAPTER_ADD = 30;   // 每章节新增

// N/R/SR/SSR/UR 分布比例（参考游戏王）
// N:40% R:30% SR:20% SSR:8% UR:2%
// 文物年限映射：
//   <100年 → N/R
//   100-500年 → R/SR
//   500-1000年 → SR/SSR
//   >1000年（文物）→ SSR/UR
```
**预计工时**：2天
**价值**：★★★☆☆（收集深度）

---

### 🟡 P2 — 商业化与后端

#### 7. Firebase 后端快速集成
**方案**：Firebase Firestore（无服务器，按量付费）
```dart
// 数据结构
users/{userId}
  - coins: int
  - cards: List<CardModel>
  - deck: List<cardId>
  - achievements: Map<String, bool>
  - matchHistory: List<MatchRecord>

leaderboard/{userId}
  - name: String
  - rank: int
  - winRate: double
```
**预计工时**：2-3天
**价值**：★★★☆☆（联机体验基础）

---

#### 8. 支付集成
**方案**：Flutter In App Purchase + 聚合支付（PAYJS/Stripe）
```dart
// 付费点
ShopItem(id:'small_pack', coins:0, name:'小包', price:6, count:20)
ShopItem(id:'medium_pack', coins:0, name:'中包', price:30, count:120)
ShopItem(id:'large_pack', coins:0, name:'大包', price:68, count:300)
ShopItem(id:'monthly', recurring:true, name:'月卡', price:25)
ShopItem(id:'battle_pass', name:'战令', price:45)
```
**预计工时**：2-3天
**价值**：★★★☆☆（商业闭环）

---

## 四、本次具体可执行任务（今日可做）

### Task 1: 音效填充
- [ ] 下载 Sonniss GDC 2024 免费音效包
- [ ] 提取相关音效 WAV 文件
- [ ] 放入 `assets/sounds/` 目录
- [ ] 更新 BattleSoundManager 引用路径

### Task 2: ML Kit 集成
- [ ] 在 `lib/services/image_analysis_service.dart` 实现真实识别
- [ ] 测试相机权限和 ML Kit 初始化
- [ ] 编写 `scanObject()` 方法

### Task 3: CI/CD 流水线
- [ ] 创建 `.github/workflows/` 目录
- [ ] 编写 `flutter_build.yml`
- [ ] Push 到 GitHub 测试构建

### Task 4: 卡牌池扩展
- [ ] 在 `lib/core/ai_card_generator.dart` 增加预置卡池
- [ ] 增加50张历史人物/文物卡牌数据
- [ ] 完善稀有度分布逻辑

---

## 五、量化改进目标

| 指标 | 当前 | 目标（2周内） |
|------|------|-------------|
| 完成度 | 96% | 99% |
| 卡牌数量 | 12张 | 200张+ |
| 音效数量 | 0个 | 20+个 |
| ML Kit | 未集成 | 已集成 |
| 构建状态 | 本地无法构建 | CI自动构建 |
| 联机功能 | 无 | Firebase基础 |

---

*报告生成：OpenClaw Agent · 2026-04-01 15:00 CST*
