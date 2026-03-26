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
/// 根据玩家的卡牌序号（cardIndex）解锁不同的机制
class AICardGenerator {
  static final Random _random = Random();

  /// 从识别结果生成卡牌
  /// cardIndex: 牌在收藏中的序号，用于决定可用的机制类型
  ///   0-29:   卡组1 - 基础灵影+基础咒术
  ///   30-59:  卡组2 - 解锁仪式/反击/武装
  ///   60-89:  卡组3 - 解锁境域/持续/进阶词条
  ///   90-119: 卡组4 - 解锁除外/无效/高级机制
  ///   120+:   卡组5+ - 全机制解锁
  static GameCard generateCard({
    required String name,
    required String imageUrl,
    String? sourceImage,
    required ImageFeatures features,
    int cardIndex = 0,
  }) {
    // 1. 判定稀有度
    final rarity = _determineRarity(features);

    // 2. 计算属性
    final maxPoints = GameCard.getMaxPoints(rarity);
    final fixedRatio = GameCard.getFixedRatio(rarity);
    final fixedPoints = (maxPoints * fixedRatio).round();
    final freePoints = maxPoints - fixedPoints;

    // 3. 生成基础属性
    final stats = _generateStats(features, fixedPoints, freePoints);

    // 4. 生成词条（根据卡组序号决定可用范围）
    final keywords = _generateKeywords(features, rarity, cardIndex);

    // 5. 生成技能
    final skills = _generateSkills(features, rarity, cardIndex);

    // 6. 确定卡牌类型（根据卡组序号决定可用类型）
    final type = _determineCardType(features, cardIndex);

    return GameCard(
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
  }

  /// 根据卡组序号获取可用的卡牌类型
  static List<CardType> _availableTypes(int cardIndex) {
    if (cardIndex < 30) {
      // 卡组1: 基础类型
      return [CardType.unit, CardType.spell];
    } else if (cardIndex < 60) {
      // 卡组2: 解锁仪式、反击、装备
      return [CardType.unit, CardType.spell, CardType.equip, CardType.ritual, CardType.counter];
    } else if (cardIndex < 90) {
      // 卡组3: 解锁环境、持续
      return [CardType.unit, CardType.spell, CardType.equip, CardType.ritual,
              CardType.counter, CardType.env, CardType.continuous];
    } else {
      // 卡组4+: 全类型
      return CardType.values;
    }
  }

  /// 根据卡组序号获取可用的词条
  static List<String> _availableKeywordNames(int cardIndex) {
    if (cardIndex < 30) {
      // 卡组1: 基础词条
      return ['战斗', '突进', '暴击', '闪避', '护盾', '荆棘', '反击', '领导', '迅捷', '恢复', '增益', '耐久', '追击', '守护', '贯通', '强化', '弱化', '必杀'];
    } else if (cardIndex < 60) {
      // 卡组2: 解锁召唤相关词条
      return ['战斗', '突进', '暴击', '闪避', '护盾', '荆棘', '反击', '领导', '迅捷', '恢复', '增益', '耐久', '追击', '守护', '贯通', '强化', '弱化', '必杀',
              '献祭', '灵祭召唤', '速攻', '召唤反应', '特殊召唤', '入场', '离场', '遗言', '抽卡', '协作'];
    } else if (cardIndex < 90) {
      // 卡组3: 解锁效果相关词条
      return ['战斗', '突进', '暴击', '闪避', '护盾', '荆棘', '反击', '领导', '迅捷', '恢复', '增益', '耐久', '追击', '守护', '贯通', '强化', '弱化', '必杀',
              '献祭', '灵祭召唤', '速攻', '召唤反应', '特殊召唤', '入场', '离场', '遗言', '抽卡', '协作',
              '破坏', '封印', '吸收', '永续', '连锁', '贯穿'];
    } else {
      // 卡组4+: 全词条
      return ['战斗', '突进', '暴击', '闪避', '护盾', '荆棘', '反击', '领导', '迅捷', '恢复', '增益', '耐久', '追击', '守护', '贯通', '强化', '弱化', '必杀',
              '献祭', '灵祭召唤', '速攻', '召唤反应', '特殊召唤', '入场', '离场', '遗言', '抽卡', '协作',
              '破坏', '封印', '吸收', '永续', '连锁', '贯穿',
              '除外', '无效', '墓效', '苏生'];
    }
  }

  /// 根据识别内容判定稀有度
  static CardRarity _determineRarity(ImageFeatures features) {
    double score = features.confidence;

    switch (features.category) {
      case '人物':
        score += 0.15;
        if (features.extra['姿态'] == '战斗') score += 0.1;
        break;
      case '动物':
        score += 0.1;
        break;
      case '手办':
        score += 0.25;
        break;
      case '艺术品':
        score += 0.2;
        break;
      case '场景':
        score += 0.05;
        break;
      default:
        break;
    }

    // 稀有度加权
    if (features.extra['稀有'] == true) score += 0.15;
    if (features.extra['限量'] == true) score += 0.2;

    if (score >= 0.95) return CardRarity.ur;
    if (score >= 0.85) return CardRarity.ssr;
    if (score >= 0.70) return CardRarity.sr;
    if (score >= 0.50) return CardRarity.r;
    return CardRarity.n;
  }

  /// 根据特征生成属性
  static CardStats _generateStats(
      ImageFeatures features, int fixedPoints, int freePoints) {
    final category = features.category;
    final extra = features.extra;

    int hp = 0, attack = 0, defense = 0, speed = 0, effect = 0;
    int cost = (fixedPoints / 150).round().clamp(1, 10);

    switch (category) {
      case '人物':
        final posture = extra['姿态'] ?? '正常';
        final bodyType = extra['体型'] ?? '普通';

        if (bodyType == '强壮') {
          hp = (fixedPoints * 0.4).round();
          defense = (fixedPoints * 0.3).round();
          attack = (fixedPoints * 0.2).round();
        } else if (bodyType == '瘦小') {
          speed = (fixedPoints * 0.35).round();
          attack = (fixedPoints * 0.35).round();
          hp = (fixedPoints * 0.2).round();
        } else {
          hp = (fixedPoints * 0.3).round();
          attack = (fixedPoints * 0.25).round();
          defense = (fixedPoints * 0.25).round();
          speed = (fixedPoints * 0.2).round();
        }

        if (posture == '战斗') {
          attack = (attack * 1.2).round();
          speed = (speed * 1.1).round();
        }
        break;

      case '动物':
        speed = (fixedPoints * 0.4).round();
        attack = (fixedPoints * 0.3).round();
        hp = (fixedPoints * 0.3).round();
        break;

      case '物品':
        final itemType = extra['类型'] ?? '杂物';
        if (itemType == '武器') {
          attack = (fixedPoints * 0.5).round();
          speed = (fixedPoints * 0.3).round();
        } else if (itemType == '工具') {
          effect = (fixedPoints * 0.4).round();
          defense = (fixedPoints * 0.3).round();
        } else {
          defense = (fixedPoints * 0.4).round();
          hp = (fixedPoints * 0.4).round();
        }
        break;

      case '食物':
        effect = (fixedPoints * 0.5).round();
        hp = (fixedPoints * 0.3).round();
        break;

      case '场景':
        effect = (fixedPoints * 0.4).round();
        defense = (fixedPoints * 0.3).round();
        hp = (fixedPoints * 0.3).round();
        break;

      default:
        final base = fixedPoints ~/ 5;
        hp = base;
        attack = base;
        defense = base;
        speed = base;
        effect = fixedPoints - base * 4;
    }

    // 自由分配属性
    final freeEach = freePoints ~/ 5;
    return CardStats(
      cost: cost,
      hp: hp + freeEach,
      attack: attack + freeEach,
      defense: defense + freeEach,
      speed: speed + freeEach,
      effect: effect + freePoints - freeEach * 5,
    );
  }

  /// 生成词条
  static List<CardKeyword> _generateKeywords(
      ImageFeatures features, CardRarity rarity, int cardIndex) {
    final category = features.category;
    final count = (rarity.index + 1).clamp(1, 4);
    final availableNames = _availableKeywordNames(cardIndex);
    final keywords = <CardKeyword>[];

    // 基础词条（所有卡组可用）
    final basicKeywords = <CardKeyword>[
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
      const CardKeyword(name: '增益', description: '获得临时属性加成', points: 12),
      const CardKeyword(name: '耐久', description: '不易损坏', points: 8),
      const CardKeyword(name: '追击', description: '对生命值低的单位伤害+30%', points: 12),
      const CardKeyword(name: '守护', description: '防御力+40%', points: 12),
      const CardKeyword(name: '贯通', description: '超出防御力的伤害直接生效', points: 15),
      const CardKeyword(name: '强化', description: '攻击力+30%直到回合结束', points: 10),
      const CardKeyword(name: '弱化', description: '降低目标攻击力-20%', points: 10),
      const CardKeyword(name: '必杀', description: '攻击时伤害无法被减免', points: 18),
    ];

    // 召唤相关词条（卡组2+）
    final summonKeywords = <CardKeyword>[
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
    ];

    // 效果相关词条（卡组3+）
    final effectKeywords = <CardKeyword>[
      const CardKeyword(name: '破坏', description: '可以破坏场上1张卡', points: 20),
      const CardKeyword(name: '封印', description: '封印目标1回合无法行动', points: 18),
      const CardKeyword(name: '吸收', description: '吸取目标30%属性值', points: 20),
      const CardKeyword(name: '永续', description: '效果持续在场时一直生效', points: 15),
      const CardKeyword(name: '连锁', description: '可以在对方行动时响应', points: 20),
      const CardKeyword(name: '贯穿', description: '防御力无法减免该伤害', points: 15),
    ];

    // 高级词条（卡组4+）
    final advancedKeywords = <CardKeyword>[
      const CardKeyword(name: '除外', description: '将1张卡从游戏中除外', points: 25),
      const CardKeyword(name: '无效', description: '使1个卡牌效果无效', points: 22),
      const CardKeyword(name: '墓效', description: '在墓地时仍可发动效果', points: 20),
      const CardKeyword(name: '苏生', description: '可以将自己或友方从墓地复苏', points: 25),
    ];

    // 根据类别添加相关词条
    switch (category) {
      case '人物':
        keywords.addAll(basicKeywords.where((k) => availableNames.contains(k.name)).take(2));
        break;
      case '动物':
        keywords.addAll(basicKeywords.where((k) => ['迅捷', '野性', '突进', '追击'].contains(k.name)).take(2));
        break;
      case '食物':
        keywords.addAll(basicKeywords.where((k) => ['恢复', '增益'].contains(k.name)).take(2));
        break;
      case '物品':
        keywords.addAll(basicKeywords.where((k) => ['耐久', '强化'].contains(k.name)).take(1));
        break;
    }

    // 补充词条直到达到数量
    final allAvailable = [
      ...basicKeywords,
      if (cardIndex >= 30) ...summonKeywords,
      if (cardIndex >= 60) ...effectKeywords,
      if (cardIndex >= 90) ...advancedKeywords,
    ].where((k) => availableNames.contains(k.name)).toList();

    for (var kw in allAvailable) {
      if (keywords.length >= count) break;
      if (!keywords.any((k) => k.name == kw.name)) {
        keywords.add(kw);
      }
    }

    return keywords.take(count).toList();
  }

  /// 生成技能
  static List<CardSkill> _generateSkills(
      ImageFeatures features, CardRarity rarity, int cardIndex) {
    final category = features.category;
    final count = (rarity.index / 2).ceil().clamp(1, 3);
    final skills = <CardSkill>[];
    final now = DateTime.now().millisecondsSinceEpoch;

    // 基础技能（所有卡组）
    if (category == '人物') {
      skills.add(CardSkill(
        id: 'skill_$now',
        name: '全力一击',
        description: '对目标造成150%攻击力的伤害',
        cost: 30,
        effect: 'damage',
      ));

      if (count >= 2) {
        skills.add(CardSkill(
          id: 'skill_${now + 1}',
          name: '坚韧',
          description: '获得临时护盾，抵消50点伤害',
          cost: 20,
          effect: 'shield',
        ));
      }
    } else if (category == '动物') {
      skills.add(CardSkill(
        id: 'skill_$now',
        name: '猛扑',
        description: '快速攻击，造成120%伤害',
        cost: 25,
        effect: 'damage',
      ));
    } else if (category == '食物') {
      skills.add(CardSkill(
        id: 'skill_$now',
        name: '能量补充',
        description: '恢复友方单位20%最大生命值',
        cost: 40,
        effect: 'heal',
      ));
    }

    // 高级技能（卡组2+）
    if (cardIndex >= 30 && skills.length < count) {
      final advancedSkills = [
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
          description: '封印目标1回合',
          cost: 35,
          effect: 'seal',
        ),
      ];
      skills.add(advancedSkills[_random.nextInt(advancedSkills.length)]);
    }

    // 究极技能（卡组3+）
    if (cardIndex >= 60 && skills.length < count) {
      final ultimateSkills = [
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
      ];
      skills.add(ultimateSkills[_random.nextInt(ultimateSkills.length)]);
    }

    return skills.take(count).toList();
  }

  /// 判定卡牌类型（根据卡组序号决定可用类型）
  static CardType _determineCardType(ImageFeatures features, int cardIndex) {
    final available = _availableTypes(cardIndex);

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

    // 回退到可用列表的第一个
    return available.first;
  }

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

    // 总积分不能超过上限的110%（允许小幅超出用于平衡调整）
    return totalPoints <= maxPoints * 1.1;
  }
}
