import '../models/card.dart';

/// 元素类型
enum Element { fire, water, wood, earth, thunder, light, dark }

extension ElementExtension on Element {
  String get name {
    switch (this) {
      case Element.fire: return '火';
      case Element.water: return '水';
      case Element.wood: return '木';
      case Element.earth: return '土';
      case Element.thunder: return '雷';
      case Element.light: return '光';
      case Element.dark: return '暗';
    }
  }

  String get emoji {
    switch (this) {
      case Element.fire: return '🔥';
      case Element.water: return '💧';
      case Element.wood: return '🌿';
      case Element.earth: return '⛰️';
      case Element.thunder: return '⚡';
      case Element.light: return '✨';
      case Element.dark: return '🌑';
    }
  }

  /// 元素克制关系
  double get advantageAgainst {
    switch (this) {
      case Element.fire: return 1.3; // 火克木（但实际克制表见下方）
      case Element.water: return 1.3;
      case Element.wood: return 1.3;
      case Element.earth: return 1.3;
      case Element.thunder: return 1.3;
      case Element.light: return 1.3;
      case Element.dark: return 1.3;
    }
  }

  /// 获取对目标的克制倍率
  static double getElementMultiplier(Element attacker, Element defender) {
    // 五行克制：火克金、金克木、木克土、土克水、水克火
    // 雷：克火/水，被土克
    // 光：克暗，互克
    // 暗：克光，互克
    
    if (attacker == Element.fire && defender == Element.wood) return 1.5;
    if (attacker == Element.wood && defender == Element.earth) return 1.5;
    if (attacker == Element.earth && defender == Element.thunder) return 1.5;
    if (attacker == Element.thunder && defender == Element.water) return 1.5;
    if (attacker == Element.water && defender == Element.fire) return 1.5;
    if (attacker == Element.light && defender == Element.dark) return 1.5;
    if (attacker == Element.dark && defender == Element.light) return 1.5;
    
    // 反向克制（被克）
    if (attacker == Element.wood && defender == Element.fire) return 0.67;
    if (attacker == Element.earth && defender == Element.wood) return 0.67;
    if (attacker == Element.thunder && defender == Element.earth) return 0.67;
    if (attacker == Element.water && defender == Element.thunder) return 0.67;
    if (attacker == Element.fire && defender == Element.water) return 0.67;
    if (attacker == Element.light && defender == Element.dark) return 0.67;
    if (attacker == Element.dark && defender == Element.light) return 0.67;
    
    return 1.0;
  }
}

/// 套装效果定义
class CardSet {
  final String id;
  final String name;
  final String description;
  final int requiredCount;
  final SetBonus effect;

  const CardSet({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredCount,
    required this.effect,
  });
}

/// 套装加成效果
class SetBonus {
  final String name;
  final String description;
  final Map<String, int> statBonus; // 各属性加成值
  final List<String> grantedKeywords; // 额外获得词条
  final double globalMultiplier; // 全局属性倍率

  const SetBonus({
    required this.name,
    required this.description,
    this.statBonus = const {},
    this.grantedKeywords = const [],
    this.globalMultiplier = 1.0,
  });
}

/// 卡组管理器
class DeckManager {
  static const int maxDeckSize = 30;
  static const int minDeckSize = 20;
  static const int maxCopyPerCard = 3; // 同名卡最多带3张

