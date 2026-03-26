import 'dart:math';
import '../models/card.dart';

/// 图像特征数据类
class ImageFeatures {
  final String category; // 人物、动物、物品、食物、场景
  final double confidence; // 识别置信度
  final String? label; // 识别标签
  final Map<String, dynamic> extra; // 额外特征

  const ImageFeatures({
    required this.category,
    required this.confidence,
    this.label,
    this.extra = const {},
  });
}

/// AI 卡牌生成服务
/// 将识别内容转换为卡牌数据
/// 
/// 【稀有度-强度对照表】
/// N  (普通)  - 总属性 500,  基础词条1-2个, 基础技能
/// R  (稀有)  - 总属性 800,  基础词条2个,   基础技能
/// SR (超稀有) - 总属性 1200, 进阶词条2-3个, 进阶技能
/// SSR(典藏)  - 总属性 2000, 高级词条3个,   高级技能
/// UR (限定)  - 总属性 3000, 全词条3-4个,   究极技能
/// 
/// 【稀有度-可用机制对照表】
/// N:  基础词条 + 基础类型(unit/spell) + 基础技能
/// R:  基础词条 + 基础类型 + 基础技能
/// SR: 进阶词条(献祭/速攻/连锁/破坏等) + 进阶类型(equip/counter) + 进阶技能
/// SSR: 高级词条(除外/无效/墓效等) + 高级类型(ritual/continuous) + 高级技能
/// UR:  全部词条 + 全部类型 + 究极技能
class AICardGenerator {
  static final Random _random = Random();

  /// 从识别结果生成卡牌
  /// cardIndex: 牌在收藏中的序号，用于决定卡组归属（卡组1/2/3...）
  /// 稀有度由图像识别置信度 + 卡组难度加成共同决定
  static GameCard generateCard({
    required String name,
    required String imageUrl,
    String? sourceImage,
    required ImageFeatures features,
    int cardIndex = 0,
  }) {
    // 1. 判定稀有度（卡组越深，出现高稀有度概率越高）
    final rarity = _determineRarity(features, cardIndex);

    // 2. 计算属性上限
    final maxPoints = GameCard.getMaxPoints(rarity);
    final fixedRatio = GameCard.getFixedRatio(rarity);
    final fixedPoints = (maxPoints * fixedRatio).round();
    final freePoints = maxPoints - fixedPoints;

    // 3. 生成基础属性（受稀有度约束）
    final stats = _generateStats(features, fixedPoints, freePoints, rarity);

    // 4. 生成词条（由稀有度决定可用范围）
    final keywords = _generateKeywords(features, rarity);

    // 5. 生成技能（由稀有度决定技能池）
    final skills = _generateSkills(features, rarity);

    // 6. 确定卡牌类型（由稀有度决定可用类型）
    final type = _determineCardType(features, rarity);

    final card = GameCard(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      type: type,
      rarity: rarity,
      stats: stats,
      keywords: keywords,
      skills: skills,
      imageUrl: imageUrl,
      sourceImage: sourceImage,
      createdAt: DateTime.now(),
      isCustom: true,
    );

    return card;
  }

  // ============================================================
  // 稀有度判定
  // ============================================================

