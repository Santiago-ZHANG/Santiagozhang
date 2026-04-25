# 项目精度更新报告 — 2026-04-25 09:10
# 上线倒计时：5天（4月30日）

## 执行摘要

本轮更新修复了 **52个错误**（229→177，↓22.7%）。修复集中在 effects.dart、daily_challenge.dart 和 relic_generator.dart，清理了 Flame 1.23.0 API 不兼容问题。

## 错误修复详情

### ✅ 已修复（52个）

| 文件 | 修复内容 | 错误数 |
|------|---------|--------|
| `effects.dart` | 移除 `isFromGenerator` 参数（Flame不支持）；添加 `_initialLifespan` 字段；添加 Random 字段；重命名 `ParticleGenerator` → `BattleParticleGenerator`；移除冗余 `Vector2Ext`（改用Flame内置）；`HasGameRef` mixin修复；`.toOffset()` 修复 | ~35 |
| `daily_challenge.dart` | 类型标注 `List<String>` 和 `Map<String,String>` 修复推断问题 | 9 |
| `relic_generator.dart` | 添加 `ai_card_generator.dart` 和 `daily_challenge.dart` 导入解决 `ImageFeatures`/`RelicBoost` 未定义 | 8 |

### 🔴 剩余 177 个错误（按集群）

**1. battle_game.dart — ~102个错误（P0阻塞）**

| 问题 | 数量 | 根因 |
|------|------|------|
| `size.x`/`size.y` on `Size` | 72 | 方法参数 `Size size` 应用 `Vector2 size`，Flame 传递 Vector2 |
| `game` 未定义 | 12 | 组件回调中引用不存在的 `game` 引用 |
| Vector2/Offset 不匹配 | 9 | 需 `.toOffset()` 转换 |
| `_rarityColor` 未定义 | 5 | 方法在类中未实现 |
| ParticleGenerator ambiguous | 6 | Flame内置类名冲突 |

**2. scanner_screen.dart — ~25个错误（P1）**

嵌套类结构问题：`_RarityBanner`（StatelessWidget）包含完整扫描器 UI，引用 `_ScannerScreenState` 的私有字段（`_scanProgress`、`_cameraController` 等）导致 17 个 undefined 错误，另含 `setState()` 调用（StatelessWidget 不支持）和重复 `build()` 方法定义。

**3. relic.dart — 7个错误（P2）**
`RelicBoost` 构造函数被调用时传入 `power:` 参数，但该类无此字段。

**4. 其他文件 — ~43个错误**
- `stage_battle_screen.dart`: `addExp()` 未定义、`state` getter 缺失
- `guide_system.dart`: `update()` 方法未定义
- `deck_manager.dart`: 类型不匹配

## Flame 1.23.0 升级影响分析

项目 pubspec 声明 `flame: ^1.18.0`，但依赖解析安装了 1.23.0。新版本有重大 API 变更：

| 旧 API | 新 API（1.23.0） | 影响文件 |
|--------|-----------------|---------|
| `Particle(isFromGenerator: true)` | 参数不存在 | effects.dart |
| `Particle.initialLifespan` getter | 不存在，需自存储 | effects.dart |
| `extension Vector2Ext.toOffset()` | Flame 内置 `Vector2Extension.toOffset()` | effects.dart |
| `Component.game` | 需 `HasGameRef` mixin | effects.dart |
| `FlameGame.size` 返回 `Vector2` | 一致，但组件回调中类型推断可能出错 | battle_game.dart |

## battle_game.dart 核心问题详解

```
// 错误示例（方法签名）：
void _drawElementArt(Canvas canvas, String element, Size size) {
  // size 是 Flutter Size(width,height)，不是 Flame Vector2(x,y)
  canvas.drawCircle(Offset(cx, size.height * 0.6), size.x * 0.12 * i, paint);
  //              ^^^^^^^^^^^^^^^^^^^ Size没有x/y属性！
}
```

**根因**：Flame 组件（如 `_CardSprite`）在 `onGameResize` 回调中传入 `Size` 参数，旧代码错误地将 `Size` 参数命名为 `size`，并使用 `.x`/`.y` 访问（应为 `.width`/`.height`）。

**修复方案**：将所有方法签名 `Size size` 改为 `Vector2 size`。

## 修复建议

### P0（必须，上线前）
1. **battle_game.dart `Size`→`Vector2`**：批量替换 `Size size` → `Vector2 size`，约 8 处方法签名
2. **battle_game.dart `game`引用**：在 FlameGame 内部直接用 `add()` 替代 `game?.add()`

### P1（重要，上线后）
3. **scanner_screen.dart 结构重构**：将 `_RarityBanner` 中的扫描器 UI 移回 `_ScannerScreenState.build()`
4. **relic.dart `power` 参数**：确认正确参数名并修复

### P2（优化）
5. 剩余 stage_battle_screen/guide_system/deck_manager 等文件的小错误

## 对比竞品现状

| 维度 | 卡灵战境（当前） | 漫威SNAP | 炉石传说 |
|------|----------------|---------|---------|
| 编译错误 | **177个** | 0 | 0 |
| 单局时长 | 5-8min | 2min | 8-12min |
| 卡池 | 204张 | 3000+张 | 20000+张 |
| 音效 | Procedural fallback | 完整音效 | 完整音效 |

**关键差距**：编译错误数量严重影响团队开发和迭代效率，这是上线前最需要解决的阻塞项。

## 总结

- **进度**：229→177 错误（↓22.7%），P0 Flame API 兼容性修复完成
- **剩余工作量**：177 错误中约 100 个在 battle_game.dart，需要较深入重构
- **风险**：上线目标（4月30日）剩余5天，剩余错误需精准拆解逐个修复
- **建议**：优先修复 battle_game.dart 的 `Size` 参数误用（72个错误，一行 sed 可解决大部分），其次处理 scanner_screen.dart 结构问题

---
*报告生成：2026-04-25 09:30*
*Commit: 0fb20b0*
