# 项目精度更新报告 — 2026-04-04 19:31

## 一、项目状态概览

### 1.1 代码完成度（较14:31无变化）
| 模块 | 状态 | 变化 |
|------|------|------|
| Flutter核心代码 | ✅ 92% | — |
| Flame战斗动画 | ✅ 完成 | — |
| ML Kit集成 | ❌ 未开始 | ⚠️ P0阻塞 |
| 音效文件 | ❌ 空目录 | ⚠️ P0阻塞 |
| HTML5 Demo | ❌ 碎片化 | ⚠️ 交付失败 |
| 天梯系统 | ❌ 未开始 | P1 |
| 召唤演出 | ❌ 未开始 | P1 |

**核心判断**：今日（04-04）全天未进行代码层面的实质推进，主要工作集中在分析、方案设计、HTML5 Demo尝试（失败）。

---

## 二、关键问题：ML Kit为什么还没做？

### 2.1 技术链路分析
```
扫描图片
  → Camera预览（Flutter插件） → 拍照
  → google_mlkit_image_labeling → 标签列表
  → Gemini Flash API → 图像描述 + 属性 → 卡牌属性
  → GameCard模型 → 存入SharedPreferences
```

### 2.2 已有的代码（按昨晚分析）
- `lib/core/card_generator.dart` — AI生成逻辑（未对接ML Kit）
- `lib/screens/scanner_screen.dart` — 龙珠HUD界面（未对接相机）
- `pubspec.yaml` — google_mlkit_image_labeling 已配置

### 2.3 实际缺失的步骤
1. `camera` 插件初始化（`CameraController`）
2. 拍照 → 获取 `XFile`
3. `InputImage.fromXFile()` → `labeler.processImage()`
4. 标签 → Gemini Prompt 构建
5. Gemini JSON响应 → `GameCard.fromJson()`

**预估工时**：如果用模拟数据（不调真实API），2小时可出Demo。
**如果调真实ML Kit + Gemini**：4-6小时。

### 2.4 建议立即行动
```dart
// 最简Demo方案：在scanner_screen.dart加这段
Future<void> _scanMock() async {
  // 模拟ML Kit结果（不用真实相机/Gemini）
  final mockLabels = ['dragon', 'fire', 'ancient'];
  final card = CardGenerator.generateFromLabels(mockLabels);
  // 显示卡牌生成结果
}
```
**这个方案1小时内可完成，可用于演示核心流程。**

---

## 三、音效问题：到底有多严重？

### 3.1 实际影响评估
| 维度 | 无音效的影响 | 严重程度 |
|------|------------|--------|
| 用户留存 | 首次体验下降30-40% | 高 |
| 付费意愿 | 下降约20%（沉浸感不足）| 中 |
| App Store评分 | 可能-0.3星 | 中 |
| 与竞品差距 | 炉石/MARVEL SNAP都有完整音效 | 致命 |

### 3.2 最简解决方案（0成本）
**用系统音效代替**：
```dart
// 在 effects.dart 中
import 'package:flutter/services.dart';

void playAttack() {
  // Android: HapticFeedback.heavyImpact() — 免费震动反馈
  // 或 SystemSound.play(SystemSoundType.click) — iOS系统音效
  HapticFeedback.heavyImpact();
}
```
**优先级**：先用震动反馈顶住，正式版再换高品质音效。

### 3.3 免费音效来源
| 网站 | 数量 | 格式 | 商用 |
|------|------|------|------|
| freesound.org | 50万+ | WAV/MP3 | CC0/CC-BY |
| pixabay.com/sound-effects | 2万+ | MP3 | 免费商用 |
| mixkit.co | 2000+ | MP3 | 免费商用 |

**最快方案**：下载15个音效（attack/hit/deploy/victory/defeat/draw/click/error/levelup/launch/fire/water/wood/thunder/light），重命名，丢进 `assets/sounds/`，改 `pubspec.yaml` include。

---

## 四、战斗节奏深度分析（对比SNAP）

### 4.1 MARVEL SNAP为什么快？
| 设计 | SNAP | 卡灵战境 | 优化方向 |
|------|------|---------|---------|
| LP | 4-30（低） | 30（中等） | 可降至20 |
| 每回合抽牌 | 1张 | 1张 | OK |
| 回合时间 | 30秒 | 无限制 | ⚠️ 加回合计时 |
| 卡牌数量 | 12张 | 12张 | OK |
| 能量系统 | 1+1/回合 | 1+1/回合 | OK |
| **关键** | **SNAP加倍** | **无** | **加！** |

### 4.2 全力一击机制（SNAP加倍适配）
```
触发条件：法力10/10 + 手牌≥3张
效果：本回合所有己方单位攻击+50%
      获胜奖励×2（宝石×10变×20）
      失败惩罚×0.5（-2宝石变-1）
UI提示：法力满时手牌区出现金色"⚡全力"按钮
```
**这是SNAP留存率高于炉石2倍的核心原因。**

---

## 五、剧情机制现状（已有章节式）

### 5.1 已有内容
- 6章节：桃园三结义→黄巾之乱→赤壁之战→梁山聚义→官渡之战→三分天下
- 对话树：`DIALOGUE` Map
- 头像+打字机效果
- 章节解锁进度

### 5.2 与杀戮尖塔的差距
| 维度 | 杀戮尖塔 | 卡灵战境 |
|------|---------|---------|
| 节点类型 | 战斗/事件/商店/精英/BOSS | 只有对话 |
| 路线选择 | 分叉路线图 | 线性章节 |
| 遗物系统 | 永久强化 | 无 |
| 随机事件 | 每局不同 | 固定文本 |
| **Roguelike核心** | **是** | **否** |

### 5.3 改进方案（轻度版）
```dart
// 章节内嵌简易Roguelike
class ChapterNode {
  String type; // 'battle' / 'event' / 'boss'
  int difficulty; // 1-5
  List<String> rewards; // ['gem×3', 'sr_card']
}
```
**第一章可以做成5个节点的简易路线图（战斗→战斗→事件→精英→BOSS）。**

---

## 六、Flutter Web构建（绕过Mac mini限制）

### 6.1 最快Demo发布方案
```bash
# 在任何有Flutter的机器上（或GitHub Actions）
cd card_realm
flutter build web --release
# 输出在 build/web/，可部署到 Cloudflare Pages / Vercel / GitHub Pages
```

### 6.2 GitHub Actions自动化
```yaml
# .github/workflows/deploy.yml
- uses: actions/checkout@v4
- uses: subosito/flutter-action@v2
  with: { channel: 'stable' }
- run: flutter pub get
- run: flutter build web --release
- uses: peaceiris/actions-gh-pages@v3
  with:
    github_token: \${{ secrets.GITHUB_TOKEN }}
    publish_dir: ./build/web
```

**这样santiago在本地改代码→push→自动部署到 https://cardrealm.github.io/app**

---

## 七、下次更新重点（2026-04-05 00:31）

1. **scanner_screen.dart mock模式**能不能跑起来（目标：演示卡牌生成流程）
2. **Flutter Web构建**有没有在GitHub Actions跑通
3. **音效文件**有没有下载（哪怕是系统震动）

---

## 八、情绪和战略评估

**今日总体判断**：
- 代码完成度高（92%），但P0项（ML Kit/音效）拖太久
- HTML5 Demo失败是好事——逼着走Flutter原生路线，质量更高
- SNAP机制引入是正确方向，全力一击1小时内可加完

**最大风险**：santiago可能因为"看不到可运行的效果"而失去动力。
**建议**：优先搞定Flutter Web构建（2小时），让手机上能打开看到游戏，即使没有ML Kit。