  /// 判定稀有度
  /// 卡组序号越深(cardIndex越大)，高稀有度概率越高
  static CardRarity _determineRarity(ImageFeatures features, int cardIndex) {
    // 基础分：由图像置信度决定
    double baseScore = features.confidence;

    // 类别加成
    switch (features.category) {
      case '人物':
        if (features.extra['姿态'] == '战斗') baseScore += 0.12;
        if (features.extra['体型'] == '强壮') baseScore += 0.08;
        break;
      case '动物':
        baseScore += 0.08;
        if (features.extra['稀有'] == true) baseScore += 0.2;
        break;
      case '手办':
        baseScore += 0.2;
        break;
      case '艺术品':
        baseScore += 0.15;
        break;
      case '场景':
        baseScore -= 0.05;
        break;
    }

    // 稀有标记加成
    if (features.extra['稀有'] == true) baseScore += 0.15;
    if (features.extra['限量'] == true) baseScore += 0.2;

    // 卡组深度加成：每30张（一个卡组）增加高稀有度概率
    // 卡组1(cardIndex 0-29):  偏N/R
    // 卡组2(cardIndex 30-59): 偏R/SR
    // 卡组3(cardIndex 60-89): 偏SR/SSR
    // 卡组4+(cardIndex 90+):  偏SSR/UR
    int deckLevel = cardIndex ~/ 30;
    double deckBonus = deckLevel * 0.08; // 每级+8%高稀有概率
    baseScore = (baseScore + deckBonus).clamp(0.0, 1.0);

    // 掷骰子
    final roll = _random.nextDouble();

    if (baseScore >= 0.92 && roll > 0.3) return CardRarity.ur;
    if (baseScore >= 0.82 && roll > 0.35) return CardRarity.ssr;
    if (baseScore >= 0.68 && roll > 0.40) return CardRarity.sr;
    if (baseScore >= 0.50 && roll > 0.45) return CardRarity.r;
    return CardRarity.n;
  }

  // ============================================================
  // 卡牌类型
  // ============================================================

