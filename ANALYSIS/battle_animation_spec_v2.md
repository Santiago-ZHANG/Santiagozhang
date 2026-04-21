# 战斗动画详细规格书 v2.0
> 对标：游戏王DL / 炉石传说 / 漫威SNAP / 影之诗 / 符文竞技场
> 生成时间：2026-04-15
> 目标上线：2026年4月底

---

## 一、动画时间基准表

| 场景 | 时长 | 帧率 | 曲线 |
|------|------|------|------|
| 卡牌出场（部署） | 500ms | 60fps | ease-out |
| 攻击蓄力 | 200ms | 60fps | ease-in |
| 攻击突进 | 250ms | 60fps | ease-out |
| 命中反馈 | 150ms | 60fps | linear |
| 伤害飘字 | 600ms | 60fps | ease-out |
| 护盾破碎 | 350ms | 60fps | 自定义 |
| 暴击特写 | 800ms | 60fps | 自定义 |
| 治疗特效 | 400ms | 60fps | ease-out |
| 胜负结算 | 2000ms | 60fps | 自定义 |
| 召唤演出（SSR） | 1200ms | 60fps | 自定义 |
| 召唤演出（UR） | 1600ms | 60fps | 自定义 |
| 全力一击蓄力 | 600ms | 60fps | 自定义 |
| 全力一击释放 | 400ms | 60fps | 自定义 |

---

## 二、单位状态机与动画映射

```
UnitState:
  idle          → 呼吸待机动画（循环）
  charging      → 蓄力动画（攻击前）
  attacking     → 突进动画（攻击移动）
  hit           → 受击抖动动画
  shielded      → 护盾旋转动画
  shieldBreaking → 护盾破碎动画
  critical      → 暴击特写（时间冻结）
  healing       → 治疗上升动画
  dying         → 死亡消散动画
  victory       → 胜利待机动画
  defeated      → 失败倒地动画
```

### 2.1 呼吸待机动画（idle）

```
规格：
- 卡牌轻微上下浮动（translateY: ±3px）
- 频率：1次/2s（30bpm）
- 元素光圈：缓慢旋转（20s/圈）
- 边框呼吸光：稀有度对应频率

伪代码（Flame）：
double breathOffset = sin(time * pi) * 3.0;
double glowIntensity = 0.5 + sin(time * pi * breathRate) * 0.5;
```

### 2.2 蓄力动画（charging）

```
规格：
- 单位放大至 1.1x（200ms）
- 亮度 +10%
- 脚下出现蓄力圈（扩散动画，200ms）
- 蓄力圈颜色 = 元素色
- 蓄力圈从透明→不透明，scale 0.5→1.5

蓄力圈样式：
- 圆形，半径 = 单位宽度 × 0.8
- 边框：2px，元素色
- 内部：径向渐变（元素色 0% → 透明 100%）
- 扩散：边框向外的虚线圆（dash animation）
```

### 2.3 突进动画（attacking）

```
规格：
- 单位沿线路方向前冲（距离 = 线路宽 × 0.3）
- 突进速度：先快后慢（ease-out）
- 攻击轨迹跟随（光线/刀光/箭矢）

攻击轨迹类型（按元素）：
| 元素  | 轨迹样式 | 颜色 | 特效 |
|-------|---------|------|------|
| fire  | 火焰射线 | 橙红 | 火焰粒子尾 |
| water | 水流冲击 | 蓝色 | 水珠飞溅 |
| wood  | 藤蔓缠绕 | 绿色 | 叶片飘落 |
| thunder | 雷电弧线 | 紫色 | 电弧闪烁 |
| light  | 光束 | 金色 | 光晕扩散 |
| dark  | 暗影射线 | 暗紫 | 烟雾扩散 |
| earth  | 岩石冲击 | 棕色 | 土块飞散 |
| neutral | 物理刀光 | 白色 | 无特效 |

突进中的单位：
- 运动模糊（motion blur effect，残影1-2帧）
- 高度不变（Y轴锁定）
- 攻击轨迹在单位前方
```

### 2.4 命中反馈（hit）

```
规格（目标单位）：
- 水平抖动（translateX: ±5px，3次，间隔50ms）
- 颜色闪白（100ms）
- 命中粒子爆发（元素色，15-20个）

命中粒子：
- 从命中点向外扩散
- 初始速度：200-400px/s
- 衰减：opacity × 0.95/帧
- 生命周期：400ms
- 大小：3-8px（随机）
- 形状：圆形
```

### 2.5 护盾破碎（shieldBreaking）

