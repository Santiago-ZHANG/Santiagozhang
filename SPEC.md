# 卡灵战境 (Kaling Battle) - 产品规格说明书

## 1. 项目概述

- **项目名称**: 卡灵战境 (CardRealm / Kaling Battle)
- **类型**: AI + 文物扫描 集换式卡牌对战手游
- **核心玩法**: 拍照文物/建筑 → AI 生成文物卡牌（年限决定强度）→ 3 线战场即时对战
- **游戏模式**: 每日单机挑战 + 局域网联机对战
- **目标平台**: iOS + Android (Flutter 跨平台)
- **游戏引擎**: Flutter + Flame (2D 游戏引擎)
- **最低设备**: iOS 12+ / Android 8.0+
- **🔴 上线目标日期**: 2026年4月15日（仅剩4天）

---

## 2. 核心功能规格

### 2.1 卡牌生成系统

#### 2.1.1 扫描入口
- **龙珠 Scouter 模式**: 绿色 HUD 界面，战斗力数字动画，扫描音效
- **通用识别模式**: 拍什么都行，自动识别主体类型

#### 2.1.2 卡牌稀有度与属性上限
| 稀有度 | 总属性上限 | 固定属性比 | 可自由分配 |
|--------|-----------|-----------|-----------|
| N | 500 | 80% | 20% |
| R | 800 | 70% | 30% |
| SR | 1200 | 65% | 35% |
| SSR | 2000 | 60% | 40% |
| UR | 3000 | 60% | 40% |

#### 2.1.3 卡牌类型
- **单位卡**: 可上场作战（人物/动物/手办）
- **法术卡**: 一次性效果（食物/配件）
- **装备卡**: 附属加成（服饰/工具）
- **环境卡**: 全场规则改变（场景/建筑）

#### 2.1.4 AI 生成规则
1. 识别主体 → 判定类别（人物/动物/物品/食物/场景）
2. 类别 + 置信度 → 判定稀有度
3. 稀有度 → 总属性上限 + 固定属性占比
4. 识别特征 → 分配固定基础属性
5. 随机词条生成（贴合主体特征）
6. 可自由分配积分 → 玩家自定义

### 2.2 对战系统

#### 2.2.1 战场规则
- **3 线路战场**: 左/中/右，每路最多 5 张单位卡
- **法力水晶**: 初始 1，每回合 +1，上限 10
- **胜利条件**: 占领 2 条线路 OR 对方生命归零 OR 对方牌库抽空

#### 2.2.2 回合流程
1. 抽牌阶段
2. 部署阶段（打出手牌）
3. 战斗阶段（单位按速度排序自动攻击）
4. 结算阶段（线路占领结算）
5. 回合结束

#### 2.2.3 战斗机制
- 同路攻防，防守方存在则攻击防守者，否则直接攻击玩家
- 护盾优先减伤
- 荆棘反伤、反击词条
- 战斗后清理死亡单位

### 2.3 商业化系统

#### 2.3.1 付费点
| 商品 | 价格 | 内容 |
|------|------|------|
| 小包 | ¥6 | 20 次制作次数 |
| 中包 | ¥30 | 120 次 + 稀有卡框 |
| 大包 | ¥68 | 300 次 + 技能槽解锁道具 |
| 月卡 | ¥25/月 | 每日 10 次 + 专属卡框 |
| 战令 | ¥45/期 | 4 周专属奖励 |

#### 2.3.2 零氪保障
- 新用户 50 次免费制作
- 每日任务 5-10 次
- 每周任务 30-50 次

---

## 3. 技术架构

### 3.1 技术栈
- **Flutter 3.x** + **Flame 1.x** (游戏引擎)
- **Dart 3.x**
- **Provider** (状态管理)
- **SharedPreferences** (本地持久化)
- **camera** (相机拍照)
- **image_picker** (相册选择)
- **google_mlkit_image_labeling** (设备端图像识别)
- **ARCore/ARKit** (AR 功能，future)
- **http** (网络请求)
- **firebase_core + firebase_analytics** (可选分析)

