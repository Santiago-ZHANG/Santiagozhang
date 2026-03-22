import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../core/ai_card_generator.dart';

/// 图像分析服务
/// 使用 Google ML Kit 进行设备端图像识别
class ImageAnalysisService {
  ImageLabeler? _labeler;

  ImageAnalysisService() {
    _initLabeler();
  }

  void _initLabeler() {
    final options = ImageLabelerOptions(confidenceThreshold: 0.5);
    _labeler = ImageLabeler(options: options);
  }

  /// 分析图片并返回特征
  Future<ImageFeatures> analyzeImage(String imagePath) async {
    if (_labeler == null) {
      // Fallback to simulated analysis
      return _simulatedAnalysis(imagePath);
    }

    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final labels = await _labeler!.processImage(inputImage);

      if (labels.isEmpty) {
        return _simulatedAnalysis(imagePath);
      }

      // 找最高置信度标签
      labels.sort((a, b) => b.confidence.compareTo(a.confidence));
      final topLabel = labels.first;

      // 映射到游戏类别
      final category = _mapLabelToCategory(topLabel.label);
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

  /// 将 ML Kit 标签映射到游戏类别
  String _mapLabelToCategory(String label) {
    final lowerLabel = label.toLowerCase();

    // 人物
    if (_matchesAny(lowerLabel, [
      'person', 'human', 'man', 'woman', 'child', 'boy', 'girl',
      'people', 'face', 'selfie', 'portrait',
    ])) {
      return '人物';
    }

    // 动物
    if (_matchesAny(lowerLabel, [
      'animal', 'dog', 'cat', 'bird', 'fish', 'horse', 'tiger',
      'lion', 'elephant', 'bear', 'rabbit', 'pet',
    ])) {
      return '动物';
    }

    // 食物
    if (_matchesAny(lowerLabel, [
      'food', 'pizza', 'burger', 'cake', 'fruit', 'vegetable',
      'drink', 'coffee', 'rice', 'bread', 'meat', 'sushi',
    ])) {
      return '食物';
    }

    // 场景
    if (_matchesAny(lowerLabel, [
      'landscape', 'mountain', 'beach', 'forest', 'sky', 'sunset',
      'city', 'street', 'building', 'room', 'nature', 'ocean',
    ])) {
      return '场景';
    }

    // 物品/手办
    if (_matchesAny(lowerLabel, [
      'toy', 'figure', 'statue', 'artifact', 'electronics',
      'phone', 'computer', 'car', 'bicycle', 'book', 'bag',
      'clothing', 'shoe', 'hat', 'glasses',
    ])) {
      return '物品';
    }

    return '物品';
  }

  bool _matchesAny(String value, List<String> candidates) {
    return candidates.any((c) => value.contains(c));
  }

  Map<String, dynamic> _extractExtraFeatures(List<ImageLabel> labels) {
    final extra = <String, dynamic>{};
    final labelTexts = labels.map((l) => l.label.toLowerCase()).toList();

    // 检测体型/外观
    if (labelTexts.any((l) => l.contains('muscle') || l.contains('strong'))) {
      extra['体型'] = '强壮';
    } else if (labelTexts.any((l) =>
        l.contains('thin') || l.contains('slim') || l.contains('small'))) {
      extra['体型'] = '瘦小';
    }

    // 检测姿态
    if (labelTexts.any((l) =>
        l.contains('fight') ||
        l.contains('action') ||
        l.contains('sport'))) {
      extra['姿态'] = '战斗';
    }

    // 检测限量/稀有
    if (labelTexts.any((l) =>
        l.contains('antique') ||
        l.contains('vintage') ||
        l.contains('rare'))) {
      extra['稀有'] = true;
    }

    return extra;
  }

  /// 模拟分析（无 ML Kit 时使用）
  Future<ImageFeatures> _simulatedAnalysis(String imagePath) async {
    // 模拟基于随机选择的分析结果
    // 实际使用时 ML Kit 识别真实物体
    final categories = ['人物', '动物', '物品', '食物', '场景'];
    final random = Random();

    await Future.delayed(const Duration(milliseconds: 500));

    return ImageFeatures(
      category: categories[random.nextInt(categories.length)],
      confidence: 0.6 + random.nextDouble() * 0.35,
      extra: {},
    );
  }

  void dispose() {
    _labeler?.close();
  }
}