  /// 根据稀有度获取可用类型
  static List<CardType> _availableTypes(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n:
      case CardRarity.r:
        return [CardType.unit, CardType.spell];
      case CardRarity.sr:
        return [CardType.unit, CardType.spell, CardType.equip, CardType.counter];
      case CardRarity.ssr:
        return [CardType.unit, CardType.spell, CardType.equip, CardType.ritual,
                CardType.counter, CardType.env, CardType.continuous];
      case CardRarity.ur:
        return CardType.values;
    }
  }

  /// 判定卡牌类型
  static CardType _determineCardType(ImageFeatures features, CardRarity rarity) {
    final available = _availableTypes(rarity);
    
    CardType base;
    switch (features.category) {
      case '人物':
      case '动物':
      case '手办':
        base = CardType.unit;
        break;
      case '食物':
      case '配件':
        base = CardType.spell;
        break;
      case '服饰':
      case '工具':
        base = CardType.equip;
        break;
      case '场景':
      case '建筑':
        base = CardType.env;
        break;
      default:
        base = CardType.unit;
    }

    if (available.contains(base)) return base;
    return available.first;
  }

  // ============================================================
  // 属性生成
  // ============================================================

  static CardStats _generateStats(
      ImageFeatures features, int fixedPoints, int freePoints, CardRarity rarity) {
    final category = features.category;
    final extra = features.extra;

    // 费用随稀有度变化：N=3, R=4, SR=5, SSR=6, UR=7 (±1)
    int costBase = switch (rarity) {
      CardRarity.n  => 3,
      CardRarity.r  => 4,
      CardRarity.sr => 5,
      CardRarity.ssr=> 6,
      CardRarity.ur => 7,
    };
    int cost = costBase + _random.nextInt(2);

    int hp = 0, attack = 0, defense = 0, speed = 0, effect = 0;

    switch (category) {
      case '人物':
        final posture = extra['姿态'] ?? '正常';
        final bodyType = extra['体型'] ?? '普通';

        if (bodyType == '强壮') {
          hp = (fixedPoints * 0.40).round();
          defense = (fixedPoints * 0.30).round();
          attack = (fixedPoints * 0.20).round();
        } else if (bodyType == '瘦小') {
          speed = (fixedPoints * 0.35).round();
          attack = (fixedPoints * 0.35).round();
          hp = (fixedPoints * 0.20).round();
        } else {
          hp = (fixedPoints * 0.30).round();
          attack = (fixedPoints * 0.25).round();
          defense = (fixedPoints * 0.25).round();
          speed = (fixedPoints * 0.20).round();
        }

        if (posture == '战斗') {
          attack = (attack * 1.2).round();
          speed = (speed * 1.1).round();
        }
        break;

      case '动物':
        speed = (fixedPoints * 0.40).round();
        attack = (fixedPoints * 0.30).round();
        hp = (fixedPoints * 0.30).round();
        break;

      case '物品':
        final itemType = extra['类型'] ?? '杂物';
        if (itemType == '武器') {
          attack = (fixedPoints * 0.50).round();
          speed = (fixedPoints * 0.30).round();
        } else if (itemType == '工具') {
          effect = (fixedPoints * 0.40).round();
          defense = (fixedPoints * 0.30).round();
        } else {
          defense = (fixedPoints * 0.40).round();
          hp = (fixedPoints * 0.40).round();
        }
        break;

      case '食物':
        effect = (fixedPoints * 0.50).round();
        hp = (fixedPoints * 0.30).round();
        break;

      case '场景':
        effect = (fixedPoints * 0.40).round();
        defense = (fixedPoints * 0.30).round();
        hp = (fixedPoints * 0.30).round();
        break;

      default:
        final base = fixedPoints ~/ 5;
        hp = base; attack = base; defense = base; speed = base;
        effect = fixedPoints - base * 4;
    }

    // 自由分配
    final freeEach = freePoints ~/ 5;
    return CardStats(
      cost: cost.clamp(1, 10),
      hp: hp + freeEach,
      attack: attack + freeEach,
      defense: defense + freeEach,
      speed: speed + freeEach,
      effect: effect + freePoints - freeEach * 5,
    );
  }

  // ============================================================
  // 词条生成
  // ============================================================

  static List<CardKeyword> _generateKeywords(
      ImageFeatures features, CardRarity rarity) {
    // 词条数量：N=1, R=2, SR=2-3, SSR=3, UR=3-4
    final maxCount = switch (rarity) {
      CardRarity.n   => 1,
      CardRarity.r   => 2,
      CardRarity.sr  => 2 + _random.nextInt(2), // 2-3
      CardRarity.ssr => 3,
      CardRarity.ur  => 3 + _random.nextInt(2), // 3-4
    };

    final available = _availableKeywords(rarity);
    final keywords = <CardKeyword>[];
    final shuffled = List<CardKeyword>.from(available)..shuffle();

    // 类别优先词条
    final categoryKw = _categoryKeywords(features.category);
    for (var kw in categoryKw) {
      if (keywords.length >= maxCount) break;
      if (available.any((k) => k.name == k.name)) {
        keywords.add(kw);
      }
    }

    // 补充通用词条
    for (var kw in shuffled) {
      if (keywords.length >= maxCount) break;
      if (!keywords.any((k) => k.name == kw.name)) {
        keywords.add(kw);
      }
    }

    return keywords;
  }

  /// 根据稀有度获取可用词条列表
  static List<CardKeyword> _availableKeywords(CardRarity rarity) {
    // 基础词条（所有稀有度可用）
    final basic = [
      const CardKeyword(name: '战斗', description: '擅长战斗', points: 10),
      const CardKeyword(name: '突进', description: '先手攻击，攻击优先度+1', points: 8),
      const CardKeyword(name: '暴击', description: '暴击率+20%', points: 10),
      const CardKeyword(name: '闪避', description: '回避率+15%', points: 10),
      const CardKeyword(name: '护盾', description: '受到伤害-15%', points: 8),
      const CardKeyword(name: '荆棘', description: '反弹近战伤害的25%', points: 12),
      const CardKeyword(name: '反击', description: '受到攻击时反击50%攻击力', points: 15),
      const CardKeyword(name: '领导', description: '队友攻击力+15%', points: 15),
      const CardKeyword(name: '迅捷', description: '速度+20%', points: 10),
      const CardKeyword(name: '恢复', description: '可恢复生命值', points: 12),
      const CardKeyword(name: '追击', description: '对生命值低的单位伤害+30%', points: 12),
      const CardKeyword(name: '守护', description: '防御力+40%', points: 12),
      const CardKeyword(name: '贯通', description: '超出防御力的伤害直接生效', points: 15),
      const CardKeyword(name: '强化', description: '攻击力+30%直到回合结束', points: 10),
      const CardKeyword(name: '弱化', description: '降低目标攻击力-20%', points: 10),
      const CardKeyword(name: '必杀', description: '攻击时伤害无法被减免', points: 18),
    ];

    // 进阶词条（SR+可用）
    final advanced = [
      const CardKeyword(name: '献祭', description: '召唤需要消耗1张友方卡', points: 20),
      const CardKeyword(name: '灵祭召唤', description: '必须用特定灵影卡作为祭品才能召唤', points: 25),
      const CardKeyword(name: '速攻', description: '可以在我方回合任意时刻召唤', points: 15),
      const CardKeyword(name: '召唤反应', description: '被召唤时触发一次效果', points: 18),
      const CardKeyword(name: '特殊召唤', description: '可以从手牌/墓地特殊召唤', points: 22),
      const CardKeyword(name: '入场', description: '入场时触发一次效果', points: 15),
      const CardKeyword(name: '离场', description: '离场时触发一次效果', points: 12),
      const CardKeyword(name: '遗言', description: '离场时触发一次效果', points: 18),
      const CardKeyword(name: '抽卡', description: '触发时抽1张卡', points: 12),
      const CardKeyword(name: '协作', description: '与特定类型卡牌配合时攻+20%', points: 12),
      const CardKeyword(name: '破坏', description: '可以破坏场上1张卡', points: 20),
      const CardKeyword(name: '封印', description: '封印目标1回合无法行动', points: 18),
      const CardKeyword(name: '吸收', description: '吸取目标30%属性值', points: 20),
      const CardKeyword(name: '连锁', description: '可以在对方行动时响应', points: 20),
      const CardKeyword(name: '永续', description: '效果持续在场时一直生效', points: 15),
      const CardKeyword(name: '贯穿', description: '防御力无法减免该伤害', points: 15),
    ];

    // 高级词条（SSR+可用）
    final elite = [
      const CardKeyword(name: '除外', description: '将1张卡从游戏中除外', points: 25),
      const CardKeyword(name: '无效', description: '使1个卡牌效果无效', points: 22),
      const CardKeyword(name: '墓效', description: '在墓地时仍可发动效果', points: 20),
      const CardKeyword(name: '苏生', description: '可以将自己或友方从墓地复苏', points: 25),
    ];

    switch (rarity) {
      case CardRarity.n:
      case CardRarity.r:
        return basic;
      case CardRarity.sr:
        return [...basic, ...advanced];
      case CardRarity.ssr:
      case CardRarity.ur:
        return [...basic, ...advanced, ...elite];
    }
  }

  /// 类别优先词条
  static List<CardKeyword> _categoryKeywords(String category) {
    return switch (category) {
      '人物' => [
          const CardKeyword(name: '战斗', description: '擅长战斗', points: 10),
          const CardKeyword(name: '领导', description: '队友攻击力+15%', points: 15),
        ],
      '动物' => [
          const CardKeyword(name: '迅捷', description: '速度+20%', points: 10),
          const CardKeyword(name: '追击', description: '对生命值低的单位伤害+30%', points: 12),
        ],
      '食物' => [
          const CardKeyword(name: '恢复', description: '可恢复生命值', points: 12),
        ],
      '物品' => [
          const CardKeyword(name: '耐久', description: '不易损坏', points: 8),
        ],
      _ => [],
    };
  }

  // ============================================================
  // 技能生成
  // ============================================================

  static List<CardSkill> _generateSkills(ImageFeatures features, CardRarity rarity) {
    final count = switch (rarity) {
      CardRarity.n   => 0,
      CardRarity.r   => 1,
      CardRarity.sr  => 1 + _random.nextInt(2), // 1-2
      CardRarity.ssr => 2,
      CardRarity.ur  => 2 + _random.nextInt(2),  // 2-3
    };

    if (count == 0) return [];

    final available = _availableSkills(rarity);
    available.shuffle();
    return available.take(count).toList();
  }

  static List<CardSkill> _availableSkills(CardRarity rarity) {
    final now = DateTime.now().millisecondsSinceEpoch;

    // 基础技能（全稀有度）
    final basic = [
      CardSkill(
        id: 'skill_$now',
        name: '全力一击',
        description: '对目标造成150%攻击力的伤害',
        cost: 30,
        effect: 'damage',
      ),
      CardSkill(
        id: 'skill_${now + 1}',
        name: '坚韧护盾',
        description: '获得临时护盾，抵消50点伤害',
        cost: 20,
        effect: 'shield',
      ),
      CardSkill(
        id: 'skill_${now + 2}',
        name: '能量补充',
        description: '恢复15点生命值',
        cost: 25,
        effect: 'heal',
      ),
      CardSkill(
        id: 'skill_${now + 3}',
        name: '抽卡',
        description: '额外抽1张卡',
        cost: 15,
        effect: 'draw',
      ),
    ];

    // 进阶技能（SR+）
    final advanced = [
      CardSkill(
        id: 'skill_${now + 10}',
        name: '毁灭打击',
        description: '破坏目标场上1张卡',
        cost: 50,
        effect: 'destroy',
      ),
      CardSkill(
        id: 'skill_${now + 11}',
        name: '力量汲取',
        description: '吸取目标30%属性值',
        cost: 45,
        effect: 'absorb',
      ),
      CardSkill(
        id: 'skill_${now + 12}',
        name: '封印术',
        description: '封印目标1回合无法攻击',
        cost: 35,
        effect: 'seal',
      ),
      CardSkill(
        id: 'skill_${now + 13}',
        name: '猛攻',
        description: '攻击力上升40%直到回合结束',
        cost: 30,
        effect: 'buff_atk',
      ),
      CardSkill(
        id: 'skill_${now + 14}',
        name: '固守',
        description: '防御力上升50%直到回合结束',
        cost: 30,
        effect: 'buff_def',
      ),
    ];

    // 高级技能（SSR+）
    final elite = [
      CardSkill(
        id: 'skill_${now + 20}',
        name: '虚空之力',
        description: '将1张卡从游戏中除外',
        cost: 60,
        effect: 'banish',
      ),
      CardSkill(
        id: 'skill_${now + 21}',
        name: '效果干涉',
        description: '使1个卡牌效果无效',
        cost: 55,
        effect: 'negate',
      ),
      CardSkill(
        id: 'skill_${now + 22}',
        name: '亡灵复苏',
        description: '将墓地中1张卡复苏',
        cost: 65,
        effect: 'revive',
      ),
      CardSkill(
        id: 'skill_${now + 23}',
        name: '范围破坏',
        description: '对所有敌方卡牌造成30点伤害',
        cost: 70,
        effect: 'aoe_damage',
      ),
    ];

    // 究极技能（UR专属）
    final ultimate = [
      CardSkill(
        id: 'skill_${now + 30}',
        name: '时空扭曲',
        description: '跳过对方下个回合',
        cost: 80,
        effect: 'skip_turn',
      ),
      CardSkill(
        id: 'skill_${now + 31}',
        name: '灵魂收割',
        description: '造成300点固定伤害，无视护盾和防御',
        cost: 85,
        effect: 'true_damage',
      ),
      CardSkill(
        id: 'skill_${now + 32}',
        name: '万灵之力',
        description: '抽2张卡并恢复20生命值',
        cost: 75,
        effect: 'draw_heal',
      ),
    ];

    switch (rarity) {
      case CardRarity.n:
        return [];
      case CardRarity.r:
        return basic;
      case CardRarity.sr:
        return [...basic, ...advanced];
      case CardRarity.ssr:
        return [...basic, ...advanced, ...elite];
      case CardRarity.ur:
        return [...basic, ...advanced, ...elite, ...ultimate];
    }
  }

  // ============================================================
  // 平衡校验
  // ============================================================

  /// 平衡校验：检查总积分是否超限
  static bool validateCardBalance(GameCard card) {
    final maxPoints = GameCard.getMaxPoints(card.rarity);
    final totalPoints = card.stats.totalPoints;

    if (totalPoints > maxPoints) return false;

    // 技能积分校验
    int skillCost = 0;
    for (var skill in card.skills) {
      skillCost += skill.cost;
    }

    // 词条积分校验
    int keywordCost = 0;
    for (var kw in card.keywords) {
      keywordCost += kw.points;
    }

    // 总积分不能超过上限的110%
    return totalPoints <= maxPoints * 1.1;
  }
}
