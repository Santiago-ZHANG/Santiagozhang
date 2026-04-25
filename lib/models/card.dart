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
  unit,     // 灵影卡 - 可上场作战（游戏王：怪兽）
  spell,    // 咒术卡 - 一次性效果（游戏王：魔法）
  equip,    // 武装卡 - 附属加成（游戏王：装备魔法）
  env,      // 境域卡 - 全场规则（游戏王：场地魔法）
  ritual,   // 仪式卡 - 需要仪式召唤（游戏王：仪式）
  counter,  // 反击卡 - 在特定时机发动（游戏王：反击陷阱）
  continuous, // 持续卡 - 持续存在生效（游戏王：永续效果）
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
  final int power; // 技能强度

  const CardSkill({
    required this.id,
    required this.name,
    required this.description,
    required this.cost,
    required this.effect,
    this.power = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'cost': cost,
    'effect': effect,
    'power': power,
  };

  factory CardSkill.fromJson(Map<String, dynamic> json) => CardSkill(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    description: json['description'] ?? '',
    cost: json['cost'] ?? 0,
    effect: json['effect'] ?? '',
  );
}

/// 卡牌词条 - 参考游戏王机制，但使用不同名称
class CardKeyword {
  final String name;
  final String description;
  final int points; // 积分消耗

  const CardKeyword({
    required this.name,
    required this.description,
    required this.points,
  });

  /// 预定义词条库
  static const List<CardKeyword> allKeywords = [
    // 基础战斗词条
    CardKeyword(name: '战斗', description: '擅长战斗', points: 10),
    CardKeyword(name: '突进', description: '先手攻击，攻击优先度+1', points: 8),
    CardKeyword(name: '追击', description: '对生命值低的单位伤害+30%', points: 12),
    CardKeyword(name: '暴击', description: '暴击率+20%', points: 10),
    CardKeyword(name: '闪避', description: '回避率+15%', points: 10),
    CardKeyword(name: '护盾', description: '受到伤害-15%', points: 8),
    CardKeyword(name: '荆棘', description: '反弹近战伤害的25%', points: 12),
    CardKeyword(name: '反击', description: '受到攻击时反击50%攻击力', points: 15),

    // 游戏王风格词条 - 召唤相关
    CardKeyword(name: '献祭', description: '召唤需要消耗1张友方卡', points: 20),
    CardKeyword(name: '灵祭召唤', description: '必须用特定灵影卡作为祭品才能召唤', points: 25),
    CardKeyword(name: '速攻', description: '可以在我方回合任意时刻召唤', points: 15),
    CardKeyword(name: '召唤反应', description: '被召唤时触发一次效果', points: 18),
    CardKeyword(name: '特殊召唤', description: '可以从手牌/墓地特殊召唤', points: 22),

    // 游戏王风格词条 - 效果相关
    CardKeyword(name: '破坏', description: '可以破坏场上1张卡', points: 20),
    CardKeyword(name: '除外', description: '将1张卡从游戏中除外', points: 25),
    CardKeyword(name: '无效', description: '使1个卡牌效果无效', points: 22),
    CardKeyword(name: '封印', description: '封印目标1回合无法行动', points: 18),
    CardKeyword(name: '吸收', description: '吸取目标30%属性值', points: 20),

    // 游戏王风格词条 - 攻防变化
    CardKeyword(name: '强化', description: '攻击力+30%直到回合结束', points: 10),
    CardKeyword(name: '弱化', description: '降低目标攻击力-20%', points: 10),
    CardKeyword(name: '守护', description: '防御力+40%', points: 12),
    CardKeyword(name: '贯通', description: '超出防御力的伤害直接生效', points: 15),

    // 游戏王风格词条 - 墓地/资源
    CardKeyword(name: '墓效', description: '在墓地时仍可发动效果', points: 20),
    CardKeyword(name: '苏生', description: '可以将自己或友方从墓地复苏', points: 25),
    CardKeyword(name: '遗言', description: '离场时触发一次效果', points: 18),
    CardKeyword(name: '抽卡', description: '触发时抽1张卡', points: 12),

    // 游戏王风格词条 - 连锁/时机
    CardKeyword(name: '连锁', description: '可以在对方行动时响应', points: 20),
    CardKeyword(name: '反击', description: '受到攻击时先制反击', points: 15),
    CardKeyword(name: '必杀', description: '攻击时伤害无法被减免', points: 18),
    CardKeyword(name: '贯穿', description: '防御力无法减免该伤害', points: 15),

    // 游戏王风格词条 - 持续/永续
    CardKeyword(name: '永续', description: '效果持续在场时一直生效', points: 15),
    CardKeyword(name: '入场', description: '入场时触发一次效果', points: 15),
    CardKeyword(name: '离场', description: '离场时触发一次效果', points: 12),

    // 游戏王风格词条 - 辅助
    CardKeyword(name: '领导', description: '队友攻击力+15%', points: 15),
    CardKeyword(name: '协作', description: '与特定类型卡牌配合时攻+20%', points: 12),
    CardKeyword(name: '迅捷', description: '速度+20%', points: 10),
    CardKeyword(name: '恢复', description: '可恢复生命值', points: 12),
    CardKeyword(name: '增益', description: '获得临时属性加成', points: 12),
    CardKeyword(name: '耐久', description: '不易损坏', points: 8),
  ];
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
  final String element;        // 元素属性: fire/water/wood/thunder/light/dark/earth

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
    this.element = 'fire',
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

  static int getMaxHp(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n: return 300;
      case CardRarity.r: return 500;
      case CardRarity.sr: return 800;
      case CardRarity.ssr: return 1200;
      case CardRarity.ur: return 1800;
    }
  }

  static int getMaxAttack(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n: return 100;
      case CardRarity.r: return 180;
      case CardRarity.sr: return 280;
      case CardRarity.ssr: return 450;
      case CardRarity.ur: return 650;
    }
  }

  static int getMaxDefense(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n: return 80;
      case CardRarity.r: return 140;
      case CardRarity.sr: return 220;
      case CardRarity.ssr: return 360;
      case CardRarity.ur: return 520;
    }
  }

  static int getMaxSpeed(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n: return 80;
      case CardRarity.r: return 140;
      case CardRarity.sr: return 220;
      case CardRarity.ssr: return 360;
      case CardRarity.ur: return 520;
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