  /// 预定义卡组模板
  static final List<Map<String, dynamic>> deckTemplates = [
    {
      'id': 'fire_aggro',
      'name': '火焰速攻',
      'description': '以火属性为核心的速攻卡组，追求前中期压制',
      'icon': '🔥',
      'recommendedTypes': ['unit'],
      'strategy': 'aggro',
      'curve': [6, 6, 5, 4, 3, 2, 1, 0, 0, 0], // 每回合期望费用曲线
    },
    {
      'id': 'water_control',
      'name': '水系控制',
      'description': '以水属性为核心的控场卡组，后期发力',
      'icon': '💧',
      'recommendedTypes': ['spell', 'counter'],
      'strategy': 'control',
      'curve': [4, 5, 5, 5, 5, 4, 4, 3, 1, 0],
    },
    {
      'id': 'balanced_dragon',
      'name': '龙族龙拳',
      'description': '以龙族单位为核心的均衡卡组',
      'icon': '🐉',
      'recommendedTypes': ['unit', 'equip'],
      'strategy': 'midrange',
      'curve': [3, 5, 5, 5, 4, 3, 2, 2, 1, 0],
    },
    {
      'id': 'dark_revival',
      'name': '亡魂复苏',
      'description': '以墓地效果为核心的消耗卡组',
      'icon': '💀',
      'recommendedTypes': ['env', 'counter', 'ritual'],
      'strategy': 'control',
      'curve': [3, 4, 5, 5, 4, 4, 3, 2, 0, 0],
    },
    {
      'id': 'light_divine',
      'name': '神圣裁决',
      'description': '以光属性为核心的护盾卡组',
      'icon': '✨',
      'recommendedTypes': ['unit', 'equip'],
      'strategy': 'midrange',
      'curve': [4, 5, 5, 4, 4, 3, 3, 2, 0, 0],
    },
    {
      'id': 'earth_defense',
      'name': '不动如山',
      'description': '以土属性为核心的铁桶阵卡组',
      'icon': '⛰️',
      'recommendedTypes': ['unit', 'continuous'],
      'strategy': 'defense',
      'curve': [5, 5, 5, 4, 3, 3, 2, 2, 1, 0],
    },
    {
      'id': 'ritual_supreme',
      'name': '仪 式 至高',
      'description': '以仪式召唤为核心的高风险高回报卡组',
      'icon': '☯️',
      'recommendedTypes': ['ritual', 'spell'],
      'strategy': 'combo',
      'curve': [2, 3, 3, 4, 4, 4, 3, 2, 1, 0],
    },
    {
      'id': 'thunder_aggro',
      'name': '雷霆万钧',
      'description': '以雷属性为核心的爆发卡组',
      'icon': '⚡',
      'recommendedTypes': ['unit'],
      'strategy': 'aggro',
      'curve': [5, 6, 5, 4, 3, 2, 2, 1, 0, 0],
    },
  ];

  /// 套装定义库
  static final List<CardSet> cardSets = [
    const CardSet(
      id: 'set_dragon',
      name: '龙族联盟',
      description: '场上龙族单位达到3张时生效',
      requiredCount: 3,
      effect: SetBonus(
        name: '龙威',
        description: '全体龙族攻击力+30%',
        statBonus: {'attack': 0},
        grantedKeywords: ['领导'],
        globalMultiplier: 1.3,
      ),
    ),
    const CardSet(
      id: 'set_monk',
      name: '禅武合一',
      description: '场上僧侣单位达到3张时生效',
      requiredCount: 3,
      effect: SetBonus(
        name: '禅心',
        description: '全体每回合恢复50HP',
        statBonus: {},
        grantedKeywords: ['恢复'],
        globalMultiplier: 1.0,
      ),
    ),
    const CardSet(
      id: 'set_spell',
      name: '咒术精通',
      description: '手牌中咒术卡达到5张时生效',
      requiredCount: 5,
      effect: SetBonus(
        name: '咒力',
        description: '所有咒术卡效果+50%',
        statBonus: {'effect': 0},
        grantedKeywords: [],
        globalMultiplier: 1.5,
      ),
    ),
    const CardSet(
      id: 'set_elemental',
      name: '五行归一',
      description: '集齐火/水/木/土/雷五属性时生效',
      requiredCount: 5,
      effect: SetBonus(
        name: '五行轮转',
        description: '每回合随机获得一种元素克制加成',
        statBonus: {'attack': 100, 'defense': 50},
        grantedKeywords: ['迅捷'],
        globalMultiplier: 1.2,
      ),
    ),
    const CardSet(
      id: 'set_equip',
      name: '神装加持',
      description: '场上装备卡达到3张时生效',
      requiredCount: 3,
      effect: SetBonus(
        name: '武装',
        description: '装备者获得所有套装词条',
        statBonus: {'attack': 150, 'defense': 100},
        grantedKeywords: ['强化', '护盾'],
        globalMultiplier: 1.0,
      ),
    ),
    const CardSet(
      id: 'set_trap',
      name: '陷阱连环',
      description: '场上反击陷阱达到3张时生效',
      requiredCount: 3,
      effect: SetBonus(
        name: '连击',
        description: '反击卡反伤效果翻倍',
        statBonus: {},
        grantedKeywords: ['反击', '荆棘'],
        globalMultiplier: 2.0,
      ),
    ),
    const CardSet(
      id: 'set_env',
      name: '境域支配',
      description: '场上境域卡达到2张时生效',
      requiredCount: 2,
      effect: SetBonus(
        name: '法则',
        description: '境域卡效果永续生效',
        statBonus: {},
        grantedKeywords: ['永续'],
        globalMultiplier: 1.0,
      ),
    ),
    const CardSet(
      id: 'set_ritual',
      name: '仪 式 奥义',
      description: '仪式卡达到3张且墓地充足时生效',
      requiredCount: 3,
      effect: SetBonus(
        name: '真言',
        description: '仪式召唤费用-3',
        statBonus: {},
        grantedKeywords: ['速攻'],
        globalMultiplier: 1.0,
      ),
    ),
  ];