```
Phase 1 - 预警（100ms）
- 护盾光圈闪烁（3次，50ms/次）
- 颜色：护盾色 → 白色 → 护盾色
- 护盾值数字抖动

Phase 2 - 碎裂（150ms）
- 护盾光圈像素化崩解
- 碎片数量：12-16个多边形
- 碎片从内向外飘散
- 碎片旋转（random angular velocity）

Phase 3 - 消散（100ms）
- 碎片全部消失（opacity → 0）
- 屏幕轻微震动（magnitude: 2px）

护盾光圈样式：
- 圆角矩形，包裹单位
- 边框：2px，护盾色（元素色或固定蓝）
- 内部：护盾色填充，opacity 0.2
- 旋转：10s/圈，常驻
```

### 2.6 暴击特写（critical）

```
触发条件：伤害 ≥ 150% 基础伤害

Phase 1 - 时间冻结（200ms）
- tween 0→1（200ms）
- 背景变暗（brightness -30%，饱和度 -20%）
- 攻击者和目标区域外模糊（blur radius: 8px）
- 其他单位降低透明度至 0.6
- 出现慢速粒子（元素色，5-10个，飘动速度 50%）

Phase 2 - 聚焦（150ms）
- 攻击者和目标区域 zoom 1.0 → 1.5x
- 攻击者居中放大（scale 1.0 → 1.2x）
- "CRITICAL!" 文字从上方砸入
  - 颜色：金色（#FFD700）
  - 字号：40sp
  - 出现位置：攻击者上方
  - 动画：scale 0 → 1.2 → 1.0（spring）
  - 冲击波：从文字向外扩散（opacity 0.5 → 0）

Phase 3 - 爆发（250ms）
- 目标命中粒子加倍（3倍数量）
- 伤害数字特殊样式：
  - 颜色：金色
  - 字号：2.5x（普通伤害的2.5倍）
  - 带有红色拖尾（当 overkill 时）
  - "CRITICAL!" 标签显示在数字下方
- 屏幕震动强度 × 2（magnitude: 8px）
- 背景快速闪烁（2帧白色，opacity 0.1）

Phase 4 - 恢复（200ms）
- zoom 1.5 → 1.0（ease-out）
- 背景亮度恢复
- 模糊消除
- 正常战斗继续

总时长：800ms
```

### 2.7 治疗特效（healing）

```
规格：
- 单位周围出现绿色上升粒子
- 粒子数量：10-15个
- 粒子形状：圆形，颜色 #00FF88
- 粒子轨迹：从单位底部 → 顶部（300ms）
- 粒子在上升过程中逐渐变小+变淡
- 治疗数字飘字：绿色 "+XXX"，从单位位置向上飘（600ms）
- 单位边框短暂变为绿色（200ms）
```

### 2.8 死亡消散（dying）

```
规格：
- 单位颜色逐渐变灰（saturation -100%，200ms）
- 单位逐渐缩小（scale 1.0 → 0.8，200ms）
- 灰化过程中出现碎片飘散（5-8个，多边形，灰色）
- 碎片向外飘散 + 旋转 + 淡出
- 死亡音效播放
- 单位从战场移除
```

### 2.9 胜负结算（victory/defeat）

```
胜利（总时长 2000ms）：

Phase 1 - 画面定格（200ms）
- 战场暂停，所有单位停止
- 背景音乐切换至 victory_fanfare

Phase 2 - 胜负宣言（400ms）
- "VICTORY" 或 "DEFEAT" 文字从上方砸入
- 文字颜色：
  - 胜利：金色渐变（#FFD700 → #FFA500）
  - 失败：暗红色渐变（#8B0000 → #FF0000）
- 文字带有内发光效果
- 字号：60sp（VICTORY）/ 50sp（DEFEAT）
- 动画：scale 0 → 1.3 → 1.0（spring）

Phase 3 - 全屏效果（600ms）
- 胜利：全屏金色渐变从中心扩散（opacity 0 → 0.3）
- 失败：全屏暗红色渐变从边缘涌入（opacity 0 → 0.3）
- 粒子效果：
  - 胜利：金色星尘从上方飘落
  - 失败：暗红色碎片从上方飘落

Phase 4 - 统计面板（800ms）
- 面板从底部滑入
- 内容：
  ┌────────────────────────────┐
  │  战斗结算                   │
  │  ─────────────────          │
  │  胜者：张哥                 │
  │  回合数：5                 │
  │  伤害输出：2400             │
  │  治疗量：800               │
  │  ─────────────────          │
  │  +150 金币                  │
  │  +1  胜利次数               │
  └────────────────────────────┘
- 面板背景：毛玻璃效果（blur 10px）
- 面板圆角：16px

Phase 5 - 自动消失或点击（超时 3000ms 自动关闭）
```

