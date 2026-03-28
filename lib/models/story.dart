import '../models/card.dart';

/// 故事章节状态
enum ChapterStatus {
  locked,   // 未解锁
  available, // 可挑战
  cleared,   // 已通关
  current,   // 当前进行中
}

/// 章节关卡状态
enum StageStatus {
  locked,
  available,
  cleared,
  failed,
}

/// 章节模型
class StoryChapter {
  final String id;
  final String title;           // 章节标题
  final String subtitle;       // 章节副标题
  final String description;     // 章节描述
  final String backgroundImage; // 背景图
  final List<StoryStage> stages;
  final int requiredLevel;     // 最低等级要求
  final Map<CardRarity, int> clearRewards; // 通关奖励（稀有度->数量
  final int unlockCost;         // 解锁消耗（如果需要）
  final String storySource;     // 故事来源: "三国"/"水浒"/"西游"/"封神"/"原创"

  const StoryChapter({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.backgroundImage,
    required this.stages,
    required this.requiredLevel,
    this.clearRewards = const {},
    this.unlockCost = 0,
    this.storySource = '原创',
  });

  int get totalStages => stages.length;
  int get clearedCount => stages.where((s) => s.status == StageStatus.cleared).length;
  bool get isCompleted => clearedCount == totalStages;
  bool get isLocked => false; // 暂时全部解锁，后续接等级系统
}

/// 关卡模型
class StoryStage {
  final String id;
  final String chapterId;
  final int stageNumber;        // 关卡编号 1-N
  final String title;           // 关卡名称
  final String description;     // 关卡描述
  final String storyText;       // 故事文本（战斗前/中/后）
  final List<StageEnemy> enemies; // 敌方配置
  final StageRewards rewards;    // 通关奖励
  final StageRules rules;       // 特殊规则
  final int recommendedPower;   // 推荐战力
  StageStatus status;

  StoryStage({
    required this.id,
    required this.chapterId,
    required this.stageNumber,
    required this.title,
    required this.description,
    required this.storyText,
    required this.enemies,
    required this.rewards,
    required this.rules,
    this.recommendedPower = 0,
    this.status = StageStatus.locked,
  });

  StoryStage copyWith({StageStatus? status}) {
    return StoryStage(
      id: id,
      chapterId: chapterId,
      stageNumber: stageNumber,
      title: title,
      description: description,
      storyText: storyText,
      enemies: enemies,
      rewards: rewards,
      rules: rules,
      recommendedPower: recommendedPower,
      status: status ?? this.status,
    );
  }
}

/// 敌方配置
class StageEnemy {
  final String name;           // 敌方名称
  final String title;          // 称号
  final CardType cardType;     // 敌方主要卡牌类型
  final CardRarity rarity;     // 敌方卡牌稀有度
  final int hp;
  final int attack;
  final int defense;
  final int speed;
  final int cost;              // 出战费用
  final List<String> keywords; // 关键词条
  final int deckSize;          // 牌组数量
  final String bossSkill;       // Boss特殊技能描述
  final String difficulty;      // easy/normal/hard/boss

  const StageEnemy({
    required this.name,
    required this.title,
    required this.cardType,
    required this.rarity,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.speed,
    required this.cost,
    this.keywords = const [],
    this.deckSize = 20,
    this.bossSkill = '',
    this.difficulty = 'normal',
  });

  /// 根据稀有度获取战力
  static int calcPower(CardRarity rarity, int hp, int attack, int defense) {
    return (hp + attack * 2 + defense * 1.5).round();
  }

  int get power => calcPower(rarity, hp, attack, defense);
}

/// 关卡奖励
class StageRewards {
  final int coins;             // 金币
  final int exp;              // 经验
  final int cardCredits;       // 制作次数
  final List<CardRarity>? guaranteedRarity; // 保底稀有度
  final String? storyItem;     // 剧情道具

  const StageRewards({
    this.coins = 0,
    this.exp = 0,
    this.cardCredits = 0,
    this.guaranteedRarity,
    this.storyItem,
  });
}

/// 关卡特殊规则
class StageRules {
  final bool noShield;         // 无护盾规则
  final bool doubleDamage;    // 双倍伤害
  final bool limitedDeck;      // 限制牌组
  final int maxDeckSize;       // 最大牌组
  final bool noHealing;        // 禁止治疗
  final String? forcedCardType; // 强制卡牌类型
  final String? extraCondition; // 额外胜利条件描述

  const StageRules({
    this.noShield = false,
    this.doubleDamage = false,
    this.limitedDeck = false,
    this.maxDeckSize = 30,
    this.noHealing = false,
    this.forcedCardType,
    this.extraCondition,
  });
}
