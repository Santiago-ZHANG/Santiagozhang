import 'dart:math';
import '../models/relic.dart';
import 'ai_card_generator.dart';
import 'daily_challenge.dart';

/// 文物卡牌生成器
/// 扫描真实文物/建筑，识别类型、年限、文明，生成对应卡牌
class RelicGenerator {
  final Random _random;

  RelicGenerator({int? seed}) : _random = Random(seed ?? DateTime.now().millisecondsSinceEpoch);

  /// 分析图片并生成文物卡牌
  Future<RelicCard?> generateFromImage(
    String imagePath,
    ImageFeatures features, {
    RelicBoost? challengeBoost,
  }) async {
    // 根据识别结果推断文物信息
    final relicType = _inferRelicType(features);
    final (civilization, dynasty) = _inferCivilization(features);
    int ageYears = _inferAgeYears(features, relicType);
    var era = RelicEra.fromYears(ageYears);

    // 应用挑战加成：稀有度提升
    if (challengeBoost != null) {
      // 至少提升一档稀有度
      final newIndex = (era.index - challengeBoost.bonusRarity - 1).clamp(0, RelicEra.ancient.index);
      era = RelicEra.values[newIndex];
      // 年限取对应年代的下限
      ageYears = era.minYears;
    }

    final (name, style, material) = _buildRelicIdentity(features, relicType, dynasty);

    final card = RelicCard(
      id: 'relic_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(9999)}',
      name: name,
      imageUrl: imagePath,
      sourceImage: imagePath,
      relicName: relicType.label,
      relicSubtype: null,
      ageYears: ageYears,
      era: era,
      relicType: relicType,
      civilization: civilization,
      dynasty: dynasty,
      bonusFreePoints: era.freePoints + (challengeBoost?.bonusPoints ?? 0),
      historicalSkillPower: _calcSkillPower(era, civilization) + (challengeBoost?.bonusRarity ?? 0) * 20,
      style: style,
      material: material,
      description: _buildDescription(relicType, civilization, dynasty, era, ageYears),
      seed: _random.nextInt(1 << 30),
    );

    return card;
  }

  /// 从图片特征推断文物类型
  RelicType _inferRelicType(ImageFeatures features) {
    final label = features.label?.toLowerCase() ?? '';
    final extra = features.extra;

    // 建筑类
    if (label.contains('temple') || label.contains('palace') ||
        label.contains('building') || label.contains('architecture') ||
        label.contains('church') || label.contains('pagoda') ||
        label.contains('tower') || label.contains('castle') ||
        label.contains('佛寺') || label.contains('塔') || label.contains('宫殿') ||
        label.contains('教堂')) {
      return RelicType.architecture;
    }

    // 壁画/雕塑
    if (label.contains('mural') || label.contains('painting') ||
        label.contains('sculpture') || label.contains('statue') ||
        label.contains('壁画') || label.contains('雕塑') || label.contains('石刻')) {
      return RelicType.mural;
    }

    // 兵器
    if (label.contains('weapon') || label.contains('sword') ||
        label.contains('armor') || label.contains('shield') ||
        label.contains(' spear') || label.contains('gun') ||
        label.contains('弓') || label.contains('剑') || label.contains('矛')) {
      return RelicType.weapon;
    }

    // 典籍
    if (label.contains('book') || label.contains('scroll') ||
        label.contains(' manuscript') || label.contains('书') ||
        label.contains('经') || label.contains('卷轴')) {
      return RelicType.scripture;
    }

    // 珍宝
    if (label.contains('jewelry') || label.contains('gold') ||
        label.contains('crown') || label.contains('coin') ||
        label.contains('珠') || label.contains('金') || label.contains('玺')) {
      return RelicType.treasure;
    }

    // 器物（青铜器/瓷器等）
    if (label.contains('pottery') || label.contains('ceramic') ||
        label.contains('vase') || label.contains('bronze') ||
        label.contains('jade') || label.contains('瓷器') ||
        label.contains('青铜') || label.contains('玉')) {
      return RelicType.artifact;
    }

    // 默认器物
    return RelicType.artifact;
  }

  /// 推断文明和朝代
  (Civilization, String?) _inferCivilization(ImageFeatures features) {
    final label = features.label?.toLowerCase() ?? '';

    // 中华
    if (label.contains('chinese') || label.contains('china') ||
        label.contains('中式') || label.contains('中国') ||
        label.contains('汉') || label.contains('唐') ||
        label.contains('宋') || label.contains('明') ||
        label.contains('清') || label.contains('秦') ||
        label.contains('周') || label.contains('商') ||
        label.contains('鼎') || label.contains('龙') ||
        features.extra['文明'] == '中华') {
      final dynasties = ['商', '周', '秦', '汉', '唐', '宋', '元', '明', '清'];
      final dynasty = dynasties[_random.nextInt(dynasties.length)];
      return (Civilization.chinese, dynasty);
    }

    // 古埃及
    if (label.contains('egypt') || label.contains('pyramid') ||
        label.contains('pharaoh') || label.contains('sphinx') ||
        label.contains('埃及')) {
      return (Civilization.egyptian, null);
    }

    // 古希腊
    if (label.contains('greek') || label.contains('greece') ||
        label.contains('parthenon') || label.contains('奥林匹克') ||
        label.contains('希腊')) {
      return (Civilization.greek, null);
    }

    // 古罗马
    if (label.contains('roman') || label.contains('rome') ||
        label.contains('colosseum') || label.contains('罗马') ||
        label.contains('斗兽场')) {
      return (Civilization.roman, null);
    }

    // 波斯
    if (label.contains('persian') || label.contains('persia') ||
        label.contains('波斯') || label.contains('伊朗')) {
      return (Civilization.persian, null);
    }

    // 日本
    if (label.contains('japanese') || label.contains('japan') ||
        label.contains('和风') || label.contains('日本') ||
        label.contains('神社') || label.contains('鸟居')) {
      final periods = ['飞鸟', '奈良', '平安', '江户'];
      return (Civilization.japanese, periods[_random.nextInt(periods.length)]);
    }

    // 两河
    if (label.contains('mesopotamia') || label.contains('babylon') ||
        label.contains('两河') || label.contains('巴比伦')) {
      return (Civilization.mesopotamian, null);
    }

    // 印度
    if (label.contains('indian') || label.contains('india') ||
        label.contains('泰姬') || label.contains('印度') ||
        label.contains('佛塔')) {
      return (Civilization.indian, null);
    }

    // 朝鲜
    if (label.contains('korean') || label.contains('korea') ||
        label.contains('朝鲜') || label.contains('高丽')) {
      return (Civilization.korean, null);
    }

    // 默认西方
    return (Civilization.western, null);
  }