---

## 三、元素特效粒子系统

### 3.1 粒子系统参数

```
BaseParticleConfig:
  maxParticles: 50
  emissionRate: 20/frame
  particleLifetime: 400-800ms
  initialVelocity: 200-400px/s
  gravity: 0 (or custom per element)
  friction: 0.98
  alphaFade: true
  sizeFade: true
```

### 3.2 元素对应粒子行为

```
fire（火）:
  - 粒子向上飘动（gravityY: -100）
  - 颜色：#FF4500 → #FFD700 → #FFFFFF
  - 形状：圆形 + 火焰拖尾
  - 粒子尺寸：4-10px
  - 生命周期：500-700ms

water（水）:
  - 粒子向下飘动（gravityY: +150）
  - 颜色：#00BFFF → #87CEEB → #FFFFFF
  - 形状：圆形（水珠）
  - 粒子尺寸：3-8px
  - 生命周期：400-600ms

wood（木）:
  - 粒子螺旋上升
  - 颜色：#228B22 → #90EE90
  - 形状：叶片形（简化多边形）
  - 粒子尺寸：5-12px
  - 生命周期：600-800ms

thunder（雷）:
  - 粒子闪烁移动（随机方向改变）
  - 颜色：#9400D3 → #EE82EE → #FFFFFF
  - 形状：闪电形（简化折线）
  - 粒子尺寸：3-6px
  - 生命周期：300-500ms

light（光）:
  - 粒子向外辐射
  - 颜色：#FFD700 → #FFFFFF
  - 形状：星形（4-6角）
  - 粒子尺寸：4-8px
  - 生命周期：400-600ms

dark（暗）:
  - 粒子缓慢下沉 + 扩散
  - 颜色：#4B0082 → #800080
  - 形状：烟雾形（圆形 + alpha渐变）
  - 粒子尺寸：6-15px
  - 生命周期：700-1000ms

earth（土）:
  - 粒子抛物线下落
  - 颜色：#8B4513 → #D2691E
  - 形状：不规则多边形（碎石）
  - 粒子尺寸：4-10px
  - 生命周期：500-700ms
```

---

## 四、伤害数字类型详细规格

### 4.1 数字样式表

```
DamageNumberType:

NORMAL（普通伤害）:
  - 颜色：#FFFFFF（白色）
  - 字号：28sp
  - 描边：1px #333333
  - 动画：Y轴上浮（-50px），透明度 1→0，600ms
  - 尾迹：无

CRITICAL（暴击伤害）:
  - 颜色：#FFD700（金色）
  - 字号：42sp（1.5x）
  - 描边：2px #FF8C00
  - 动画：Y轴上浮（-60px），透明度 1→0，700ms
  - 特效：数字周围有金色光芒扩散（100ms）
  - 标签：下方显示 "CRITICAL!" 小字

ELEMENTAL（元素克制伤害）:
  - 颜色：元素对应色
  - 字号：32sp
  - 描边：1px #FFFFFF
  - 动画：Y轴上浮（-50px）+ 轻微左右摆动，650ms
  - 特效：元素图标（16px）显示在数字旁

OVERKILL（overkill伤害）:
  - 颜色：#FF4444（亮红）
  - 字号：50sp（1.8x）
  - 描边：2px #FF0000
  - 动画：Y轴上浮（-70px）+ 数字有红色拖尾，800ms
  - 特效：数字在飘动过程中有红色残影

HEALING（治疗）:
  - 颜色：#00FF88（绿色）
  - 字号：28sp
  - 符号：数字前有 "+" 号
  - 动画：Y轴上浮（-40px），透明度 1→0，600ms

SHIELD（护盾）:
  - 颜色：#00BFFF（蓝色）
  - 字号：24sp
  - 符号：数字前有 "🛡️" 图标
  - 动画：Y轴上浮（-30px），透明度 1→0，500ms
```

### 4.2 数字出现位置

```
伤害数字出现位置 = 目标单位中心点 + 随机偏移（±10px X, ±5px Y）
多个数字同时出现时（连续攻击）：
- 第1个：标准位置
- 第2个：向右偏移 20px
- 第3个：向左偏移 20px
- 避免重叠

数字Z层级：
- 在所有单位之上
- 在UI元素之下
```

---

## 五、屏幕震动规格

### 5.1 震动触发条件

