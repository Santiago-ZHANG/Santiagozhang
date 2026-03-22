/// 卡牌稀有度枚举
enum CardRarity {
  n,   // 普通 - 500点属性
  r,   // 稀有 - 800点属性
  sr,  // 超稀有 - 1200点属性
  ssr, // 典藏 - 2000点属性
  ur,  // 限定 - 3000点属性
}

/// 卡牌类型
enum CardType {
  unit,   // 单位卡 - 可上场作战
  spell,  // 法术卡 - 一次性效果
  equip,  // 装备卡 - 附属加成
  env,    // 环境卡 - 全场规则
}

/// 卡牌基础属性
class CardStats {
  final int cost;        // 费用
  final int hp;          // 生命值
  final int attack;      // 攻击力
  final int defense;     // 防御力
  final int speed;       // 速度
  final int effect;      // 效果强度

  const CardStats({
    required this.cost,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.speed,
    required this.effect,
  });

  /// 总属性点
  int get totalPoints => hp + attack + defense + speed + effect;

  Map<String, dynamic> toJson() => {
    'cost': cost,
    'hp': hp,
    'attack': attack,
    'defense': defense,
    'speed': speed,
    'effect': effect,
  };

  factory CardStats.fromJson(Map<String, dynamic> json) => CardStats(
    cost: json['cost'] ?? 0,
    hp: json['hp'] ?? 0,
    attack: json['attack'] ?? 0,
    defense: json['defense'] ?? 0,
    speed: json['speed'] ?? 0,
    effect: json['effect'] ?? 0,
  );
}

/// 卡牌技能
class CardSkill {
  final String id;
  final String name;
  final String description;
  final int cost;  // 技能积分消耗
  final String effect; // 效果类型

  const CardSkill({
    required this.id,
    required this.name,
    required this.description,
    required this.cost,
    required this.effect,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'cost': cost,
    'effect': effect,
  };

  factory CardSkill.fromJson(Map<String, dynamic> json) => CardSkill(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    description: json['description'] ?? '',
    cost: json['cost'] ?? 0,
    effect: json['effect'] ?? '',
  );
}

/// 卡牌词条
class CardKeyword {
  final String name;
  final String description;
  final int points; // 积分消耗

  const CardKeyword({
    required this.name,
    required this.description,
    required this.points,
  });
}

/// 游戏卡牌数据模型
class GameCard {
  final String id;
  final String name;           // 卡牌名称
  final CardType type;         // 卡牌类型
  final CardRarity rarity;     // 稀有度
  final CardStats stats;       // 基础属性
  final List<CardSkill> skills; // 技能列表
  final List<CardKeyword> keywords; // 词条
  final String imageUrl;       // 卡牌图片
  final String? sourceImage;   // 识别源图片
  final DateTime createdAt;    // 创建时间
  final bool isCustom;         // 是否自定义

  const GameCard({
    required this.id,
    required this.name,
    required this.type,
    required this.rarity,
    required this.stats,
    this.skills = const [],
    this.keywords = const [],
    required this.imageUrl,
    this.sourceImage,
    required this.createdAt,
    this.isCustom = true,
  });

  /// 稀有度对应的总属性上限
  static int getMaxPoints(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n: return 500;
      case CardRarity.r: return 800;
      case CardRarity.sr: return 1200;
      case CardRarity.ssr: return 2000;
      case CardRarity.ur: return 3000;
    }
  }

  /// 稀有度对应的固定属性占比
  static double getFixedRatio(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n: return 0.80;
      case CardRarity.r: return 0.70;
      case CardRarity.sr: return 0.65;
      case CardRarity.ssr: return 0.60;
      case CardRarity.ur: return 0.60;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.index,
    'rarity': rarity.index,
    'stats': stats.toJson(),
    'skills': skills.map((s) => s.toJson()).toList(),
    'keywords': keywords.map((k) => {'name': k.name, 'description': k.description, 'points': k.points}).toList(),
    'imageUrl': imageUrl,
    'sourceImage': sourceImage,
    'createdAt': createdAt.toIso8601String(),
    'isCustom': isCustom,
  };

  factory GameCard.fromJson(Map<String, dynamic> json) => GameCard(
    id: json['id'],
    name: json['name'],
    type: CardType.values[json['type']],
    rarity: CardRarity.values[json['rarity']],
    stats: CardStats.fromJson(json['stats']),
    skills: (json['skills'] as List?)?.map((s) => CardSkill.fromJson(s)).toList() ?? [],
    keywords: (json['keywords'] as List?)?.map((k) => CardKeyword(name: k['name'], description: k['description'], points: k['points'])).toList() ?? [],
    imageUrl: json['imageUrl'],
    sourceImage: json['sourceImage'],
    createdAt: DateTime.parse(json['createdAt']),
    isCustom: json['isCustom'] ?? true,
  );
}
