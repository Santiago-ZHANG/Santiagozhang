import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/ai_card_generator.dart';
import '../core/achievement_system.dart';
import '../models/card.dart';
import '../providers/card_collection.dart';
import '../providers/user_provider.dart';
import '../services/image_analysis_service.dart';
import '../widgets/card_widget.dart';

/// 龙珠 Scouter 扫描仪界面
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  bool _isScanning = false;
  bool _scanComplete = false;
  double _scanProgress = 0.0;
  ImageFeatures? _detectedFeatures;
  late AnimationController _animationController;
  late Animation<double> _scanLineAnimation;
  final ImagePicker _picker = ImagePicker();
  final ImageAnalysisService _analysisService = ImageAnalysisService();

  @override
  void initState() {
    super.initState();
    _initCamera();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scanLineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _cameraController = CameraController(
          cameras.first,
          ResolutionPreset.high,
          enableAudio: false,
        );
        await _cameraController!.initialize();
        if (mounted) setState(() {});
      }
    } catch (e) {
      debugPrint('Camera error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _animationController.dispose();
    _analysisService.dispose();
    super.dispose();
  }

  /// 从相册选择图片
  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        await _processImage(image.path);
      }
    } catch (e) {
      _showError('无法读取图片');
    }
  }

  /// 拍照识别
  Future<void> _captureAndScan() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      _showError('相机不可用');
      return;
    }

    try {
      final XFile photo = await _cameraController!.takePicture();
      await _processImage(photo.path);
    } catch (e) {
      _showError('拍照失败');
    }
  }

  /// 处理图片并生成卡牌
  Future<void> _processImage(String imagePath) async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanComplete = false;
    });

    // 模拟扫描进度
    for (int i = 0; i <= 100; i += 5) {
      await Future.delayed(const Duration(milliseconds: 30));
      if (mounted) {
        setState(() {
          _scanProgress = i / 100;
        });
      }
    }

    // 分析图片
    try {
      _detectedFeatures = await _analysisService.analyzeImage(imagePath);
    } catch (e) {
      _detectedFeatures = ImageFeatures(
        category: '人物',
        confidence: 0.75,
        extra: {},
      );
    }

    if (mounted) {
      setState(() {
        _isScanning = false;
        _scanComplete = true;
      });
    }
  }

  /// 生成并保存卡牌
  void _generateAndSaveCard() {
    if (_detectedFeatures == null) return;

    // 检查用户次数
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (!userProvider.useCardCredit()) {
      _showError('制作次数不足，请前往商店购买');
      return;
    }

    final features = _detectedFeatures!;
    // 获取当前卡牌数量作为新卡的序号（用于决定可用机制）
    final collection = Provider.of<CardCollection>(context, listen: false);
    final cardIndex = collection.totalCards;

    // 构建收藏统计，用于多样性控制
    Map<String, int> collectionStats = {
      'total': cardIndex,
      'ssr': collection.countByRarity(CardRarity.ssr),
      'ur': collection.countByRarity(CardRarity.ur),
      'type_unit': collection.filterByType(CardType.unit).length,
      'type_spell': collection.filterByType(CardType.spell).length,
      'type_equip': collection.filterByType(CardType.equip).length,
      'type_env': collection.filterByType(CardType.env).length,
      'type_ritual': collection.filterByType(CardType.ritual).length,
      'type_counter': collection.filterByType(CardType.counter).length,
      'type_continuous': collection.filterByType(CardType.continuous).length,
    };

    final card = AICardGenerator.generateCard(
      name: _buildCardName(features),
      imageUrl: '', // 暂时为空，后续可存储图片
      features: features,
      cardIndex: cardIndex,
      collectionStats: collectionStats,
    );

    // 保存到收藏
    collection.addCard(card);

    // 触发收集成就
    _checkCollectionAchievements(card, context);

    // 显示卡牌预览弹窗
    if (mounted) {
      _showCardPreviewDialog(context, card);
    }

    setState(() {
      _isScanning = false;
      _scanComplete = false;
      _scanProgress = 0.0;
      _detectedFeatures = null;
    });
  }

  void _checkCollectionAchievements(GameCard card, BuildContext context) {
    try {
      final manager = Provider.of<AchievementManager>(context, listen: false);
      // 收集数量成就（基于当前收藏总数）
      manager.increment('collect_10', amount: 1);
      manager.increment('collect_50', amount: 1);
      manager.increment('collect_100', amount: 1);
      // 扫描次数
      manager.increment('scan_50');
      // 稀有度成就
      if (card.rarity == CardRarity.ssr) {
        manager.increment('first_ssr');
      } else if (card.rarity == CardRarity.ur) {
        manager.increment('first_ur');
      }
    } catch (_) {
      // AchievementManager not available - ignore
    }
  }

  void _showCardPreviewDialog(BuildContext context, GameCard card) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.amber, size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    '卡牌生成成功！',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // 卡牌预览
              CardWidget(
                card: card,
                showKeywords: true,
                showDescription: true,
              ),
              const SizedBox(height: 16),
              // 稀有度说明
              _RarityBanner(rarity: card.rarity),
              const SizedBox(height: 16),
              // 操作按钮
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        // 继续扫描
                        setState(() {
                          _scanComplete = false;
                          _scanProgress = 0.0;
                          _detectedFeatures = null;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white54,
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('继续扫描'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('前往收藏',
                          style: TextStyle(color: Colors.black)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RarityBanner extends StatelessWidget {
  final CardRarity rarity;

  const _RarityBanner({required this.rarity});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (rarity) {
      case CardRarity.n:
        color = Colors.grey;
        label = '普通';
      case CardRarity.r:
        color = Colors.blue;
        label = '稀有';
      case CardRarity.sr:
        color = Colors.purple;
        label = '超稀有';
      case CardRarity.ssr:
        color = Colors.orange;
        label = '典藏';
      case CardRarity.ur:
        color = const Color(0xFFFFD700);
        label = '限定';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.stars, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _buildCardName(ImageFeatures features) {
    final category = features.category;
    final names = {
      '人物': ['战士', '英雄', '勇士', '侠客', '骑士'],
      '动物': ['灵兽', '异兽', '战宠', '灵宠', '野兽'],
      '物品': ['神器', '秘宝', '奇物', '灵器', '宝物'],
      '食物': ['灵丹', '仙酿', '美食', '灵果', '珍馐'],
      '场景': ['秘境', '圣域', '洞天', '福地', '险境'],
    };

    final categoryNames = names[category] ?? names['物品']!;
    final random = Random();
    return '${categoryNames[random.nextInt(categoryNames.length)]}${random.nextInt(900) + 100}号';
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 相机预览
          if (_cameraController != null &&
              _cameraController!.value.isInitialized)
            SizedBox.expand(
              child: CameraPreview(_cameraController!),
            )
          else
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, color: Colors.white54, size: 80),
                  SizedBox(height: 20),
                  Text(
                    '相机加载中...',
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ),

          // 扫描覆盖层
          if (_isScanning || _scanComplete)
            AnimatedBuilder(
              animation: _scanLineAnimation,
              builder: (context, child) {
                return CustomPaint(
                  painter: ScouterOverlayPainter(
                    progress: _scanLineAnimation.value,
                    scanProgress: _scanProgress,
                  ),
                  child: Container(),
                );
              },
            ),

          // 扫描结果
          if (_scanComplete && _detectedFeatures != null)
            _buildScanResult(),

          // 顶部 UI
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                const Spacer(),
                if (!_scanComplete) _buildBottomControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const Text(
            '能量探测仪',
            style: TextStyle(
              color: Color(0xFF00FF41),
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          IconButton(
            onPressed: _pickFromGallery,
            icon: const Icon(Icons.photo_library, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          // 扫描进度
          if (_isScanning) ...[
            Text(
              '扫描中... ${(_scanProgress * 100).toInt()}%',
              style: const TextStyle(
                color: Color(0xFF00FF41),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                value: _scanProgress,
                backgroundColor: Colors.white24,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Color(0xFF00FF41)),
              ),
            ),
          ],

          // 扫描按钮
          if (!_isScanning) ...[
            GestureDetector(
              onTap: _captureAndScan,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00FF41), Color(0xFF00D9FF)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00FF41).withOpacity(0.5),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.radar,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '对准物体开始扫描',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScanResult() {
    final features = _detectedFeatures!;
    final color = _getCategoryColor(features.category);

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.9),
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 识别结果
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: color, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        '识别为「${features.category}」',
                        style: TextStyle(
                          color: color,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '置信度: ${(features.confidence * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 操作按钮
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _scanComplete = false;
                        _scanProgress = 0.0;
                        _detectedFeatures = null;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('重新扫描',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _generateAndSaveCard,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('生成卡牌',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case '人物':
        return Colors.red;
      case '动物':
        return Colors.orange;
      case '物品':
        return Colors.blue;
      case '食物':
        return Colors.green;
      case '场景':
        return Colors.purple;
      default:
        return Colors.cyan;
    }
  }
}

/// 龙珠 HUD 扫描覆盖层绘制器
class ScouterOverlayPainter extends CustomPainter {
  final double progress;
  final double scanProgress;

  ScouterOverlayPainter({required this.progress, required this.scanProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) * 0.3;

    // 绘制扫描框
    final framePaint = Paint()
      ..color = const Color(0xFF00FF41).withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final cornerLen = 30.0;

    // 四个角
    void drawCorner(Offset topLeft, Offset bottomLeft, Offset topRight) {
      canvas.drawLine(topLeft,
          Offset(topLeft.dx, topLeft.dy + cornerLen), framePaint);
      canvas.drawLine(topLeft,
          Offset(topLeft.dx + cornerLen, topLeft.dy), framePaint);
    }

    drawCorner(rect.topLeft, rect.bottomLeft, rect.topRight);
    canvas.drawLine(Offset(rect.right, rect.top + cornerLen),
        rect.topRight, framePaint);
    canvas.drawLine(
        Offset(rect.right - cornerLen, rect.top), rect.topRight, framePaint);
    canvas.drawLine(Offset(rect.left, rect.bottom - cornerLen),
        rect.bottomLeft, framePaint);
    canvas.drawLine(Offset(rect.left + cornerLen, rect.bottom),
        rect.bottomLeft, framePaint);
    canvas.drawLine(Offset(rect.right - cornerLen, rect.bottom),
        rect.bottomRight, framePaint);
    canvas.drawLine(Offset(rect.right, rect.bottom - cornerLen),
        rect.bottomRight, framePaint);

    // 扫描线
    if (scanProgress < 1.0) {
      final scanY = rect.top + (rect.height * progress);
      final gradient = Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x0000FF41),
            Color(0xFF00FF41),
            Color(0x0000FF41),
          ],
        ).createShader(Rect.fromLTRB(rect.left, scanY, rect.right, scanY + 10))
        ..strokeWidth = 2;

      canvas.drawLine(Offset(rect.left, scanY), Offset(rect.right, scanY), gradient);

      // 发光效果
      final glow = Paint()
        ..color = const Color(0xFF00FF41).withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawLine(
          Offset(rect.left, scanY), Offset(rect.right, scanY), glow);
    }

    // 中心目标
    final targetPaint = Paint()
      ..color = const Color(0xFF00FF41).withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, 20, targetPaint);
    canvas.drawCircle(center, 10, targetPaint);

    // 战斗力数字（Scouter 风格）
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'POWER',
        style: TextStyle(
          color: Color(0xFF00FF41),
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 4,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, rect.top - 40),
    );

    final numPainter = TextPainter(
      text: TextSpan(
        text: '${(scanProgress * 9999).toInt()}',
        style: const TextStyle(
          color: Color(0xFF00FF41),
          fontSize: 32,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    numPainter.layout();
    numPainter.paint(
      canvas,
      Offset(center.dx - numPainter.width / 2, rect.top - 20),
    );
  }

  @override
  bool shouldRepaint(covariant ScouterOverlayPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.scanProgress != scanProgress;
  }
}
