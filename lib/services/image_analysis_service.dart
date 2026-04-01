import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../core/ai_card_generator.dart';

/// 图像分析服务 v2
/// 使用 Google ML Kit 进行设备端图像识别
/// 支持中文文物、建筑、艺术品识别
class ImageAnalysisService {
  ImageLabeler? _labeler;

  ImageAnalysisService() {
    _initLabeler();
  }

  void _initLabeler() {
    // 置信度阈值 0.45，确保大多数识别结果可用
    final options = ImageLabelerOptions(confidenceThreshold: 0.45);
    _labeler = ImageLabeler(options: options);
  }

  /// 分析图片并返回特征
  Future<ImageFeatures> analyzeImage(String imagePath) async {
    if (_labeler == null) {
      return _simulatedAnalysis(imagePath);
    }

    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final labels = await _labeler!.processImage(inputImage);

      if (labels.isEmpty) {
        return _simulatedAnalysis(imagePath);
      }

      // 按置信度排序
      labels.sort((a, b) => b.confidence.compareTo(a.confidence));
      final topLabel = labels.first;

      // 映射到游戏类别
      final category = _mapLabelToCategory(labels);
      final confidence = topLabel.confidence;

      return ImageFeatures(
        category: category,
        confidence: confidence,
        label: topLabel.label,
        extra: _extractExtraFeatures(labels),
      );
    } catch (e) {
      return _simulatedAnalysis(imagePath);
    }
  }

  // ═══════════════════════════════════════════════
  // 类别映射 v2（支持中文文化物品）
  // ═══════════════════════════════════════════════

  /// 将 ML Kit 标签映射到游戏类别
  /// 增强版：支持中文文物、建筑、艺术品
  String _mapLabelToCategory(List<ImageLabel> labels) {
    final labelTexts = labels.map((l) => l.label.toLowerCase()).toList();
    final rawLabels = labels.map((l) => l.label).toList();

    // ── 人物 ──────────────────────────────────────
    if (_matchesAny(labelTexts, [
      'person', 'human', 'man', 'woman', 'child', 'boy', 'girl',
      'people', 'face', 'selfie', 'portrait', 'people in war',
      'armor', 'military uniform', 'costume', 'dress', 'clothing',
      'soldier', 'knight', 'warrior', 'king', 'queen', 'prince',
      'princess', 'emperor', 'general', 'samurai', 'ninja',
    ])) {
      return '人物';
    }

    // ── 古董/文物（优先检测）──────────────────────
    if (_matchesAny(labelTexts, [
      'antique', 'vintage', 'artifact', 'ancient', 'relic',
      'museum', 'archaeological', 'excavation',
      'bronze', 'ceramic', 'porcelain', 'jade', 'pottery',
      'calligraphy', 'painting', 'scroll', 'silk',
      'dynasty', 'imperial', 'temple', 'shrine',
    ]) || _hasChineseArtifacts(rawLabels)) {
      return '古董';
    }

    // ── 动物 ──────────────────────────────────────
    if (_matchesAny(labelTexts, [
      'animal', 'dog', 'cat', 'bird', 'fish', 'horse', 'tiger',
      'lion', 'elephant', 'bear', 'rabbit', 'pet',
      'wildlife', 'mammal', 'reptile', 'insect',
      'zoo', 'wild animal', 'pet',
    ])) {
      return '动物';
    }

    // ── 食物 ──────────────────────────────────────
    if (_matchesAny(labelTexts, [
      'food', 'pizza', 'burger', 'cake', 'fruit', 'vegetable',
      'drink', 'coffee', 'rice', 'bread', 'meat', 'sushi',
      'meal', 'cuisine', 'dish', 'noodle', 'soup',
      'dumpling', 'buns', 'seafood',
    ])) {
      return '食物';
    }

    // ── 建筑/场景 ─────────────────────────────────
    if (_matchesAny(labelTexts, [
      'landscape', 'mountain', 'beach', 'forest', 'sky', 'sunset',
      'city', 'street', 'building', 'room', 'nature', 'ocean',
      'tower', 'palace', 'castle', 'temple', 'pagoda', 'bridge',
      'ruins', 'monument', 'architecture', 'skyscraper',
      'garden', 'courtyard', 'alley', 'town',
    ]) || _hasChineseArchitecture(rawLabels)) {
      return '场景';
    }

    // ── 手办/雕像 ─────────────────────────────────
    if (_matchesAny(labelTexts, [
      'toy', 'figure', 'statue', 'model', 'doll',
      'miniature', 'collectible', 'action figure',
      'sculpture', 'bronze statue', 'stone carving',
    ])) {
      return '手办';
    }

    // ── 艺术品 ────────────────────────────────────
    if (_matchesAny(labelTexts, [
      'art', 'artwork', 'illustration', 'drawing', 'sketch',
      'oil painting', 'watercolor', 'poster', 'design',
      'graphic', 'pattern', 'texture',
    ])) {
      return '艺术品';
    }

    // ── 服饰 ──────────────────────────────────────
    if (_matchesAny(labelTexts, [
      'clothing', 'shoe', 'hat', 'glasses', 'bag',
      'fashion', 'apparel', 'garment', 'uniform',
      'helmet', 'crown', 'mask', 'jewelry',
    ])) {
      return '服饰';
    }

    // ── 物品（默认）────────────────────────────────
    return '物品';
  }

  bool _hasChineseArtifacts(List<String> labels) {
    final chineseTerms = [
      '鼎', '青铜', '陶瓷', '瓷器', '玉', '瓷', '陶',
      '书画', '古籍', '碑', '石刻', '铜镜', '钱币',
      '丝绸', '刺绣', '漆器', '珐琅', '景泰蓝',
    ];
    return labels.any((l) => chineseTerms.any((t) => l.contains(t)));
  }

  bool _hasChineseArchitecture(List<String> labels) {
    final archTerms = [
      '塔', '寺', '庙', '殿', '宫', '阙', '楼',
      '亭', '桥', '塔', '观', '院', '府', '城',
      '故宫', '长城', '天坛', '颐和园', '圆明园',
      '孔庙', '武侯祠', '岳阳楼', '黄鹤楼', '滕王阁',
    ];
    return labels.any((l) => archTerms.any((t) => l.contains(t)));
  }

  bool _matchesAny(List<String> values, List<String> candidates) {
    return values.any((v) => candidates.any((c) => v.contains(c)));
  }

  // ═══════════════════════════════════════════════
  // 特征提取 v2（更丰富的属性）
  // ═══════════════════════════════════════════════

  Map<String, dynamic> _extractExtraFeatures(List<ImageLabel> labels) {
    final extra = <String, dynamic>{};
    final labelTexts = labels.map((l) => l.label.toLowerCase()).toList();
    final rawLabels = labels.map((l) => l.label).toList();

    // ── 体型检测 ─────────────────────────────────
    if (labelTexts.any((l) => l.contains('muscle') || l.contains('strong'))) {
      extra['体型'] = '强壮';
    } else if (labelTexts.any((l) =>
        l.contains('thin') || l.contains('slim') || l.contains('small') ||
        l.contains('slim') || l.contains('petite'))) {
      extra['体型'] = '瘦小';
    } else {
      extra['体型'] = '普通';
    }

    // ── 姿态检测 ─────────────────────────────────
    if (labelTexts.any((l) =>
        l.contains('fight') || l.contains('action') || l.contains('sport') ||
        l.contains('war') || l.contains('battle') || l.contains('pose'))) {
      extra['姿态'] = '战斗';
    } else if (labelTexts.any((l) =>
        l.contains('formal') || l.contains('dress') || l.contains('ceremony'))) {
      extra['姿态'] = '正式';
    } else if (labelTexts.any((l) => l.contains('dance') || l.contains('pose'))) {
      extra['姿态'] = '起舞';
    } else {
      extra['姿态'] = '正常';
    }

    // ── 服装检测 ─────────────────────────────────
    if (labelTexts.any((l) =>
        l.contains('uniform') || l.contains('armor') || l.contains('military'))) {
      extra['服装'] = '制服';
    } else if (labelTexts.any((l) =>
        l.contains('kimono') || l.contains('hanfu') || l.contains('traditional') ||
        l.contains('costume') || l.contains('wedding'))) {
      extra['服装'] = '传统服饰';
    } else if (labelTexts.any((l) =>
        l.contains('royal') || l.contains('crown') || l.contains('imperial'))) {
      extra['服装'] = '皇室';
    } else if (labelTexts.any((l) =>
        l.contains('military') || l.contains('knight') || l.contains('samurai'))) {
      extra['服装'] = '铠甲';
    } else if (labelTexts.any((l) =>
        labelTexts.any((l2) => l2.contains('religious') || l2.contains('monk')))) {
      extra['服装'] = '祭祀';
    } else {
      extra['服装'] = '普通';
    }

    // ── 身份标签 ─────────────────────────────────
    if (labelTexts.any((l) =>
        l.contains('king') || l.contains('queen') || l.contains('emperor') ||
        l.contains('royal') || l.contains('imperial'))) {
      extra['身份'] = '国王';
    } else if (labelTexts.any((l) =>
        l.contains('soldier') || l.contains('warrior') || l.contains('general') ||
        l.contains('knight') || l.contains('samurai') || l.contains('ninja'))) {
      extra['身份'] = '武士';
    } else if (labelTexts.any((l) =>
        l.contains('god') || l.contains('deity') || l.contains('angel') ||
        l.contains('demon') || l.contains('dragon'))) {
      extra['身份'] = '神话';
    } else if (labelTexts.any((l) =>
        l.contains('priest') || l.contains('monk') || l.contains('scholar'))) {
      extra['身份'] = '智者';
    }

    // ── 稀有度额外加成 ────────────────────────────
    if (labelTexts.any((l) =>
        l.contains('antique') || l.contains('ancient') || l.contains('vintage'))) {
      extra['稀有'] = true;
    }
    if (labelTexts.any((l) =>
        l.contains('rare') || l.contains('legendary') || l.contains('unique'))) {
      extra['稀有'] = true;
      extra['限量'] = true;
    }
    if (labelTexts.any((l) =>
        l.contains('museum') || l.contains('relic') || l.contains('artifact'))) {
      extra['年份'] = 1000 + (labels.first.confidence * 3000).round();
    }

    // ── 艺术品/手办检测 ──────────────────────────
    if (labelTexts.any((l) =>
        l.contains('toy') || l.contains('figure') || l.contains('doll') ||
        l.contains('action figure') || l.contains('collectible'))) {
      extra['手办'] = true;
      if (labelTexts.any((l) => l.contains('rare') || l.contains('limited'))) {
        extra['限量'] = true;
      }
    }

    // ── 中文文物年份估算 ─────────────────────────
    if (_hasChineseArtifacts(rawLabels)) {
      // 根据标签估算年份
      if (labelTexts.any((l) => l.contains('neolithic') || l.contains('prehistoric'))) {
        extra['年份'] = 5000;
      } else if (labelTexts.any((l) =>
          l.contains('han') || l.contains('tang') || l.contains('song') ||
          l.contains('yuan') || l.contains('ming') || l.contains('qing'))) {
        extra['年份'] = 500;
      } else if (labelTexts.any((l) => l.contains('bronze'))) {
        extra['年份'] = 3000;
      } else {
        extra['年份'] = 200;
      }
    }

    // ── 物品类型 ─────────────────────────────────
    if (labelTexts.any((l) =>
        l.contains('weapon') || l.contains('sword') || l.contains('blade') ||
        l.contains('spear') || l.contains('axe') || l.contains('bow') ||
        l.contains('gun') || l.contains('armor'))) {
      extra['物品类型'] = '武器';
    } else if (labelTexts.any((l) =>
        l.contains('tool') || l.contains('instrument') || l.contains('device'))) {
      extra['物品类型'] = '工具';
    } else if (labelTexts.any((l) =>
        l.contains('food') || l.contains('drink') || l.contains('dish'))) {
      extra['物品类型'] = '食物';
    } else if (labelTexts.any((l) =>
        labelTexts.any((l2) => l2.contains('artifact') || l2.contains('antique')))) {
      extra['物品类型'] = '古董';
    }

    return extra;
  }

  /// 模拟分析（无 ML Kit 或分析失败时使用）
  Future<ImageFeatures> _simulatedAnalysis(String imagePath) async {
    final categories = ['人物', '动物', '物品', '食物', '场景', '古董', '艺术品'];
    final random = Random();

    await Future.delayed(const Duration(milliseconds: 500));

    // 根据路径名尝试判断类型（如果路径包含提示）
    String category = categories[random.nextInt(categories.length)];
    if (imagePath.contains('artifact') || imagePath.contains('antique')) {
      category = '古董';
    } else if (imagePath.contains('food')) {
      category = '食物';
    }

    return ImageFeatures(
      category: category,
      confidence: 0.6 + random.nextDouble() * 0.35,
      extra: {},
    );
  }

  void dispose() {
    _labeler?.close();
  }
}
