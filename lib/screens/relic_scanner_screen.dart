import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/relic_generator.dart';
import '../core/daily_challenge.dart';
import '../core/daily_challenge_manager.dart';
import '../models/relic.dart';
import '../models/card.dart';
import '../providers/card_collection.dart';
import '../providers/user_provider.dart';
import '../services/image_analysis_service.dart';
import '../core/ai_card_generator.dart';
import 'card_detail_screen.dart';

/// 文物扫描界面
/// 扫描真实文物/建筑，生成带历史年限属性的文物卡牌
class RelicScannerScreen extends StatefulWidget {
  const RelicScannerScreen({super.key});

  @override
  State<RelicScannerScreen> createState() => _RelicScannerScreenState();
}

class _RelicScannerScreenState extends State<RelicScannerScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  bool _isScanning = false;
  bool _analysisComplete = false;
  double _scanProgress = 0.0;

  late AnimationController _animationController;
  late Animation<double> _scanLineAnimation;
  late Animation<double> _glowAnimation;

  final ImagePicker _picker = ImagePicker();
  final ImageAnalysisService _analysisService = ImageAnalysisService();
  final RelicGenerator _relicGenerator = RelicGenerator();

  RelicCard? _generatedRelic;
  RelicBoost? _challengeBoost;
  ImageFeatures? _features;
  final DailyChallengeManager challengeManager = DailyChallengeManager();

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
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // 获取今日挑战加成
    final challengeManager = DailyChallengeManager();
    _challengeBoost = challengeManager.getBoost();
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

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) await _processImage(image.path);
    } catch (e) {
      _showError('无法读取图片');
    }
  }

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

  Future<void> _processImage(String imagePath) async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _analysisComplete = false;
      _generatedRelic = null;
    });

    // 扫描动画
    for (int i = 0; i <= 100; i += 3) {
      await Future.delayed(const Duration(milliseconds: 25));
      if (mounted) {
        setState(() { _scanProgress = i / 100; });
      }
    }

    try {
      _features = await _analysisService.analyzeImage(imagePath);
    } catch (e) {
      _features = ImageFeatures(
        category: '物品',
        confidence: 0.75,
        extra: {},
      );
    }

    // 生成文物卡牌
    try {
      // 检查是否匹配挑战主题
      RelicBoost? boost;
      if (_challengeBoost != null && _features != null) {
        final label = _features!.label ?? '';
        if (challengeManager.matchesTheme(label)) {
          boost = _challengeBoost;
        }
      }

      final relic = await _relicGenerator.generateFromImage(imagePath, _features!, challengeBoost: boost);
      _generatedRelic = relic;
    } catch (e) {
      debugPrint('Relic generation error: $e');
    }

    if (mounted) {
      setState(() {
        _isScanning = false;
        _analysisComplete = true;
      });
    }
  }

  void _saveCard() {
    if (_generatedRelic == null) return;

    // 检查制作次数
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (!userProvider.useCardCredit()) {
      _showError('制作次数不足，请前往商店购买');
      return;
    }

    final gameCard = _generatedRelic!.toGameCard();

    final collection = Provider.of<CardCollection>(context, listen: false);
    collection.addCard(gameCard);

    // 更新每日挑战进度
    final challengeManager = DailyChallengeManager();
    if (_challengeBoost != null && _features != null) {
      final label = _features!.label ?? '';
      if (challengeManager.matchesTheme(label)) {
        challengeManager.addProgress(25);
        _showSuccess('🎯 挑战进度 +25！');
      }
    }

    _showSuccess('「${_generatedRelic!.name}」已加入收藏！');

    setState(() {
      _analysisComplete = false;
      _generatedRelic = null;
      _scanProgress = 0.0;
    });
  }

  void _viewCardDetail() {
    if (_generatedRelic == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => CardDetailScreen(card: _generatedRelic!.toGameCard()),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: const Color(0xFF8B0000)),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: const Color(0xFF2E7D32)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Stack(
        children: [
          // 相机/背景
          _buildCameraLayer(),

          // 扫描/分析界面
          if (_isScanning || _analysisComplete)
            _buildOverlay(),

          // 顶部信息栏
          _buildTopBar(),

          // 底部操作栏
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildCameraLayer() {
    if (_cameraController != null && _cameraController!.value.isInitialized) {
      return SizedBox.expand(
        child: CameraPreview(_cameraController!),
      );
    }
    return Container(
      color: const Color(0xFF1A1208),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.museum, color: Color(0xFFD4AF37), size: 80),
            SizedBox(height: 20),
            Text('正在初始化相机...',
                style: TextStyle(color: Color(0xFFD4AF37))),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Container(
          color: Colors.black.withOpacity(0.6),
          child: _analysisComplete
              ? _buildResultPanel()
              : _buildScanningAnimation(),
        );
      },
    );
  }

  Widget _buildScanningAnimation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 扫描框
        Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            border: Border.all(
              color: Color(0xFFD4AF37).withAlpha((255 * _glowAnimation.value).toInt()),
              width: 3,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              // 四角装饰
              ..._buildCornerDecorations(),
              // 扫描线
              Positioned(
                top: _scanLineAnimation.value * 260,
                left: 10,
                right: 10,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color(0xFFD4AF37),
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFD4AF37).withAlpha(150),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        // 进度文字
        Text(
          '鉴定中... ${(_scanProgress * 100).toInt()}%',
          style: const TextStyle(
            color: Color(0xFFD4AF37),
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          '识别文物特征',
          style: TextStyle(color: Colors.white54, fontSize: 14),
        ),
      ],
    );
  }

  List<Widget> _buildCornerDecorations() {
    const size = 20.0;
    const thickness = 3.0;
    const color = Color(0xFFD4AF37);
    return [
      // 左上
      Positioned(top: 0, left: 0,
        child: Container(width: size, height: thickness, color: color)),
      Positioned(top: 0, left: 0,
        child: Container(width: thickness, height: size, color: color)),
      // 右上
      Positioned(top: 0, right: 0,
        child: Container(width: size, height: thickness, color: color)),
      Positioned(top: 0, right: 0,
        child: Container(width: thickness, height: size, color: color)),
      // 左下
      Positioned(bottom: 0, left: 0,
        child: Container(width: size, height: thickness, color: color)),
      Positioned(bottom: 0, left: 0,
        child: Container(width: thickness, height: size, color: color)),
      // 右下
      Positioned(bottom: 0, right: 0,
        child: Container(width: size, height: thickness, color: color)),
      Positioned(bottom: 0, right: 0,
        child: Container(width: thickness, height: size, color: color)),
    ];
  }

  Widget _buildResultPanel() {
    final relic = _generatedRelic;
    if (relic == null) {
      return const Center(
        child: Text('生成失败，请重试', style: TextStyle(color: Colors.white)),
      );
    }

    final eraColor = _eraColor(relic.era);
    final civColor = _civilizationColor(relic.civilization);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // 文物卡预览
          Container(
            width: 320,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  eraColor.withAlpha(200),
                  const Color(0xFF1A1208),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: eraColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: eraColor.withAlpha(80),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                // 年代标签
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: eraColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    ' ${relic.era.label}遗珍 ',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // 文物名
                Text(
                  relic.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                // 年限
                Text(
                  '距今约 ${relic.ageYears} 年',
                  style: TextStyle(
                    color: eraColor,
                    fontSize: 14,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                // 文物类型
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildBadge(relic.relicType.label, const Color(0xFF8B7355)),
                    const SizedBox(width: 8),
                    _buildBadge(relic.civilization.label, civColor),
                  ],
                ),
                if (relic.dynasty != null) ...[
                  const SizedBox(height: 8),
                  _buildBadge(relic.dynasty!, const Color(0xFFB8860B)),
                ],
                const SizedBox(height: 12),
                // 描述
                Text(
                  relic.description,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                // 属性条
                _buildStatBar('❤️ HP', relic.toGameCard().stats.hp, eraColor),
                _buildStatBar('⚔️ 攻击', relic.toGameCard().stats.attack, eraColor),
                _buildStatBar('🛡️ 防御', relic.toGameCard().stats.defense, eraColor),
                _buildStatBar('✨ 效果', relic.toGameCard().stats.effect, eraColor),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 挑战加成提示
          if (_challengeBoost != null)
            Container(
              width: 320,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1B5E20).withAlpha(150),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green, width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _challengeBoost!.description,
                      style: const TextStyle(color: Colors.greenAccent, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // 操作按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 重新扫描
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _analysisComplete = false;
                  _generatedRelic = null;
                }),
                icon: const Icon(Icons.refresh, color: Color(0xFFD4AF37)),
                label: const Text('重试',
                    style: TextStyle(color: Color(0xFFD4AF37))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFD4AF37)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
              const SizedBox(width: 16),
              // 查看详情
              OutlinedButton.icon(
                onPressed: _viewCardDetail,
                icon: const Icon(Icons.info_outline, color: Colors.white70),
                label: const Text('详情',
                    style: TextStyle(color: Colors.white70)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white54),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
              const SizedBox(width: 16),
              // 保存
              ElevatedButton.icon(
                onPressed: _saveCard,
                icon: const Icon(Icons.add),
                label: const Text('收藏'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(100),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatBar(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ),
          Expanded(
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (value / 500).clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 30,
            child: Text('$value', style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // 返回
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            const Expanded(
              child: Text(
                '📜 文物鉴定',
                style: TextStyle(
                  color: Color(0xFFD4AF37),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            // 相册
            IconButton(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(30, 20, 30, 40),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withAlpha(200),
            ],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // 扫描按钮
            GestureDetector(
              onTap: _isScanning ? null : _captureAndScan,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD4AF37), width: 4),
                  color: Colors.black.withAlpha(100),
                ),
                child: Center(
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFD4AF37),
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.black, size: 30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _eraColor(RelicEra era) {
    switch (era) {
      case RelicEra.ancient:
        return const Color(0xFFFFD700);
      case RelicEra.prehistoric:
        return const Color(0xFFD4AF37);
      case RelicEra.classical:
        return const Color(0xFFC0C0C0);
      case RelicEra.medieval:
        return const Color(0xFFCD7F32);
      case RelicEra.earlyModern:
        return const Color(0xFF8B7355);
      case RelicEra.modern:
        return const Color(0xFF696969);
    }
  }

  Color _civilizationColor(Civilization civ) {
    switch (civ) {
      case Civilization.chinese:
        return const Color(0xFFDC143C);
      case Civilization.egyptian:
        return const Color(0xFFFFD700);
      case Civilization.greek:
        return const Color(0xFF4169E1);
      case Civilization.roman:
        return const Color(0xFF8B0000);
      case Civilization.mesopotamian:
        return const Color(0xFF8B4513);
      case Civilization.indian:
        return const Color(0xFFFF6600);
      case Civilization.persian:
        return const Color(0xFF00CED1);
      case Civilization.japanese:
        return const Color(0xFFFFB6C1);
      case Civilization.korean:
        return const Color(0xFF87CEEB);
      case Civilization.western:
        return const Color(0xFF778899);
    }
  }
}