### 3.2 项目结构
```
lib/
├── main.dart                    # 应用入口
├── app.dart                     # MaterialApp 配置
├── models/
│   ├── card.dart               # 卡牌数据模型
│   ├── user.dart               # 用户数据模型
│   └── battle.dart             # 对战状态模型
├── core/
│   ├── battle_system.dart      # 对战核心逻辑
│   ├── ai_card_generator.dart  # AI 卡牌生成器
│   └── balance_checker.dart    # 平衡校验器
├── services/
│   ├── card_service.dart       # 卡牌 CRUD
│   ├── user_service.dart       # 用户数据
│   ├── battle_service.dart     # 对战服务
│   └── image_analysis_service.dart # 图像分析
├── providers/
│   ├── card_collection.dart    # 卡牌集合 Provider
│   ├── user_provider.dart      # 用户 Provider
│   └── battle_provider.dart    # 对战 Provider
├── screens/
│   ├── home_screen.dart        # 主页
│   ├── scanner_screen.dart     # 龙珠扫描仪
│   ├── create_card_screen.dart # 创建卡牌流程
│   ├── deck_screen.dart        # 卡组/收藏
│   ├── battle_screen.dart      # 对战界面
│   ├── card_detail_screen.dart # 卡牌详情
│   └── shop_screen.dart        # 商店
├── widgets/
│   ├── card_widget.dart        # 卡牌组件
│   ├── scouter_overlay.dart    # 龙珠 HUD 覆盖层
│   ├── battle_field.dart       # 战场组件
│   └── stat_bar.dart           # 属性条
├── theme/
│   └── app_theme.dart          # 主题配置
└── utils/
    ├── constants.dart          # 常量
    └── extensions.dart         # 扩展方法
```

### 3.3 状态管理架构
- **CardCollection**: 管理玩家所有卡牌，支持增删查
- **UserProvider**: 管理用户数据、金币、次数、段位
- **BattleProvider**: 管理对战状态、回合、战场

---

## 4. UI/UX 规格

### 4.1 主题色
- 主色: #6C63FF (紫色)
- 背景: #1A1A2E (深蓝黑)
- 强调: #00D9FF (青色/龙珠风格)
- 稀有度色: N灰/R绿/SR蓝/SSR紫/UR橙

### 4.2 龙珠 Scouter UI
- 绿色 #00FF41 扫描线动画
- 战斗力数字跳动效果
- 扫描完成"滴滴"音效
- 角落括号锁定框
- 扫描进度百分比显示

### 4.3 字体
- 标题: bold, letter-spacing 2
- 正文: regular
- 数字: monospace 风格

---

## 5. 插画资源管道

### 5.1 AI 插画生成流程
角色插画和场景背景通过 AI 生图工具生成：

**工具**: `image_generate` (MiniMax image-01) 或 EvoLink API

**角色插画规格**:
- 尺寸: 1:1 正方形 (1024x1024)
- 风格: Chinese historical illustration + modern epic portrait
- 格式: PNG (替代原有 SVG)

**场景背景规格**:
- 尺寸: 16:9 宽屏 (1024x576)
- 风格: Cinematic landscape, Chinese classical painting
- 格式: PNG

### 5.2 角色插画清单
| 角色 | 章节 | 稀有度 | 风格关键词 |
|------|------|--------|-----------|
| 刘备 | ch1_taoyuan | UR | emperor, dragon robes, Double-Edged Sword |
| 关羽 | ch1_taoyuan | UR | Green Dragon Blade, green gold armor |
| 张飞 | ch1_taoyuan | SR | Serpent Spear, battle armor, fierce |
| 曹操 | ch3_chibi | UR | warlord, dark red robes, sword |
| 诸葛亮 | ch3_chibi | UR | feather fan, Taoist robe, wisdom |
| 宋江 | ch4_liangshan | SR | scholar robes, mountain fortress |
| 武松 | ch4_liangshan | R | martial arts, tiger slayer |
| 林冲 | ch4_liangshan | SR | military officer, snow mist |

### 5.3 场景背景清单
| 场景 | 章节 | 风格 |
|------|------|------|
| 桃园 | ch1_taoyuan | Peach blossoms, oath ceremony, golden sunrise |
| 赤壁 | ch3_chibi | Naval warfare, fire and moonlight |
| 梁山 | ch4_liangshan | Mountain lake, fortress, sunset |
| 黄泥冈 | ch2_zhiqv | Night ambush, moonlit, torchlight |

