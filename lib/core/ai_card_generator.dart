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
class AICardGenerator {
  static final Random _random = Random();

  /// 从识别结果生成卡牌
  static GameCard generateCard({
    required String name,
    required String imageUrl,
    String? sourceImage,
    required ImageFeatures features,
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

    // 4. 生成词条
    final keywords = _generateKeywords(features, rarity);

    // 5. 生成技能
    final skills = _generateSkills(features, rarity);

    // 6. 确定卡牌类型
    final type = _determineCardType(features);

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
      ImageFeatures features, CardRarity rarity) {
    final category = features.category;
    final count = (rarity.index + 1).clamp(1, 4);
    final keywords = <CardKeyword>[];

    switch (category) {
      case '人物':
        keywords.addAll([
          const CardKeyword(name: '战斗', description: '擅长战斗', points: 10),
          if (_random.nextBool())
            const CardKeyword(
                name: '领导', description: '队友攻击+10%', points: 15),
        ]);
        break;
      case '动物':
        keywords.addAll([
          const CardKeyword(name: '迅捷', description: '速度+15%', points: 10),
          const CardKeyword(name: '野性', description: '攻击+10%', points: 12),
        ]);
        break;
      case '食物':
        keywords.addAll([
          const CardKeyword(
              name: '恢复', description: '可恢复生命值', points: 15),
          const CardKeyword(
              name: '增益', description: '获得临时buff', points: 12),
        ]);
        break;
      case '物品':
        keywords.add(const CardKeyword(
            name: '耐久', description: '不易损坏', points: 8));
        break;
    }

    final common = [
      const CardKeyword(name: '突进', description: '先手攻击', points: 8),
      const CardKeyword(name: '护盾', description: '受到伤害-10%', points: 8),
      const CardKeyword(name: '暴击', description: '暴击率+15%', points: 10),
      const CardKeyword(name: '闪避', description: '回避率+10%', points: 10),
      const CardKeyword(name: '荆棘', description: '反弹近战伤害', points: 12),
      const CardKeyword(name: '反击', description: '受到攻击时反击', points: 15),
    ];

    for (var kw in common) {
      if (keywords.length >= count) break;
      if (!keywords.any((k) => k.name == kw.name)) {
        keywords.add(kw);
      }
    }

    return keywords.take(count).toList();
  }

  /// 生成技能
  static List<CardSkill> _generateSkills(
      ImageFeatures features, CardRarity rarity) {
    final category = features.category;
    final count = (rarity.index / 2).ceil().clamp(1, 3);
    final skills = <CardSkill>[];

    if (category == '人物') {
      skills.add(CardSkill(
        id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
        name: '全力一击',
        description: '对目标造成150%攻击力的伤害',
        cost: 30,
        effect: 'damage',
      ));

      if (count >= 2) {
        skills.add(CardSkill(
          id: 'skill_${DateTime.now().millisecondsSinceEpoch + 1}',
          name: '坚韧',
          description: '获得临时护盾，抵消50点伤害',
          cost: 20,
          effect: 'shield',
        ));
      }
    } else if (category == '动物') {
      skills.add(CardSkill(
        id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
        name: '猛扑',
        description: '快速攻击，造成120%伤害',
        cost: 25,
        effect: 'damage',
      ));
    } else if (category == '食物') {
      skills.add(CardSkill(
        id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
        name: '能量补充',
        description: '恢复友方单位20%最大生命值',
        cost: 40,
        effect: 'heal',
      ));
    }

    return skills;
  }

  /// 判定卡牌类型
  static CardType _determineCardType(ImageFeatures features) {
    switch (features.category) {
      case '人物':
      case '动物':
      case '手办':
        return CardType.unit;
      case '食物':
      case '配件':
        return CardType.spell;
      case '服饰':
      case '工具':
        return CardType.equip;
      case '场景':
      case '建筑':
        return CardType.env;
      default:
        return CardType.unit;
    }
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
