import '../models/card.dart';

/// 卡牌平衡校验器
/// 确保生成的卡牌符合稀有度属性上限，不破坏游戏平衡
class BalanceChecker {
  static const double _overAllocTolerance = 1.10; // 允许超出上限10%

  /// 校验单张卡牌是否平衡
  static BalanceResult checkCard(GameCard card) {
    final result = BalanceResult(card: card);

    // 1. 属性上限校验
    final maxPoints = GameCard.getMaxPoints(card.rarity);
    final totalPoints = card.stats.totalPoints;
    final overAlloc = totalPoints - maxPoints;

    if (overAlloc > (maxPoints * _overAllocTolerance - maxPoints)) {
      result.addViolation(
        ViolationType.overAllocated,
        '总属性 ${totalPoints} 超出上限 ${maxPoints} (+$overAlloc)',
      );
    } else if (overAlloc > 0) {
      result.addWarning(
        WarningType.slightOverAlloc,
        '总属性 ${totalPoints} 略超上限 ${maxPoints} (+$overAlloc)',
      );
    }

    // 2. 费用-属性比校验（高费卡必须有足够属性）
    final costEfficiency = _calcCostEfficiency(card);
    if (costEfficiency < 0.5) {
      result.addWarning(
        WarningType.lowCostEfficiency,
        '费用效率偏低: $costEfficiency (费用${card.stats.cost})',
      );
    }

    // 3. 词条积分校验
    int keywordCost = 0;
    for (var kw in card.keywords) {
      keywordCost += kw.points;
    }
    final maxKeywordCost = maxPoints ~/ 10;
    if (keywordCost > maxKeywordCost) {
      result.addViolation(
        ViolationType.tooManyKeywords,
        '词条积分 $keywordCost 超出合理上限 $maxKeywordCost',
      );
    }

    // 4. 技能积分校验
    int skillCost = 0;
    for (var skill in card.skills) {
      skillCost += skill.cost;
    }
    final maxSkillCost = maxPoints ~/ 8;
    if (skillCost > maxSkillCost) {
      result.addViolation(
        ViolationType.tooManySkills,
        '技能积分 $skillCost 超出合理上限 $maxSkillCost',
      );
    }

    // 5. HP合理性（不能为0或过小）
    if (card.stats.hp < card.stats.cost * 3) {
      result.addWarning(
        WarningType.unusuallyLowHp,
        'HP ${card.stats.hp} 相对于费用 ${card.stats.cost} 过低',
      );
    }

    // 6. 攻击力合理性
    if (card.stats.attack < card.stats.cost * 2) {
      result.addWarning(
        WarningType.unusuallyLowAttack,
        '攻击力 ${card.stats.attack} 相对于费用 ${card.stats.cost} 过低',
      );
    }

    // 7. 无词条无技能警告（高稀有度卡必须有特色）
    if (card.rarity.index >= 2 &&
        card.keywords.isEmpty &&
        card.skills.isEmpty) {
      result.addWarning(
        WarningType.noAbilities,
        'SR+卡牌无词条无技能，稀有度特色不足',
      );
    }

    return result;
  }

  /// 校验卡组整体平衡性
  static DeckBalanceResult checkDeck(List<GameCard> deck) {
    final result = DeckBalanceResult();

    if (deck.isEmpty) {
      result.addError('卡组为空');
      return result;
    }

    if (deck.length < 20) {
      result.addWarning(
        DeckWarningType.tooFewCards,
        '卡组仅 ${deck.length} 张，建议至少20张',
      );
    }

    // 费用分布校验
    final costDist = _calcCostDistribution(deck);
    result.costDistribution = costDist;

    // 检查高费卡过多（>30%费用7+的卡）
    final highCostRatio = costDist[7]! + costDist[8]! + costDist[9]! + costDist[10]!;
    if (highCostRatio > 0.3) {
      result.addWarning(
        DeckWarningType.tooManyHighCost,
        '高费卡(7+)占比 ${(highCostRatio * 100).round()}%，可能导致前期无力',
      );
    }

    // 检查费用曲线
    if (costDist[1]! + costDist[2]! < 0.15) {
      result.addWarning(
        DeckWarningType.tooFewLowCost,
        '低费卡(1-2费)占比不足，建议至少15%保证开局',
      );
    }

    // 稀有度分布
    final rarityCount = <CardRarity, int>{};
    for (var card in deck) {
      rarityCount[card.rarity] = (rarityCount[card.rarity] ?? 0) + 1;
    }
    result.rarityDistribution = rarityCount;

    // 检查卡组总属性（平均值）
    int totalPower = 0;
    for (var card in deck) {
      totalPower += card.stats.totalPoints;
    }
    result.averagePower = deck.isNotEmpty ? totalPower / deck.length : 0;

    return result;
  }

  /// 计算单卡费用效率 (属性总和 / 费用^1.5)
  static double _calcCostEfficiency(GameCard card) {
    if (card.stats.cost == 0) return 0;
    return card.stats.totalPoints / (card.stats.cost * card.stats.cost * 1.5);
  }

  /// 计算费用分布
  static Map<int, double> _calcCostDistribution(List<GameCard> deck) {
    final dist = <int, int>{};
    for (int i = 1; i <= 10; i++) dist[i] = 0;

    for (var card in deck) {
      final cost = card.stats.cost.clamp(1, 10);
      dist[cost] = dist[cost]! + 1;
    }

    return dist.map((k, v) => MapEntry(k, v / deck.length));
  }

  /// 获取平衡性评分 (0-100)
  static int getBalanceScore(GameCard card) {
    final result = checkCard(card);
    int score = 100;

    // 扣分项
    score -= result.violations.length * 20;
    score -= result.warnings.length * 5;

    return score.clamp(0, 100);
  }
}

/// 单卡校验结果
class BalanceResult {
  final GameCard card;
  final List<Violation> violations = [];
  final List<Warning> warnings = [];

  BalanceResult({required this.card});

  void addViolation(ViolationType type, String message) {
    violations.add(Violation(type, message));
  }

  void addWarning(WarningType type, String message) {
    warnings.add(Warning(type, message));
  }

  bool get isValid => violations.isEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
  int get score => BalanceChecker.getBalanceScore(card);
}

/// 平衡性违规类型
enum ViolationType {
  overAllocated,
  tooManyKeywords,
  tooManySkills,
}

/// 平衡性警告类型
enum WarningType {
  slightOverAlloc,
  lowCostEfficiency,
  unusuallyLowHp,
  unusuallyLowAttack,
  noAbilities,
}

/// 违规记录
class Violation {
  final ViolationType type;
  final String message;

  Violation(this.type, this.message);
}

/// 警告记录
class Warning {
  final WarningType type;
  final String message;

  Warning(this.type, this.message);
}

/// 卡组校验结果
class DeckBalanceResult {
  final List<String> errors = [];
  final List<DeckWarning> warnings = [];
  late Map<int, double> costDistribution;
  late Map<CardRarity, int> rarityDistribution;
  late double averagePower;

  void addError(String msg) => errors.add(msg);
  void addWarning(DeckWarningType type, String msg) {
    warnings.add(DeckWarning(type, msg));
  }

  bool get isValid => errors.isEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
}

/// 卡组警告类型
enum DeckWarningType {
  tooFewCards,
  tooManyHighCost,
  tooFewLowCost,
}

/// 卡组警告
class DeckWarning {
  final DeckWarningType type;
  final String message;

  DeckWarning(this.type, this.message);
}
