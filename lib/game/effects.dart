import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'procedural_sounds.dart';

/// 通用粒子效果工厂
/// 提供各种战斗相关的粒子特效
class BattleEffects {
  static final Random _random = Random();

  /// 攻击命中粒子
  static Particle generateHitParticles(Color color) {
    return ParticleGenerator(
      lifespan: 0.4,
      count: 12,
      speed: 150,
      spread: pi * 2,
      colors: [color, color.withAlpha(180), Colors.white],
      size: 6,
    );
  }

  /// 卡牌部署入场粒子（光芒四射）
  static Particle generateDeployParticles(Color rarityColor) {
    return ParticleGenerator(
      lifespan: 0.6,
      count: 20,
      speed: 200,
      spread: pi * 2,
      colors: [rarityColor, Colors.white, rarityColor.withAlpha(200)],
      size: 8,
    );
  }

  /// 死亡爆炸粒子
  static Particle generateDeathParticles(Color cardColor) {
    return ParticleGenerator(
      lifespan: 0.8,
      count: 25,
      speed: 180,
      spread: pi * 2,
      colors: [cardColor, Colors.grey, Colors.black87],
      size: 10,
    );
  }

  /// 直线攻击轨迹粒子（突进效果）
  static Particle generateAttackTrail(Color color) {
    return LinearParticleGenerator(
      lifespan: 0.3,
      count: 8,
      speed: 600,
      colors: [color, color.withAlpha(150), Colors.transparent],
      size: 12,
    );
  }

  /// 治疗/恢复粒子（向上漂浮）
  static Particle generateHealParticles() {
    return FloatUpParticleGenerator(
      lifespan: 1.0,
      count: 15,
      speed: 80,
      spread: pi * 0.4,
      colors: [Colors.green, Colors.lightGreen, Colors.white],
      size: 8,
    );
  }

  /// 护盾获得粒子
  static Particle generateShieldParticles() {
    return FloatUpParticleGenerator(
      lifespan: 0.4,
      count: 10,
      speed: 60,
      spread: pi * 0.3,
      colors: [Colors.blue, Colors.cyan, Colors.lightBlueAccent],
      size: 7,
    );
  }

  /// 暴击粒子（红色十字闪电）
  static Particle generateCritParticles() {
    return ParticleGenerator(
      lifespan: 0.5,
      count: 16,
      speed: 250,
      spread: pi * 2,
      colors: [Colors.red, Colors.orange, Colors.yellow, Colors.white],
      size: 5,
    );
  }
}

/// 标准粒子生成器
class BattleParticleGenerator extends Particle {
  final double lifespan;
  final int count;
  final double speed;
  final double spread;
  final List<Color> colors;
  final double size;
  final Random _random = Random();

  BattleParticleGenerator({
    required this.lifespan,
    required this.count,
    required this.speed,
    required this.spread,
    required this.colors,
    required this.size,
  }) : super(lifespan: lifespan);

  @override
  List<Particle> generate() {
    return List.generate(count, (_) => _SingleParticle(
      lifespan: lifespan,
      speed: speed + _random.nextDouble() * speed * 0.5,
      angle: _random.nextDouble() * spread - spread / 2,
      color: colors[_random.nextInt(colors.length)],
      size: size + _random.nextDouble() * size * 0.5,
    ));
  }
}

/// @deprecated use BattleParticleGenerator
typedef ParticleGenerator = BattleParticleGenerator;

/// 单个粒子
class _SingleParticle extends Particle {
  final double speed;
  final double angle;
  final Color color;
  final double _size;
  final double _initialLifespan;

  _SingleParticle({
    required double lifespan,
    required this.speed,
    required this.angle,
    required this.color,
    required double size,
  }) : _size = size,
       _initialLifespan = lifespan,
       super(lifespan: lifespan);

  @override
  void render(Canvas canvas) {
    final progress = 1 - (lifespan / _initialLifespan);
    final currentSize = _size * (1 - progress * 0.7);
    final opacity = (1 - progress).clamp(0.0, 1.0);

    final paint = Paint()
      ..color = color.withAlpha((opacity * 255).round())
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final offset = Vector2(
      cos(angle) * speed * (1 - progress),
      sin(angle) * speed * (1 - progress),
    );

    canvas.drawCircle(
      Offset(offset.x, offset.y),
      currentSize,
      paint,
    );
  }
}

