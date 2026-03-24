import 'card.dart';

/// 文物卡牌 - 扫描真实文物/建筑生成的特殊卡牌
/// 年限决定属性自由度和技能等级
enum RelicEra {
  ancient(0, '上古', 3000, 50),       // 3000年以上
  prehistoric(1, '远古', 1500, 40),   // 1500-3000年
  classical(2, '古典', 800, 35),     // 800-1500年
  medieval(3, '中世纪', 400, 30),     // 400-800年
  earlyModern(4, '近代', 150, 25),    // 150-400年
  modern(5, '现代', 0, 20),           // 150年以内
  ;

  final int index;
  final String label;
  final int minYears; // 该年代下限（年）
  final int freePoints; // 该年代提供的自由属性点

  const RelicEra(this.index, this.label, this.minYears, this.freePoints);

  static RelicEra fromYears(int years) {
    if (years >= 3000) return RelicEra.ancient;
    if (years >= 1500) return RelicEra.prehistoric;
    if (years >= 800) return RelicEra.classical;
    if (years >= 400) return RelicEra.medieval;
    if (years >= 150) return RelicEra.earlyModern;
    return RelicEra.modern;
  }
}

/// 文物类型
enum RelicType {
  architecture('建筑', 'env'),
  weapon('兵器', 'unit'),
  artifact('器物', 'unit'),
  scripture('典籍', 'spell'),
  mural('壁画', 'env'),
  treasure('珍宝', 'equip'),
  ;

  final String label;
  final String cardType;

  const RelicType(this.label, this.cardType);
}

/// 所属文明/文化圈
enum Civilization {
  chinese('中华', ['商', '周', '秦', '汉', '唐', '宋', '元', '明', '清']),
  greek('古希腊', ['迈锡尼', '古典', '希腊化']),
  roman('古罗马', ['王政', '共和', '帝国']),
  egyptian('古埃及', ['古王国', '中王国', '新王国']),
  mesopotamian('两河', ['苏美尔', '巴比伦', '亚述']),
  indian('印度', ['哈拉帕', '孔雀', '笈多']),
  persian('波斯', ['阿契美尼德', '萨珊']),
  japanese('日本', ['飞鸟', '奈良', '平安', '江户']),
  korean('朝鲜', ['高句丽', '渤海', '高丽']),
  western('西方', ['文艺复兴', '巴洛克', '工业革命']),
  ;

  final String label;
  final List<String> periods;

  const Civilization(this.label, this.periods);
}

/// 文物卡牌数据
class RelicCard {
  final String id;
  final String name;
  final String imageUrl;
  final String? sourceImage;
  final String relicName;
  final String? relicSubtype;
  final int ageYears;
  final RelicEra era;
  final RelicType relicType;
  final Civilization civilization;
  final String? dynasty;
  final int bonusFreePoints;
  final int historicalSkillPower;
  final String style;
  final String material;
  final String description;
  final int seed;

  RelicCard({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.sourceImage,
    required this.relicName,
    this.relicSubtype,
    required this.ageYears,
    required this.era,
    required this.relicType,
    required this.civilization,
    this.dynasty,
    required this.bonusFreePoints,
    required this.historicalSkillPower,
    required this.style,
    required this.material,
    required this.description,
    required this.seed,
  });

  CardType get cardType {
    switch (relicType) {
      case RelicType.architecture:
      case RelicType.mural:
        return CardType.env;
      case RelicType.weapon:
      case RelicType.artifact:
        return CardType.unit;
      case RelicType.scripture:
        return CardType.spell;
      case RelicType.treasure:
        return CardType.equip;
    }
  }

  /// 转换为标准 GameCard
  GameCard toGameCard() {
    final rarity = _eraToRarity();
    final maxPoints = GameCard.getMaxPoints(rarity);
    final fixedRatio = GameCard.getFixedRatio(rarity);
    final fixedPoints = (maxPoints * fixedRatio).round();
    final freePoints = fixedPoints + bonusFreePoints;

    return GameCard(
      id: 'relic_$id',
      name: name,
      type: cardType,
      rarity: rarity,
      stats: _generateStats(fixedPoints, freePoints),
      keywords: _generateKeywords(),
      skills: _generateSkills(),
      imageUrl: imageUrl,
      sourceImage: sourceImage,
      createdAt: DateTime.now(),
      isCustom: true,
    );
  }

  CardRarity _eraToRarity() {
    if (era == RelicEra.ancient) return CardRarity.ur;
    if (era == RelicEra.prehistoric) return CardRarity.ssr;
    if (era == RelicEra.classical) return CardRarity.sr;
    if (era == RelicEra.medieval) return CardRarity.r;
    return CardRarity.n;
  }