```
震动类型：

MICRO（微震）- 用于轻击、小伤害
  - magnitude: 2px
  - duration: 50ms
  - 方向：随机
  - 触发：普通命中（伤害 < HP的10%）

LIGHT（轻震）- 用于普通攻击
  - magnitude: 4px
  - duration: 80ms
  - 方向：随机
  - 触发：普通攻击命中

MEDIUM（中震）- 用于强力攻击、高伤害
  - magnitude: 6px
  - duration: 100ms
  - 方向：攻击方向
  - 触发：暴击、强力法术

HEAVY（重震）- 用于斩杀、爆发伤害
  - magnitude: 10px
  - duration: 150ms
  - 方向：攻击方向 + 垂直
  - 触发：overkill、护盾破碎

SCREEN_SHAKE（全面震动）- 用于特殊事件
  - magnitude: 15px
  - duration: 200ms
  - 方向：全方位
  - 触发：全力一击释放、SSR召唤完成
```

### 5.2 震动实现

```
Flutter实现：
void screenShake(double magnitude, Duration duration) {
  // 使用 Transform.translate 实现
  // 震动曲线：先强后弱（sin curve）
  // 震动频率：30Hz
}
```

---

## 六、Flame 动画组件清单

### 6.1 现有组件状态

```
已实现：
✅ AttackAnimationComponent    # 三段式攻击动画
✅ DamageNumberComponent      # 伤害数字（升级版：暴击/元素/overkill/治疗/护盾）
✅ ElementAttackRayComponent   # 元素攻击光线（7色）
✅ ParticleEffectComponent     # 粒子特效系统
✅ ScreenShakeComponent        # 屏幕震动
✅ ShieldEffectComponent       # 护盾特效
✅ HealthBarPulseComponent     # 低血量脉冲
✅ ManaCrystalAnimationComponent # 法力水晶动画
✅ CardBreathingComponent      # 卡牌呼吸待机
✅ VictoryDefeatAnimationComponent # 胜负结算动画
✅ SummonAnimationComponent    # SSR/UR召唤演出（SNAP风格）
✅ FullPowerStrikeComponent    # 全力一击视觉特效

待实现：
⬜ ShieldBreakEffectComponent  # 护盾破碎特效（已设计，待实现）
⬜ CriticalHitComponent         # 暴击特写动画（已设计，待实现）
⬜ Card360RotateComponent       # 卡牌360°旋转预览
⬜ SkillPreviewComponent        # 技能动画预览（卡牌详情页）
⬜ CardHoverEffectComponent     # 卡片悬停/长按效果
⬜ BattleLogSlideInComponent    # 战斗日志滑入动画
⬜ ButtonPressEffectComponent   # 按钮按压变形+波纹
⬜ LaneOccupationIndicatorComponent # 线路占领状态指示
⬜ LowHealthWarningComponent    # 低血量警告（独立于HealthBarPulse）
```

### 6.2 待实现组件设计

#### ShieldBreakEffectComponent

```
class ShieldBreakEffectComponent extends Component {
  // 输入：单位位置、护盾色
  // 效果：
  // 1. 护盾光圈闪烁3次（100ms）
  // 2. 像素化碎裂（12-16个多边形碎片向外飘散）
  // 3. 碎片旋转+淡出（150ms）
  // 4. 屏幕轻微震动（2px，50ms）
  // 总时长：350ms
}
```

#### CriticalHitComponent

```
class CriticalHitComponent extends Component {
  // 输入：攻击者、目标、伤害值
  // 效果：
  // 1. 时间冻结（背景变暗+模糊，200ms）
  // 2. 聚焦放大（zoom 1.5x，150ms）
  // 3. CRITICAL!文字砸入
  // 4. 爆发粒子（3倍数量）
  // 5. 屏幕震动（8px，250ms）
  // 6. 恢复（200ms）
  // 总时长：800ms
}
```

#### Card360RotateComponent

```
class Card360RotateComponent extends Component {
  // 输入：卡牌图像
  // 效果：
  // - Y轴旋转（俯仰角 0° → 180° → 0°，loop）
  // - 每转60°显示正面特征
  // - 可拖拽控制旋转角度
  // - 停止拖拽后继续自动旋转
}
```

---

## 七、动画性能优化

### 7.1 帧率保障

```
目标帧率：60fps
最低容忍帧率：30fps（降级模式）

降级策略（当帧率 < 45fps时）：
- 减少粒子数量（50%）
- 禁用背景模糊效果
- 简化阴影计算
- 禁用部分呼吸动画
```

### 7.2 内存优化

```
- 粒子对象池（预分配50个粒子对象）
- 动画完成后立即释放资源
- 禁止同屏超过200个粒子
- 纹理图集（Atlas）用于常驻动画
```

---

*本文档为战斗动画详细规格，与 ui_interaction_spec_v2.md 互补*
*建议：结合 ui_interaction_spec_v2.md 一起更新 SPEC.md*