/// 线性轨迹粒子（攻击突进）
class LinearParticleGenerator extends Particle {
  final double lifespan;
  final int count;
  final double speed;
  final List<Color> colors;
  final double size;
  final Random _random = Random();

  LinearParticleGenerator({
    required this.lifespan,
    required this.count,
    required this.speed,
    required this.colors,
    required this.size,
  });

  @override
  List<Particle> generate() {
    return List.generate(count, (_) => _LinearParticle(
      lifespan: lifespan,
      speed: speed,
      color: colors[_random.nextInt(colors.length)],
      size: size,
      offsetFraction: _ / count,
    ));
  }
}

class _LinearParticle extends Particle {
  final double speed;
  final Color color;
  final double _size;
  final double offsetFraction;
  final double _initialLifespan;

  _LinearParticle({
    required double lifespan,
    required this.speed,
    required this.color,
    required double size,
    required this.offsetFraction,
  }) : _size = size,
       _initialLifespan = lifespan,
       super(lifespan: lifespan);

  @override
  void render(Canvas canvas) {
    final progress = 1 - (lifespan / _initialLifespan);
    final currentSize = _size * (1 - progress * 0.8);
    final opacity = (1 - progress).clamp(0.0, 1.0);

    // 沿 X 轴正方向移动
    final xPos = (_size * 3) * (progress - offsetFraction).clamp(0.0, 1.0);
    final yPos = sin(progress * pi) * 10; // 轻微弧线

    final paint = Paint()
      ..color = color.withAlpha((opacity * 255).round())
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawCircle(
      Offset(xPos, yPos),
      currentSize,
      paint,
    );
  }
}

/// 向上漂浮粒子（治疗/护盾）
class FloatUpParticleGenerator extends Particle {
  final double lifespan;
  final int count;
  final double speed;
  final double spread;
  final List<Color> colors;
  final double size;
  final Random _random = Random();

  FloatUpParticleGenerator({
    required this.lifespan,
    required this.count,
    required this.speed,
    required this.spread,
    required this.colors,
    required this.size,
  });

  @override
  List<Particle> generate() {
    return List.generate(count, (_) => _FloatUpParticle(
      lifespan: lifespan,
      speed: speed + _random.nextDouble() * speed * 0.3,
      angle: -pi / 2 + (_random.nextDouble() - 0.5) * spread,
      color: colors[_random.nextInt(colors.length)],
      size: size,
    ));
  }
}

class _FloatUpParticle extends Particle {
  final double speed;
  final double angle;
  final Color color;
  final double _size;
  final double _initialLifespan;

  _FloatUpParticle({
    required double lifespan,
    required this.speed,
    required this.angle,
    required this.color,
    required double size,
  }) : _size = size,
       _initialLifespan = lifespan,
       super(lifespan: lifespan);

  @override
  void render(Canvas canvas) {
    final progress = 1 - (lifespan / _initialLifespan);
    final currentSize = _size * (0.3 + progress * 0.7);
    final opacity = (1 - progress).clamp(0.0, 1.0);

    final paint = Paint()
      ..color = color.withAlpha((opacity * 255).round())
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final offset = Vector2(
      cos(angle) * speed * progress * 0.3,
      -speed * progress,
    );

    canvas.drawCircle(
      Offset(offset.x, offset.y),
      currentSize,
      paint,
    );
  }
}

/// 稀有度对应粒子颜色
extension RarityColorExt on int {
  Color get rarityParticleColor {
    switch (this) {
      case 0: return const Color(0xFF9E9E9E); // N
      case 1: return const Color(0xFF2196F3); // R
      case 2: return const Color(0xFF9C27B0); // SR
      case 3: return const Color(0xFFFF9800); // SSR
      case 4: return const Color(0xFFFFD700); // UR
      default: return Colors.white;
    }
  }
}

// ════════════════════════════════════════════════════════════════════════════
// 战斗音效管理器
// 音效文件存放于 assets/sounds/ 目录
// ════════════════════════════════════════════════════════════════════════════

/// 战斗音效枚举
enum BattleSound {
  deploy('deploy.wav'),
  attack('attack.wav'),
  hit('hit.wav'),
  crit('crit.wav'),
  death('death.wav'),
  victory('victory.wav'),
  defeat('defeat.wav'),
  click('click.wav'),
  heal('heal.wav'),
  shield('shield.wav'),
  deploy_spell('deploy_spell.wav');