### 5.4 资产目录结构
```
assets/
├── story/
│   ├── characters/          # 角色立绘 PNG (512x512)
│   │   ├── liubei.png
│   │   ├── guanyu.png
│   │   ├── zhangfei.png
│   │   ├── caocao.png
│   │   ├── zhugeliang.png
│   │   ├── songjiang.png
│   │   ├── wusong.png
│   │   └── linchong.png
│   ├── backgrounds/         # 场景背景 PNG (1024x576)
│   │   ├── taoyuan.png
│   │   ├── chibi.png
│   │   ├── liangshan.png
│   │   └── shengchen.png
│   └── character_data.json  # 角色元数据 + AI prompt
├── images/
├── fonts/
└── sounds/
```

---

## 6. 开发阶段

### Phase 1: MVP (当前) ✅ ~95%
- [x] 卡牌模型定义
- [x] AI 生成逻辑（模拟）
- [x] 对战系统核心（速度排序/暴击/护盾荆棘）
- [x] 相机扫描 UI
- [x] 主页/收藏/商店/对战界面
- [x] 6章节故事模式（剧情+对话UI）
- [x] 卡组构建+稀有度分级
- [x] AI 插画生成（MiniMax image-01）
- [x] CardCollection Provider
- [x] Flame 游戏引擎集成（2D动画 + 粒子特效）
- [x] Flame 战斗动画（屏幕震动/呼吸/突进/死亡/治疗/护盾特效）
- [x] 战斗UI增强（意图徽章/战斗日志/法力水晶动画/弹性结算）
- [x] BattleSoundManager 音效框架（flame_audio 已集成）
- [x] 成就系统（24个成就/4类/奖励追踪）
- [x] 新手引导系统（7步引导流程）
- [x] 对战记录（MatchRecord持久化/胜率统计/连胜追踪）
- [x] 卡牌详情强度评估（属性条/SSS评级）
- [x] **画面升级 v1**（稀有度渐变边框/元素氛围光/攻击光线轨迹/伤害数字优化）
- [x] **主页升级 v1**（渐变Logo/特征网格/制作按钮/成就入口）
- [x] **故事对话框升级**（角色头像圆/打字机效果）
- [x] **ML Kit 真实图像识别**（ImageAnalysisService 完整实现）✅
- [x] **SSR/UR召唤演出组件**（SummonAnimationComponent，SNAP风格4阶段）✅
- [x] **全力一击机制**（SNAP加倍适配：满法力+3牌=攻击+50%，胜双倍）✅
- [x] **全力一击视觉特效**（FullPowerStrikeBorder金色闪电边框 + 顶部指示条）✅
- [x] **全力一击按钮UI**（战斗界面底部按钮 + 顶部状态栏指示）✅
- [x] **SSR/UR召唤演出集成**（SummonAnimationComponent → Flame战场部署触发）✅
- [x] **程序化音效系统**（ProceduralSoundGenerator + BattleSoundManager降级）✅
- [x] **竞品动画分析报告**（游戏王/炉石/SNAP/影之诗/符文竞技场召唤+攻击+UI规格）✅

### Phase 2: 完善
- [x] 真实 ML Kit 图像识别 ✅（ImageAnalysisService完整实现）
- [ ] 音效文件资源（15个P0 .mp3，正式替代程序化fallback）⚠️ 建议替换
- [ ] AR 扫描模式 ← P1
- [ ] 天梯段位系统（青铜→大师，5级）← P1
- [x] SSR/UR召唤演出 ✅（SummonAnimationComponent已实现）
- [x] 全力一击机制（满法力+3牌=攻击+50%，胜双倍）✅ 全力一击+视觉特效
- [ ] 卡池扩充至200+（程序化生成N/R卡）← P1
- [ ] 剧情分支选择影响属性 ← P2
- [ ] 实名支付集成

### Phase 3: 商业化
- [ ] 广告联盟接入
- [ ] IAP 内购（支付宝/微信）
- [ ] 后端服务（匹配、排行）
- [ ] 数据分析埋点