  /// 推断年限
  int _inferAgeYears(ImageFeatures features, RelicType type) {
    // 建筑物通常更古老
    final baseBonus = type == RelicType.architecture ? 800 : 200;
    final extra = features.extra;

    if (extra['限量'] == true || extra['稀有'] == true) {
      return 1500 + _random.nextInt(2000); // 1500-3500年
    }

    final confidence = features.confidence;
    // 高置信度 = 更老的文物
    if (confidence > 0.85) {
      return 800 + _random.nextInt(2200) + baseBonus;
    } else if (confidence > 0.7) {
      return 400 + _random.nextInt(800) + baseBonus;
    } else {
      return 50 + _random.nextInt(500) + baseBonus;
    }
  }

  /// 计算历史技能威力
  int _calcSkillPower(RelicEra era, Civilization civ) {
    int power = 100; // 基准
    power += era.index * 15; // 越老越强
    // 特定文明加成
    if (civ == Civilization.chinese) power += 20;
    if (civ == Civilization.egyptian) power += 15;
    if (civ == Civilization.roman) power += 10;
    return power;
  }

  /// 构建文物名称
  (String, String, String) _buildRelicIdentity(
    ImageFeatures features,
    RelicType type,
    String? dynasty,
  ) {
    final dynastyPrefix = dynasty ?? '';

    switch (type) {
      case RelicType.architecture:
        final styles = ['巍峨', '雄伟', '庄严', '精巧', '古朴'];
        final style = styles[_random.nextInt(styles.length)];
        final templates = [
          '${dynastyPrefix}古寺',
          '${dynastyPrefix}石塔',
          '${dynastyPrefix}宫殿',
          '${dynastyPrefix}城墙',
          '${dynastyPrefix}阙楼',
        ];
        return (templates[_random.nextInt(templates.length)], style, '石材/木材');

      case RelicType.weapon:
        final templates = [
          '${dynastyPrefix}青铜剑',
          '${dynastyPrefix}铁矛',
          '${dynastyPrefix}战甲',
          '${dynastyPrefix}弓弩',
          '${dynastyPrefix}钺',
        ];
        return (templates[_random.nextInt(templates.length)], '狞厉', '青铜/铁');

      case RelicType.artifact:
        final templates = [
          '${dynastyPrefix}青铜鼎',
          '${dynastyPrefix}玉璧',
          '${dynastyPrefix}瓷器',
          '${dynastyPrefix}漆器',
          '${dynastyPrefix}金银器',
        ];
        final materials = ['青铜', '玉', '瓷', '漆', '金银'];
        return (
          templates[_random.nextInt(templates.length)],
          '精美',
          materials[_random.nextInt(materials.length)],
        );

      case RelicType.scripture:
        final templates = [
          '${dynastyPrefix}古籍',
          '${dynastyPrefix}经卷',
          '${dynastyPrefix}书法',
          '${dynastyPrefix}帛画',
          '${dynastyPrefix}铭文',
        ];
        return (templates[_random.nextInt(templates.length)], '典雅', '纸/帛/金石');

      case RelicType.mural:
        final templates = [
          '${dynastyPrefix}壁画',
          '${dynastyPrefix}石雕',
          '${dynastyPrefix}造像',
          '${dynastyPrefix}岩画',
          '${dynastyPrefix}砖雕',
        ];
        return (templates[_random.nextInt(templates.length)], '生动', '颜料/石材');

      case RelicType.treasure:
        final templates = [
          '${dynastyPrefix}金冠',
          '${dynastyPrefix}印玺',
          '${dynastyPrefix}珠宝',
          '${dynastyPrefix}金币',
          '${dynastyPrefix}琉璃器',
        ];
        return (templates[_random.nextInt(templates.length)], '璀璨', '金/玉/宝石');
    }
  }

  String _buildDescription(
    RelicType type,
    Civilization civ,
    String? dynasty,
    RelicEra era,
    int ageYears,
  ) {
    final ageStr = '${era.label}遗珍，距今约$ageYears年';
    final civStr = '出自${civ.label}${dynasty ?? ""}时期';
    final typeDesc = switch (type) {
      RelicType.architecture => '建筑遗迹',
      RelicType.weapon => '兵器武备',
      RelicType.artifact => '器物精品',
      RelicType.scripture => '文献典籍',
      RelicType.mural => '壁画造像',
      RelicType.treasure => '珍宝饰物',
    };

    return '$ageStr，$civStr，$typeDesc。${era.label}文明之瑰宝，蕴含深厚历史底蕴。';
  }
}