  final String filename;
  const BattleSound(this.filename);

  String get path => 'assets/sounds/$filename';
}

/// 战斗音效管理器
/// 使用 flame_audio 播放音效，支持程序化音效降级
class BattleSoundManager {
  static final BattleSoundManager _instance = BattleSoundManager._internal();
  factory BattleSoundManager() => _instance;
  BattleSoundManager._internal();

  bool _initialized = false;
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _proceduralFallbackInitialized = false;

  // 程序化音效生成器
  final _procedural = ProceduralSoundGenerator();

  // 缓存的程序化音效文件路径
  final Map<BattleSound, String> _cachedProceduralPaths = {};

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  void setMusicEnabled(bool enabled) {
    _musicEnabled = enabled;
  }

  /// 切换音效（静音/取消静音）
  void toggle() {
    _soundEnabled = !_soundEnabled;
  }

  /// 播放指定音效
  /// 优先使用 assets/sounds/*.wav 文件
  /// 文件缺失时使用程序化生成的 WAV fallback
  void play(BattleSound sound) {
    if (!_soundEnabled) return;
    try {
      // 先尝试直接播放 MP3 文件
      _playAssetSound(sound.path);
    } catch (_) {
      // 文件不存在时，使用程序化音效作为降级
      _playProceduralSound(sound);
    }
  }

  /// 尝试播放 assets 目录下的音效文件
  void _playAssetSound(String path) async {
    try {
      await FlameAudio.play(path, volume: 0.8);
    } catch (_) {
      // 文件不存在或加载失败，抛出异常触发 fallback
      throw Exception('Asset not found: $path');
    }
  }

  /// 播放程序化生成的音效
  /// 首次使用时生成 WAV 并缓存到 app documents 目录
  void _playProceduralSound(BattleSound sound) async {
    try {
      final cachePath = await _getOrCreateProceduralSound(sound);
      if (cachePath != null) {
        await FlameAudio.play(cachePath, volume: 0.8);
      }
    } catch (_) {
      // 完全静默降级
    }
  }

  /// 获取或创建程序化音效缓存文件
  Future<String?> _getOrCreateProceduralSound(BattleSound sound) async {
    if (_cachedProceduralPaths.containsKey(sound)) {
      return _cachedProceduralPaths[sound];
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      final soundsDir = Directory('${dir.path}/sounds');
      if (!await soundsDir.exists()) {
        await soundsDir.create(recursive: true);
      }

      final filePath = '${soundsDir.path}/${sound.filename.replaceAll('.mp3', '.wav')}';
      final file = File(filePath);

      if (!await file.exists()) {
        // 生成并保存程序化音效
        final bytes = _generateProceduralWav(sound);
        await file.writeAsBytes(bytes);
      }

      _cachedProceduralPaths[sound] = filePath;
      return filePath;
    } catch (_) {
      return null;
    }
  }

  /// 根据 BattleSound 类型生成对应的程序化 WAV
  Uint8List _generateProceduralWav(BattleSound sound) {
    switch (sound) {
      case BattleSound.attack:
        return _procedural.generateAttackSound();
      case BattleSound.hit:
        return _procedural.generateHitSound();
      case BattleSound.deploy:
        return _procedural.generateDeploySound();
      case BattleSound.crit:
        return _procedural.generateCritSound();
      case BattleSound.death:
        return _procedural.generateDeathSound();
      case BattleSound.victory:
        return _procedural.generateVictorySound();
      case BattleSound.defeat:
        return _procedural.generateDefeatSound();
      case BattleSound.click:
        return _procedural.generateClickSound();
      case BattleSound.heal:
        return _procedural.generateHealSound();
      case BattleSound.shield:
        return _procedural.generateShieldSound();
      case BattleSound.deploy_spell:
        return _procedural.generateDeploySound();
    }
  }

  /// 播放元素属性攻击音效（基于元素类型）
  void playElementAttack(String element) {
    if (!_soundEnabled) return;
    // 元素音效暂时使用通用程序化音效
    // 正式版可替换为 assets/sounds/element_{element}.wav
    _playProceduralElementSound(element);
  }

  void _playProceduralElementSound(String element) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final soundsDir = Directory('${dir.path}/sounds');
      final filePath = '${soundsDir.path}/element_$element.wav';
      final file = File(filePath);

