# DESIGN.md — 卡灵战境 (Card Realm) 设计规范

> 基于 VoltAgent/awesome-design-md concept，为卡灵战境制定的设计系统文档。
> AI coding agent 读取此文件后可生成风格一致的UI。

---

## 1. Concept & Vision

**卡灵战境**是一款AI+AR卡牌对战手游，核心体验是"万物成卡"的创造感与即时对战的策略感。

视觉定位：**暗黑奇幻 + 国风元素 + 霓虹点缀**
- 主基调：深邃星空紫黑 (#0a0a14 / #1a1a3a)
- 点缀色：皇家金 (#ffd700) + 灵魂紫 (#b8a0ff)
- 情绪：神秘、高级、战斗热血感
- 参考风格：炉石传说的精致感 + SNEP的快节奏 + 中国传统纹样

---

## 2. Design Language

### 2.1 Color Palette

```
背景主色:    #0a0a14  (深空黑紫)
背景次色:    #1a1a3a  (暗夜蓝紫)
卡片背景:    #12122a  (深紫蓝)
边框色:      #2a1a5a  (暗紫)
高亮强调:    #ffd700  (皇家金)
次级强调:    #b8a0ff  (灵魂紫)
危险/攻击:   #ff5050  (烈焰红)
治疗/生命:   #50c878  (翠绿)
法力/能量:   #ffc83c  (金黄)
文字主色:    #f0e8ff  (淡紫白)
文字次色:    #a89cc8  (灰紫)
文字弱色:    #6a5a8a  (暗灰紫)
```

### 2.2 Typography

```
主字体:    -apple-system, 'PingFang SC', 'Microsoft YaHei', sans-serif
标题:      700 weight, 颜色 #ffd700 或 #f0e8ff
正文:      400 weight, 颜色 #e0d8ff
辅助:      300 weight, 颜色 #a89cc8
字号体系:
  - 超大:  36px (主标题)
  - 大:    24px (卡片名)
  - 中:    16px (正文)
  - 小:    13px (辅助信息)
  - 极小:  11px (标签/统计)
```

### 2.3 Spacing System

```
基础单位: 4px
间距:    4 / 8 / 12 / 16 / 20 / 24 / 30 / 40px
卡片圆角: 16px (大卡片) / 12px (小卡片) / 8px (按钮)
按钮圆角: 12px
```

### 2.4 Motion Philosophy

```
标准过渡:   300ms ease
快速反馈:   150ms ease
悬停提升:   translateY(-4px) + box-shadow增强
点击反馈:   scale(0.97) + 短暂
卡牌出场:   fadeIn 400ms + translateY(20px)
伤害飘字:   向上飘动 + fadeOut, 800ms
暴击特效:   放大1.2x + 金色光晕 + 屏幕震动
```

---

## 3. Component Specifications

### 3.1 Card Component

```
容器:
  background: #12122a
  border: 1px solid #2a1a5a
  border-radius: 16px
  overflow: hidden

稀有度顶边 (4px):
  N:   #888 → #aaa (灰)
  R:   #4a90d9 → #7eb8ff (蓝)
  SR:  #9040ff → #c080ff (紫)
  SSR: #ff8030 → #ffc850 (金橙)
  UR:  #ff3080 → #ff80c0 (粉红)

卡片图片区:
  width: 100%
  aspect-ratio: 2/3 或 3/4
  object-fit: cover

悬停状态:
  transform: translateY(-6px)
  box-shadow: 0 10px 30px rgba(120,80,255,0.35)
  border-color: #6a4a9a
```

### 3.2 Button Styles

```
主按钮 (金色):
  background: linear-gradient(135deg, #d4a500, #ffd700)
  color: #0a0a14
  font-weight: 700
  padding: 12px 24px
  border-radius: 12px
  hover: brightness(1.1) + translateY(-2px)

次按钮 (紫色):
  background: linear-gradient(135deg, #3a2a6a, #5a4a8a)
  color: #f0e8ff
  padding: 10px 20px
  border-radius: 10px

危险按钮:
  background: rgba(255,50,50,0.2)
  border: 1px solid rgba(255,50,50,0.4)
  color: #ff5050
```

### 3.3 HUD Elements

```
法力水晶:
  宝石造型 (六边形或菱形)
  发光动画 (脉动glow)
  颜色: 蓝 #4a90d9 → 紫 #9040ff

生命值条:
  圆角条形
  绿 #50c878 → 红 (低于30%时渐变)
  低血量时脉冲动画

战斗力数字:
  龙珠风格绿色 #00ff00
  数字跳动动画
  发光glow效果
```

---

## 4. Page Layouts

### 4.1 游戏主页

```
顶部:    Logo + 金色标题 "卡灵战境"
中部:    4-6个主要功能入口 (圆形图标+文字)
        - 战斗 / 卡牌 / 卡组 / 商店 / 故事 / 成就
底部:    底部导航栏 (5图标)
背景:    星空渐变 + 漂浮粒子
```

### 4.2 战斗界面

```
三线路战场:
  左路 | 中路 | 右路
  各5张卡牌上限

底部:    手牌区 (最多12张，可横向滚动)
右下:    法力水晶 (宝石造型)
左上:    对方生命值
左下:    我方生命值
中上:    回合指示 + 计时器
```

### 4.3 卡牌详情

```
大图区:     3/4卡片立绘
属性面板:   ATK / HP / 费用 (三色stat)
技能描述:   紫色文字框
稀有度:     顶部渐变条
元素:       图标 + 名称
```

---

## 5. Animation Specifications

### 5.1 攻击动画 (三段式)

```
Phase 1 - 攻击 (0-200ms):
  攻击方卡牌前冲 20px
  元素光线从攻击方射向目标

Phase 2 - 命中 (200-400ms):
  目标卡牌抖动 (translateX ±5px)
  命中粒子爆发 (目标颜色)
  伤害数字飘出

Phase 3 - 结算 (400-800ms):
  伤害数字向上飘动 + fadeOut
  生命值条平滑减少
  死亡时卡牌化为粒子消失
```

### 5.2 召唤演出 (SSR/UR)

```
1. 能量聚集 (0-30%):
   光点从四周向中心聚集
   
2. 旋转蓄力 (30-70%):
   光点旋转并放大
   颜色渐变为SSR金/UR粉
   
3. 爆发闪光 (70-90%):
   全屏闪白光
   冲击波向外扩散
   
4. 冲击波 (90-100%):
   卡牌从光芒中显现
   落地时轻微震动
```

### 5.3 伤害数字类型

```
普通伤害:   白色数字，向右上飘
元素克制:   对应元素色，发光
暴击:      红色，大号，放大特效
治疗:      绿色，带"+"号
Overkill:  金色，最大号，粒子轨迹
护盾:      蓝色，带护盾图标
```

---

## 6. Use in AI Coding

When user asks you to build UI for Card Realm, read this file first, then generate Flutter/Dart code that matches these specifications.

Key rules:
- Always use the dark purple theme (#0a0a14 base)
- Gold (#ffd700) for primary actions and highlights
- Purple (#b8a0ff) for secondary elements
- Card corner radius: 16px minimum
- Animations: 300ms standard, 150ms for feedback
- Font: System fonts (PingFang SC / Microsoft YaHei)