  /// 计算卡组完成度
  static DeckCompletion analyzeDeck(List<GameCard> deck) {
    final Map<String, int> typeCount = {};
    final Map<String, int> elementCount = {};
    final Map<String, int> rarityCount = {};
    int totalCost = 0;

    for (var card in deck) {
      typeCount[card.type.name] = (typeCount[card.type.name] ?? 0) + 1;
      elementCount[card.type.name] = (elementCount[card.type.name] ?? 0) + 1;
      rarityCount[card.rarity.name] = (rarityCount[card.rarity.name] ?? 0) + 1;
      totalCost += card.stats.cost;
    }

    final avgCost = deck.isEmpty ? 0.0 : totalCost / deck.length;

    // 计算推荐策略
    String recommendedStrategy = _inferStrategy(deck);

    // 检查套装激活
    final activeSets = <CardSet>[];
    for (var set in cardSets) {
      if (_checkSetActivation(set, deck)) {
        activeSets.add(set);
      }
    }

    return DeckCompletion(
      totalCards: deck.length,
      typeDistribution: typeCount,
      elementDistribution: elementCount,
      rarityDistribution: rarityCount,
      averageCost: avgCost,
      recommendedStrategy: recommendedStrategy,
      activeSets: activeSets,
      isValid: deck.length >= minDeckSize && deck.length <= maxDeckSize,
    );
  }

  static String _inferStrategy(List<GameCard> deck) {
    if (deck.isEmpty) return '未知';

    int highCostCards = deck.where((c) => c.stats.cost >= 7).length;
    int lowCostCards = deck.where((c) => c.stats.cost <= 3).length;
    int spellCount = deck.where((c) => c.type == CardType.spell).length;
    int unitCount = deck.where((c) => c.type == CardType.unit).length;

    if (lowCostCards > highCostCards * 2) return '速攻(aggro)';
    if (spellCount > 5) return '控制(control)';
    if (highCostCards > unitCount / 2) return '组合(combo)';
    return '中速(midrange)';
  }

  static bool _checkSetActivation(CardSet set, List<GameCard> deck) {
    switch (set.id) {
      case 'set_dragon':
        return deck.where((c) => c.name.contains('龙')).length >= set.requiredCount;
      case 'set_monk':
        return deck.where((c) => c.name.contains('僧') || c.name.contains('禅师')).length >= set.requiredCount;
      case 'set_spell':
        return deck.where((c) => c.type == CardType.spell).length >= set.requiredCount;
      case 'set_equip':
        return deck.where((c) => c.type == CardType.equip).length >= set.requiredCount;
      case 'set_trap':
        return deck.where((c) => c.type == CardType.counter).length >= set.requiredCount;
      case 'set_env':
        return deck.where((c) => c.type == CardType.env).length >= set.requiredCount;
      case 'set_ritual':
        return deck.where((c) => c.type == CardType.ritual).length >= set.requiredCount;
      default:
        return false;
    }
  }

  /// 生成推荐卡组
  static List<GameCard> generateRecommendedDeck(
    String templateId,
    Map<String, GameCard> cardLibrary,
  ) {
    final template = deckTemplates.firstWhere(
      (t) => t['id'] == templateId,
      orElse: () => deckTemplates[0],
    );

    final strategy = template['strategy'] as String;
    final recommendedTypes = template['recommendedTypes'] as List<String>;

    // 筛选符合条件的卡牌
    var candidates = cardLibrary.values.where((card) {
      if (recommendedTypes.contains(card.type.name)) return true;
      return false;
    }).toList();

    // 按策略排序
    candidates.sort((a, b) {
      if (strategy == 'aggro') {
        return a.stats.cost.compareTo(b.stats.cost); // 低费优先
      } else if (strategy == 'control') {
        return b.stats.effect.compareTo(a.stats.effect); // 高效果优先
      } else {
        return a.stats.cost.compareTo(b.stats.cost);
      }
    });

    // 选取前30张
    return candidates.take(maxDeckSize).toList();
  }
}

/// 卡组分析结果
class DeckCompletion {
  final int totalCards;
  final Map<String, int> typeDistribution;
  final Map<String, int> elementDistribution;
  final Map<String, int> rarityDistribution;
  final double averageCost;
  final String recommendedStrategy;
  final List<CardSet> activeSets;
  final bool isValid;

  DeckCompletion({
    required this.totalCards,
    required this.typeDistribution,
    required this.elementDistribution,
    required this.rarityDistribution,
    required this.averageCost,
    required this.recommendedStrategy,
    required this.activeSets,
    required this.isValid,
  });

  String get summary {
    return '卡组:$totalCards张 | 平均费用:${averageCost.toStringAsFixed(1)} | '
        '策略:$recommendedStrategy | 激活套装:${activeSets.length}个';
  }
}