      if (!await file.exists()) {
        final bytes = _procedural.generateElementSound(element);
        if (!await soundsDir.exists()) {
          await soundsDir.create(recursive: true);
        }
        await file.writeAsBytes(bytes);
      }

      await FlameAudio.play(filePath, volume: 0.7);
    } catch (_) {
      // 静默降级
    }
  }

  /// 预生成所有程序化音效（首次启动时调用）
  /// 避免首次播放时的延迟
  Future<void> pregenerateAllSounds() async {
    for (final sound in BattleSound.values) {
      await _getOrCreateProceduralSound(sound);
    }
  }
}

/// 全局音效管理器实例（可在 FlameGame 初始化时替换为真实实例）
BattleSoundManager get battleSounds => BattleSoundManager();

/// 播放战斗相关音效（快捷方法）
extension BattleSoundManagerPlay on BattleSoundManager {
  void playDeploy() => play(BattleSound.deploy);
  void playAttack() => play(BattleSound.attack);
  void playHit() => play(BattleSound.hit);
  void playCrit() => play(BattleSound.crit);
  void playDeath() => play(BattleSound.death);
  void playVictory() => play(BattleSound.victory);
  void playDefeat() => play(BattleSound.defeat);
  void playHeal() => play(BattleSound.heal);
  void playShield() => play(BattleSound.shield);
  void playClick() => play(BattleSound.click);
}

// ════════════════════════════════════════════════════════════════════════════
// SSR/UR 召唤演出动画（SNAP风格）
// 4阶段：能量聚集(30%)→旋转蓄力(40%)→爆发闪光(20%)→冲击波(10%)
// ════════════════════════════════════════════════════════════════════════════

/// 召唤演出动画阶段
enum SummonStage {
  energyGather,  // 阶段1：能量聚集
  spinCharge,    // 阶段2：旋转蓄力
  flashBurst,    // 阶段3：闪光爆发
  shockwave,     // 阶段4：冲击波扩散
}

/// SSR/UR 召唤演出组件
/// 挂在 FlameGame 上播放
class SummonAnimationComponent extends Component {
  final Vector2 cardPosition;    // 卡牌中心位置
  final bool isUR;               // true=UR(1.6s), false=SSR(1.2s)
  final Color rarityColor;       // 稀有度对应颜色
  final VoidCallback? onComplete; // 动画完成回调

  // 动画状态
  double _elapsed = 0;
  double get _duration => isUR ? 1.6 : 1.2;
  double get _progress => (_elapsed / _duration).clamp(0.0, 1.0);
  SummonStage get _stage {
    if (_progress < 0.30) return SummonStage.energyGather;
    if (_progress < 0.70) return SummonStage.spinCharge;
    if (_progress < 0.90) return SummonStage.flashBurst;
    return SummonStage.shockwave;
  }

  // 粒子系统
  final List<_SummonParticle> _particles = [];
  final int _particleCount;
  final Random _random = Random();

  // 能量球
  double _energyBallRadius = 0;
  double _spinAngle = 0;
  double _flashOpacity = 0;
  double _shockwaveRadius = 0;
  double _shockwaveOpacity = 0;