  CardStats _generateStats(int fixedPoints, int freePoints) {
    int hp = 0, attack = 0, defense = 0, speed = 0, effect = 0;

    switch (relicType) {
      case RelicType.architecture:
        hp = (fixedPoints * 0.4).round();
        defense = (fixedPoints * 0.4).round();
        effect = (fixedPoints * 0.2).round();
        break;
      case RelicType.weapon:
        attack = (fixedPoints * 0.5).round();
        speed = (fixedPoints * 0.3).round();
        hp = (fixedPoints * 0.2).round();
        break;
      case RelicType.artifact:
        final base = fixedPoints ~/ 5;
        hp = base * 2;
        attack = base;
        defense = base;
        effect = fixedPoints - base * 4;
        break;
      case RelicType.scripture:
        effect = (fixedPoints * 0.5).round();
        hp = (fixedPoints * 0.3).round();
        defense = (fixedPoints * 0.2).round();
        break;
      case RelicType.mural:
        effect = (fixedPoints * 0.5).round();
        defense = (fixedPoints * 0.3).round();
        hp = (fixedPoints * 0.2).round();
        break;
      case RelicType.treasure:
        hp = (fixedPoints * 0.35).round();
        attack = (fixedPoints * 0.35).round();
        defense = (fixedPoints * 0.3).round();
        break;
    }

    final freeEach = freePoints ~/ 5;
    return CardStats(
      cost: 1,
      hp: hp + freeEach,
      attack: attack + freeEach,
      defense: defense + freeEach,
      speed: speed + freeEach,
      effect: effect + freePoints - freeEach * 5,
    );
  }

  List<CardKeyword> _generateKeywords() {
    final keywords = <CardKeyword>[];

    switch (era) {
      case RelicEra.ancient:
        keywords.add(const CardKeyword(name: '上古之力', description: '属性+15%', points: 25));
        keywords.add(const CardKeyword(name: '文明曙光', description: '我方全体+5%属性', points: 20));
        break;
      case RelicEra.prehistoric:
        keywords.add(const CardKeyword(name: '青铜魂', description: '防御+15%', points: 20));
        keywords.add(const CardKeyword(name: '祭祀之器', description: '效果+10%', points: 15));
        break;
      case RelicEra.classical:
        keywords.add(const CardKeyword(name: '古典美学', description: '攻防+10%', points: 18));
        break;
      case RelicEra.medieval:
        keywords.add(const CardKeyword(name: '骑士精神', description: '攻击+10%', points: 15));
        break;
      default:
        break;
    }

    switch (civilization) {
      case Civilization.chinese:
        keywords.add(const CardKeyword(name: '中华文明', description: '我方中华系卡+10%', points: 15));
        if (dynasty == '唐') {
          keywords.add(const CardKeyword(name: '盛唐气象', description: '全属性+8%', points: 18));
        }
        break;
      case Civilization.egyptian:
        keywords.add(const CardKeyword(name: '尼罗河文明', description: '法术后台+15%', points: 15));
        break;
      case Civilization.greek:
        keywords.add(const CardKeyword(name: '奥林匹克精神', description: '速度+15%', points: 15));
        break;
      case Civilization.roman:
        keywords.add(const CardKeyword(name: '罗马荣光', description: '攻防+12%', points: 15));
        break;
      default:
        break;
    }

    if (material.contains('金') || material.contains('玉')) {
      keywords.add(const CardKeyword(name: '珍贵材质', description: 'HP+10%', points: 10));
    }

    return keywords;
  }

  List<CardSkill> _generateSkills() {
    final skills = <CardSkill>[];
    final power = historicalSkillPower;
    final baseId = DateTime.now().millisecondsSinceEpoch;

    switch (civilization) {
      case Civilization.chinese:
        if (dynasty == '秦' || dynasty == '汉') {
          skills.add(CardSkill(
            id: 'rs_$baseId',
            name: '大一统',
            description: '提升全队20%攻防，持续2回合',
            cost: 40,
            effect: 'buff_all',
            power: power,
          ));
        } else if (dynasty == '唐') {
          skills.add(CardSkill(
            id: 'rs_$baseId',
            name: '万国来朝',
            description: '抽取2张牌，回复10点HP',
            cost: 45,
            effect: 'draw_and_heal',
            power: power,
          ));
        } else if (dynasty == '宋') {
          skills.add(CardSkill(
            id: 'rs_$baseId',
            name: '文人风骨',
            description: '友方全体获得护盾',
            cost: 35,
            effect: 'shield_all',
            power: power,
          ));
        }
        break;
      case Civilization.roman:
        skills.add(CardSkill(
          id: 'rs_$baseId',
          name: '罗马军团',
          description: '我方全体攻防+15%，持续1回合',
          cost: 50,
          effect: 'buff_all',
          power: power,
        ));
        break;
      case Civilization.egyptian:
        skills.add(CardSkill(
          id: 'rs_$baseId',
          name: '法老诅咒',
          description: '对敌方全体造成伤害',
          cost: 55,
          effect: 'aoe_damage',
          power: power,
        ));
        break;
      case Civilization.greek:
        skills.add(CardSkill(
          id: 'rs_$baseId',
          name: '诸神祝福',
          description: '我方速度+30%，持续2回合',
          cost: 40,
          effect: 'speed_buff',
          power: power,
        ));
        break;
      default:
        break;
    }

    if (relicType == RelicType.architecture) {
      skills.add(CardSkill(
        id: 'rs_${baseId + 1}',
        name: '千年不朽',
        description: '我方全体获得护盾+30',
        cost: 45,
        effect: 'shield_all',
        power: power,
      ));
    }

    return skills;
  }
}
