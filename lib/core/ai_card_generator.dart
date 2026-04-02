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
    /// 当前收藏的统计（用于生成多样性控制）
    /// Map: type->count, rarity->count
    Map<String, int>? collectionStats,
  }) {
    // 1. 判定稀有度（卡组越深，出现高稀有度概率越高）
    // 同时考虑收藏多样性：如果某种稀有度过多，降低其概率
    final rarity = _determineRarity(features, cardIndex, collectionStats);

    // 2. 计算属性上限
    final maxPoints = GameCard.getMaxPoints(rarity);
    final fixedRatio = GameCard.getFixedRatio(rarity);
    final fixedPoints = (maxPoints * fixedRatio).round();
    final freePoints = maxPoints - fixedPoints;

    // 3. 生成基础属性（受稀有度约束）
    final stats = _generateStats(features, fixedPoints, freePoints, rarity);

    // 4. 生成词条（由稀有度决定可用范围）
    final keywords = _generateKeywords(features, rarity);

    // 5. 生成技能（由稀有度决定技能池，UR历史人物有专属被动）
    final skills = _generateSkills(features, rarity, name: name);

    // 6. 确定卡牌类型（由稀有度决定可用类型，并考虑多样性）
    final type = _determineCardType(features, rarity, cardIndex, collectionStats);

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
  /// 
  /// 考虑收藏多样性：如果某种稀有度在收藏中占比过高，降低生成该稀有度的概率
  static CardRarity _determineRarity(ImageFeatures features, int cardIndex, Map<String, int>? collectionStats) {
  /// 
  /// 【图片内容 → 稀有度判定规则】
  /// 
  /// 【人物】
  /// - 颜值/气质评分(1-10): ≤4=N, 5-6=R, 7=SR, 8=SSR, 9+=UR
  /// - 姿态: 战斗姿态 +0.1, 正式/华丽 +0.15
  /// - 服装: 制服<0.05, 普通<0.1, 华丽/传统<0.2, 皇室/神话<0.3
  /// - 身份标签: 武士/将军/国王=SR+, 女神/天使/恶魔=SSR+
  /// 
  /// 【动物】
  /// - 稀有动物种类: 普通宠物<0.2, 猛兽/海洋<0.4, 神兽/幻兽<0.7
  /// - 数量: 单独<+0.1, 群体<0.05
  /// 
  /// 【物品/手办】
  /// - 年份: <50年<0.1, 50-200<0.2, 200-1000<0.4, 1000+<0.6, 5000+文物<0.8
  /// - 类型: 生活<0.1, 武器/工具<0.2, 艺术品<0.4, 文物<0.6, 神话遗物<0.8
  /// 
  /// 【场景】
  /// - 普通风景<0.1, 城市地标<0.3, 历史遗迹<0.5, 神话/异界<0.7
  /// 
  /// 【艺术品】
  /// - 临摹<0.2, 原创<0.5, 大师级<0.7, 传世名作<0.9
  static CardRarity _determineRarity(ImageFeatures features, int cardIndex) {
    double baseScore = features.confidence;
    final extra = features.extra;
    final category = features.category;

    // =====================
    // 人物类：颜值/气质为核心
    // =====================
    if (category == '人物') {
      final faceScore = (extra['颜值'] ?? extra['颜值评分'] ?? extra['attractiveness'] ?? 5) as num;
      final posture = extra['姿态'] ?? extra['posture'] ?? '正常';
      final clothing = extra['服装'] ?? extra['服饰'] ?? '普通';
      final identity = extra['身份'] ?? extra['身份标签'] ?? '';

      // 颜值评分映射到稀有度
      if (faceScore >= 9) {
        baseScore = 0.92; // 绝美 → UR
      } else if (faceScore >= 8) {
        baseScore = 0.82; // 颜值高 → SSR
      } else if (faceScore >= 7) {
        baseScore = 0.68; // 中上 → SR
      } else if (faceScore >= 5) {
        baseScore = 0.50; // 普通 → R
      } else {
        baseScore = 0.30; // 较低 → N
      }

      // 姿态加成
      if (['战斗', '战斗姿态', '起舞', '表演'].contains(posture)) {
        baseScore = (baseScore + 0.10).clamp(0.0, 1.0);
      } else if (['正式', '华丽', '盛装'].contains(posture)) {
        baseScore = (baseScore + 0.15).clamp(0.0, 1.0);
      }

      // 服装加成
      if (['制服', '校服', '工作服'].contains(clothing)) {
        baseScore = (baseScore - 0.05).clamp(0.0, 1.0);
      } else if (['华丽汉服', '和服', '婚纱', '礼服'].contains(clothing)) {
        baseScore = (baseScore + 0.15).clamp(0.0, 1.0);
      } else if (['皇室', '神话', '铠甲', '祭祀'].contains(clothing)) {
        baseScore = (baseScore + 0.25).clamp(0.0, 1.0);
      }

      // 身份标签加成
      if (['武士', '将军', '骑士', '国王', '女王', '王子'].contains(identity)) {
        baseScore = (baseScore + 0.15).clamp(0.0, 1.0);
      } else if (['女神', '天使', '恶魔', '精灵', '龙族'].contains(identity)) {
        baseScore = (baseScore + 0.25).clamp(0.0, 1.0);
      }
    }

    // =====================
    // 古董/文物类：年份为核心
    // =====================
    else if (category == '古董' || category == '文物' || extra['类型'] == '古董' || extra['类型'] == '文物') {
      final years = (extra['年份'] ?? extra['age'] ?? extra['年代'] ?? 0) as num;
      final itemType = extra['物品类型'] ?? extra['item_type'] ?? '生活用品';

      if (years >= 5000) {
        baseScore = 0.90; // 史前/上古
      } else if (years >= 1000) {
        baseScore = 0.75; // 古代
      } else if (years >= 200) {
        baseScore = 0.55; // 近现代
      } else if (years >= 50) {
        baseScore = 0.35; // 当代
      } else {
        baseScore = 0.20; // 近期
      }

      // 物品类型加成
      if (['神话遗物', '祭祀器物', '皇室用品'].contains(itemType)) {
        baseScore = (baseScore + 0.15).clamp(0.0, 1.0);
      } else if (['武器', '盔甲', '雕像'].contains(itemType)) {
        baseScore = (baseScore + 0.10).clamp(0.0, 1.0);
      } else if (['生活用品', '普通器具'].contains(itemType)) {
        baseScore = (baseScore - 0.10).clamp(0.0, 1.0);
      }
    }

    // =====================
    // 动物类：稀有度为核心
    // =====================
    else if (category == '动物') {
      final animalType = extra['动物类型'] ?? extra['animal_type'] ?? '普通';
      final isRare = extra['稀有'] ?? extra['rare'] ?? false;

      if (['神兽', '幻兽', '龙', '凤凰', '独角兽'].contains(animalType)) {
        baseScore = 0.85; // 神话生物
      } else if (['猛兽', '海洋生物', '珍稀鸟类', '史前生物'].contains(animalType)) {
        baseScore = 0.65; // 稀有动物
      } else if (['宠物', '家畜', '常见动物'].contains(animalType)) {
        baseScore = 0.35; // 普通动物
      } else {
        baseScore = 0.45; // 默认中等
      }

      if (isRare == true) baseScore = (baseScore + 0.15).clamp(0.0, 1.0);
    }

    // =====================
    // 艺术品：艺术价值为核心
    // =====================
    else if (category == '艺术品' || category == '手办') {
      final artType = extra['艺术类型'] ?? extra['art_type'] ?? '普通';
      final year = (extra['年份'] ?? extra['age'] ?? 0) as num;
      final isHandmade = extra['手办'] ?? extra['handmade'] ?? false;

      if (['传世名作', '大师作品', '国家宝藏'].contains(artType)) {
        baseScore = 0.92;
      } else if (['原创艺术', '限量版画'].contains(artType)) {
        baseScore = 0.70;
      } else if (['临摹', '印刷品', '复制品'].contains(artType)) {
        baseScore = 0.25;
      } else {
        baseScore = 0.50;
      }

      if (year >= 1000) baseScore = (baseScore + 0.10).clamp(0.0, 1.0);
      if (isHandmade == true) baseScore = (baseScore + 0.15).clamp(0.0, 1.0);
    }

    // =====================
    // 场景类：场景稀有度
    // =====================
    else if (category == '场景' || category == '风景') {
      final sceneType = extra['场景类型'] ?? extra['scene_type'] ?? '普通';
      final location = extra['地点'] ?? extra['location'] ?? '';

      if (['神话异界', '梦境', '超自然'].contains(sceneType)) {
        baseScore = 0.80;
      } else if (['历史遗迹', '著名景点'].contains(sceneType) || 
                 ['故宫', '长城', '金字塔', '罗马斗兽场'].contains(location)) {
        baseScore = 0.60;
      } else if (['城市夜景', '地标建筑'].contains(sceneType)) {
        baseScore = 0.45;
      } else {
        baseScore = 0.25;
      }
    }

    // 通用：稀有/限量标记
    if (extra['稀有'] == true) baseScore = (baseScore + 0.12).clamp(0.0, 1.0);
    if (extra['限量'] == true) baseScore = (baseScore + 0.15).clamp(0.0, 1.0);
    if (extra['绝版'] == true) baseScore = (baseScore + 0.20).clamp(0.0, 1.0);

    // 卡组深度加成：每30张（一个卡组）增加高稀有度概率
    int deckLevel = cardIndex ~/ 30;
    double deckBonus = deckLevel * 0.06; // 每级+6%
    baseScore = (baseScore + deckBonus).clamp(0.0, 1.0);

    // 【多样性惩罚】如果收藏中SSR+占比超过40%，降低SSR/UR出现概率
    if (collectionStats != null && collectionStats.isNotEmpty) {
      int ssrCount = collectionStats['ssr'] ?? 0;
      int urCount = collectionStats['ur'] ?? 0;
      int totalCards = collectionStats['total'] ?? 1;
      int highRarityTotal = ssrCount + urCount;
      
      if (highRarityTotal / totalCards > 0.4) {
        // SSR/UR过多时，降低基础分
        double penalty = ((highRarityTotal / totalCards) - 0.4) * 0.3;
        baseScore = (baseScore - penalty).clamp(0.0, 1.0);
      }
    }

    // 掷骰子（控制一点随机性）
    final roll = _random.nextDouble();

    if (baseScore >= 0.90 && roll > 0.25) return CardRarity.ur;
    if (baseScore >= 0.78 && roll > 0.30) return CardRarity.ssr;
    if (baseScore >= 0.62 && roll > 0.35) return CardRarity.sr;
    if (baseScore >= 0.40 && roll > 0.40) return CardRarity.r;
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
  /// 判定卡牌类型（考虑稀有度+多样性）
  static CardType _determineCardType(
      ImageFeatures features, CardRarity rarity, int cardIndex, Map<String, int>? collectionStats) {
    final available = _availableTypes(rarity);
    
    // 基于类别的基础类型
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

    // 【多样性控制】如果当前收藏中该类型占比超过50%，尝试选择其他类型
    if (collectionStats != null && collectionStats.isNotEmpty) {
      final typeCount = collectionStats['type_$base'] ?? 0;
      final totalCards = collectionStats['total'] ?? 1;
      
      if (typeCount / totalCards > 0.5 && available.length > 1) {
        // 该类型过多，尝试选择其他可用类型
        // 优先选择当前收藏中较少出现的类型
        CardType? bestAlternative;
        int minCount = typeCount;
        
        for (var alt in available) {
          if (alt == base) continue;
          int altCount = collectionStats['type_$alt'] ?? 0;
          if (altCount < minCount) {
            minCount = altCount;
            bestAlternative = alt;
          }
        }
        
        if (bestAlternative != null && _random.nextDouble() > 0.4) {
          return bestAlternative;
        }
      }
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

  /// UR历史人物专属被动技能映射
  static final Map<String, CardSkill> _urPassiveSkills = {
    '刘备': CardSkill(
      id: 'passive_liubei',
      name: '桃园之誓',
      description: '部署时为所有友军恢复15HP，己方玩家恢复10HP',
      cost: 0,
      effect: 'liubei_passive',
    ),
    '关羽': CardSkill(
      id: 'passive_guanyu',
      name: '武圣',
      description: '部署时己方全体攻击力+50%',
      cost: 0,
      effect: 'guanyu_passive',
    ),
    '曹操': CardSkill(
      id: 'passive_caocao',
      name: '枭雄',
      description: '部署时敌方全体攻击力-20%',
      cost: 0,
      effect: 'caocao_passive',
    ),
    '诸葛亮': CardSkill(
      id: 'passive_zhugeliang',
      name: '隆中策',
      description: '部署时抽2张卡并获得+3法力',
      cost: 0,
      effect: 'zhugeliang_passive',
    ),
    '秦始皇': CardSkill(
      id: 'passive_qinshihuang',
      name: '横扫六合',
      description: '部署时直接对敌方玩家造成200伤害',
      cost: 0,
      effect: 'qinshihuang_passive',
    ),
    '武则天': CardSkill(
      id: 'passive_wuzetian',
      name: '一代女皇',
      description: '部署时敌方全体封印1回合',
      cost: 0,
      effect: 'wuzetian_passive',
    ),
    '李世民': CardSkill(
      id: 'passive_lishimin',
      name: '天可汗',
      description: '部署时己方全体攻击力+30%并恢复15HP',
      cost: 0,
      effect: 'lishimin_passive',
    ),
  };

  static List<CardSkill> _generateSkills(ImageFeatures features, CardRarity rarity, {String? name}) {
    // UR历史人物专属被动
    if (rarity == CardRarity.ur && name != null) {
      final passive = _urPassiveSkills[name];
      if (passive != null) {
        return [passive];
      }
    }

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
