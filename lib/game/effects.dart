import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';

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
      lifespan: 0.7,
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
class ParticleGenerator extends Particle {
  final double lifespan;
  final int count;
  final double speed;
  final double spread;
  final List<Color> colors;
  final double size;

  ParticleGenerator({
    required this.lifespan,
    required this.count,
    required this.speed,
    required this.spread,
    required this.colors,
    required this.size,
  });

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

/// 单个粒子
class _SingleParticle extends Particle {
  final double speed;
  final double angle;
  final Color color;
  final double _size;

  _SingleParticle({
    required double lifespan,
    required this.speed,
    required this.angle,
    required this.color,
    required double size,
  }) : _size = size,
       super(
         lifespan: lifespan,
         isFromGenerator: true,
       );

  @override
  void render(Canvas canvas) {
    final progress = 1 - (lifespan / initialLifespan);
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

  _LinearParticle({
    required double lifespan,
    required this.speed,
    required this.color,
    required double size,
    required this.offsetFraction,
  }) : _size = size,
       super(lifespan: lifespan, isFromGenerator: true);

  @override
  void render(Canvas canvas) {
    final progress = 1 - (lifespan / initialLifespan);
    final currentSize = _size * (1 - progress * 0.8);
    final opacity = (1 - progress).clamp(0.0, 1.0);

    // 沿 X 轴正方向移动
    final xPos = (size * 3) * (progress - offsetFraction).clamp(0.0, 1.0);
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

  _FloatUpParticle({
    required double lifespan,
    required this.speed,
    required this.angle,
    required this.color,
    required double size,
  }) : _size = size,
       super(lifespan: lifespan, isFromGenerator: true);

  @override
  void render(Canvas canvas) {
    final progress = 1 - (lifespan / initialLifespan);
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
  deploy('deploy.mp3'),
  attack('attack.mp3'),
  hit('hit.mp3'),
  crit('crit.mp3'),
  death('death.mp3'),
  victory('victory.mp3'),
  defeat('defeat.mp3'),
  click('click.mp3'),
  heal('heal.mp3'),
  shield('shield.mp3'),
  deploy_spell('deploy_spell.mp3');

  final String filename;
  const BattleSound(this.filename);

  String get path => 'assets/sounds/$filename';
}

/// 战斗音效管理器
/// 使用 flame_audio 播放音效，支持静音降级
class BattleSoundManager {
  static final BattleSoundManager _instance = BattleSoundManager._internal();
  factory BattleSoundManager() => _instance;
  BattleSoundManager._internal();

  bool _initialized = false;
  bool _soundEnabled = true;
  bool _musicEnabled = true;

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
  /// 音效文件不存在时静默失败，不影响游戏流程
  void play(BattleSound sound) {
    if (!_soundEnabled) return;
    try {
      _playSound(sound.path);
    } catch (e) {
      // 音效文件不存在时静默失败
    }
  }

  void _playSound(String path) async {
    // 使用 flame_audio 播放
    // flame_audio 会在首次播放前自动初始化
    try {
      // ignore: depend_on_referenced_packages
      final player = await FlameAudio.play(path, volume: 0.8);
      // 短音效播放完自动释放
    } catch (_) {
      // Provider 未安装或文件缺失，静默降级
    }
  }

  /// 播放战斗相关音效（快捷方法）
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

/// 全局音效管理器实例（可在 FlameGame 初始化时替换为真实实例）
BattleSoundManager get battleSounds => BattleSoundManager();