  SummonAnimationComponent({
    required this.cardPosition,
    this.isUR = false,
    required this.rarityColor,
    this.onComplete,
  }) : _particleCount = isUR ? 40 : 28;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // 初始化粒子（围绕中心随机分布）
    for (int i = 0; i < _particleCount; i++) {
      final angle = _random.nextDouble() * pi * 2;
      final distance = 80 + _random.nextDouble() * 120;
      _particles.add(_SummonParticle(
        startPos: Vector2(
          cardPosition.x + cos(angle) * distance,
          cardPosition.y + sin(angle) * distance,
        ),
        color: rarityColor.withAlpha(200 + _random.nextInt(55)),
        size: (isUR ? 8.0 : 6.0) + _random.nextDouble() * 4,
        delay: _random.nextDouble() * 0.15,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    // 更新能量球半径（阶段1缩小，阶段2稳定，阶段3消失）
    if (_stage == SummonStage.energyGather) {
      _energyBallRadius = 60 * (1 - _progress / 0.30);
    } else if (_stage == SummonStage.spinCharge) {
      _energyBallRadius = 0;
      _spinAngle += dt * 15;
    } else if (_stage == SummonStage.flashBurst) {
      _flashOpacity = ((_progress - 0.70) / 0.20).clamp(0.0, 1.0);
    } else if (_stage == SummonStage.shockwave) {
      _shockwaveRadius = ((_progress - 0.90) / 0.10 * 300).clamp(0.0, 300.0);
      _shockwaveOpacity = (1 - (_progress - 0.90) / 0.10).clamp(0.0, 1.0);
    }

    // 更新粒子位置
    for (final p in _particles) {
      p.update(dt, _progress, cardPosition);
    }

    if (_progress >= 1.0) {
      onComplete?.call();
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // 阶段1：能量聚集（粒子向中心收缩）
    if (_stage == SummonStage.energyGather) {
      _renderEnergyGather(canvas);
    }

    // 阶段2：旋转蓄力（粒子绕中心旋转）
    if (_stage == SummonStage.spinCharge || _stage == SummonStage.flashBurst) {
      _renderSpinCharge(canvas);
    }

    // 阶段2-3：中心能量球发光
    if (_stage == SummonStage.spinCharge) {
      _renderEnergyBall(canvas);
    }

    // 阶段3：白色闪光爆发
    if (_stage == SummonStage.flashBurst) {
      _renderFlashBurst(canvas);
    }

    // 阶段4：冲击波扩散
    if (_stage == SummonStage.shockwave) {
      _renderShockwave(canvas);
    }
  }

  void _renderEnergyGather(Canvas canvas) {
    final progress = _progress / 0.30;
    for (final p in _particles) {
      if (p.delay > _progress * 0.30) continue;
      final paint = Paint()
        ..color = p.color.withAlpha(((1 - progress * 0.5) * 255).round())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(p.currentPos(_progress, cardPosition).toOffset(), p.size * (1 - progress * 0.5), paint);
    }
  }

  void _renderSpinCharge(Canvas canvas) {
    for (final p in _particles) {
      final paint = Paint()
        ..color = p.color.withAlpha(220)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      final pos = p.currentPos(_progress, cardPosition);
      canvas.drawCircle(pos.toOffset(), p.size * 0.7, paint);
    }
  }

  void _renderEnergyBall(Canvas canvas) {
    // 外发光
    for (int i = 3; i >= 0; i--) {
      final glowPaint = Paint()
        ..color = rarityColor.withAlpha((40 - i * 10).clamp(0, 255))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, (i + 1) * 6.0);
      canvas.drawCircle(cardPosition.toOffset(), 30 + i * 8, glowPaint);
    }
    // 中心亮斑
    final corePaint = Paint()..color = Colors.white.withAlpha(230);
    canvas.drawCircle(cardPosition.toOffset(), 15, corePaint);
  }

  void _renderFlashBurst(Canvas canvas) {
    final opacity = _flashOpacity;
    // 全屏白光
    final flashPaint = Paint()
      ..color = Colors.white.withAlpha((opacity * 200).round())
      ..blendMode = BlendMode.srcOver;
    canvas.drawRect(
      Rect.fromCenter(center: cardPosition.toOffset(), width: 300, height: 300),
      flashPaint,
    );
    // 放射状光芒
    for (int i = 0; i < 12; i++) {
      final angle = i * pi / 6 + _spinAngle * 0.5;
      final rayLength = 80 + opacity * 60;
      final rayPaint = Paint()
        ..color = rarityColor.withAlpha((opacity * 255 * 0.7).round())
        ..strokeWidth = 4 * opacity
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        cardPosition.toOffset(),
        Offset(
          cardPosition.x + cos(angle) * rayLength,
          cardPosition.y + sin(angle) * rayLength,
        ),
        rayPaint,
      );
    }
  }

  void _renderShockwave(Canvas canvas) {
    if (_shockwaveRadius <= 0) return;
    // 外圈
    final outerPaint = Paint()
      ..color = rarityColor.withAlpha((_shockwaveOpacity * 180).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8 * _shockwaveOpacity;
    canvas.drawCircle(cardPosition.toOffset(), _shockwaveRadius, outerPaint);
    // 内圈
    final innerPaint = Paint()
      ..color = Colors.white.withAlpha((_shockwaveOpacity * 100).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * _shockwaveOpacity;
    canvas.drawCircle(cardPosition.toOffset(), _shockwaveRadius * 0.7, innerPaint);
  }
}

class _SummonParticle {
  final Vector2 startPos;
  final Color color;
  final double size;
  final double delay;

  _SummonParticle({
    required this.startPos,
    required this.color,
    required this.size,
    required this.delay,
  });

  Vector2 currentPos(double progress, Vector2 center) {
    // 阶段1：向中心聚集
    if (progress < 0.30) {
      final t = progress / 0.30;
      final eased = 1 - pow(1 - t, 3); // ease-out cubic
      return Vector2(
        startPos.x + (center.x - startPos.x) * eased,
        startPos.y + (center.y - startPos.y) * eased,
      );
    }
    // 阶段2：在中心周围旋转
    final angle = atan2(startPos.y - center.y, startPos.x - center.x);
    final dist = 15.0 + size * 0.5;
    return Vector2(
      center.x + cos(angle) * dist,
      center.y + sin(angle) * dist,
    );
  }

  void update(double dt, double progress, Vector2 center) {
    // 粒子位置由 currentPos 实时计算
  }
}

// ════════════════════════════════════════════════════════════════════════════
// 全力一击视觉特效（SNAP加倍适配）
// 触发时：金色闪电边框 + 全屏震屏 + 己方卡牌金色描边
// ════════════════════════════════════════════════════════════════════════════

/// 全力一击激活时的金色闪电边框特效
class FullPowerStrikeBorder extends Component with HasGameRef {
  final double duration;
  double _elapsed = 0;
  final Random _random = Random();
  final List<_LightningBolt> _bolts = [];

  FullPowerStrikeBorder({this.duration = 0.5});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // 生成8条闪电 bolts（上下左右各2条）
    for (int i = 0; i < 8; i++) {
      _bolts.add(_LightningBolt(
        side: i ~/ 2,
        index: i % 2,
        seed: _random.nextInt(99999),
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final progress = (_elapsed / duration).clamp(0.0, 1.0);
    final opacity = 1.0 - progress * 0.3; // 渐隐
    final screenSize = game.size;

    for (final bolt in _bolts) {
      bolt.render(canvas, screenSize, opacity, progress);
    }
  }
}

class _LightningBolt {
  final int side;   // 0=top, 1=bottom, 2=left, 3=right
  final int index;  // 同侧的第几条
  final int seed;

  _LightningBolt({required this.side, required this.index, required this.seed});

  void render(Canvas canvas, Vector2 screenSize, double opacity, double progress) {
    final rng = Random(seed);
    final path = Path();
    double startX, startY, endX, endY;

    // 上下边：从左到右或从右到左
    // 左右边：从上到下或从下到上
    switch (side) {
      case 0: // 上边
        startX = index == 0 ? 0.0 : screenSize.x * 0.5;
        startY = 0;
        endX = index == 0 ? screenSize.x * 0.5 : screenSize.x;
        endY = 0;
        break;
      case 1: // 下边
        startX = index == 0 ? screenSize.x : screenSize.x * 0.5;
        startY = screenSize.y;
        endX = index == 0 ? screenSize.x * 0.5 : 0;
        endY = screenSize.y;
        break;
      case 2: // 左边
        startX = 0;
        startY = index == 0 ? 0.0 : screenSize.y * 0.5;
        endX = 0;
        endY = index == 0 ? screenSize.y * 0.5 : screenSize.y;
        break;
      case 3: // 右边
        startX = screenSize.x;
        startY = index == 0 ? screenSize.y : screenSize.y * 0.5;
        endX = screenSize.x;
        endY = index == 0 ? screenSize.y * 0.5 : 0;
        break;
      default:
        return;
    }

    // 生成锯齿路径
    final segments = 6;
    path.moveTo(startX, startY);
    for (int i = 1; i < segments; i++) {
      final t = i / segments;
      final baseX = startX + (endX - startX) * t;
      final baseY = startY + (endY - startY) * t;
      // 垂直于边的偏移
      final perpX = side < 2 ? (rng.nextDouble() - 0.5) * 20 : 0;
      final perpY = side >= 2 ? (rng.nextDouble() - 0.5) * 20 : 0;
      path.lineTo(baseX + perpX, baseY + perpY);
    }
    path.lineTo(endX, endY);

    // 绘制金色闪电
    final glowPaint = Paint()
      ..color = const Color(0xFFFFD700).withAlpha((opacity * 180).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, glowPaint);

    // 白色核心
    final corePaint = Paint()
      ..color = Colors.white.withAlpha((opacity * 220).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, corePaint);
  }
}
