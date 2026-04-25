import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/particles.dart' hide ParticleGenerator;
import 'package:flutter/material.dart';
import '../core/battle_system.dart';
import '../models/card.dart';
import 'effects.dart';

/// Flame 战场游戏核心
/// 负责渲染 3 线路战场、单位移动、攻击动画、特效粒子
class FlameBattleGame extends FlameGame with TapCallbacks {
  final BattleSystem battleSystem;
  /// 性能模式：粒子数减半，关闭呼吸动画（中低端设备）
  bool performanceMode = false;

  FlameBattleGame({required this.battleSystem, this.performanceMode = false});

  // 组件引用
  final Map<String, CardSprite> _cardSprites = {};
  List<LaneComponent>? _playerLanes;
  List<LaneComponent>? _enemyLanes;
  HealthBarComponent? _playerHealthBar;
  HealthBarComponent? _enemyHealthBar;
  ManaDisplayComponent? _manaDisplay;

  // ─── 屏幕震动 ─────────────────────────────────────────────────────────
  double _shakeIntensity = 0;
  double _shakeDuration = 0;
  double _shakeElapsed = 0;

  // 颜色主题
  static const playerLaneColor = Color(0xFF1A73E8);
  static const enemyLaneColor = Color(0xFFEA4335);
  static const laneDividerColor = Color(0xFF5F6368);

  @override
  Color backgroundColor() => const Color(0xFF1C1C2E);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildBattlefield();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _processEvents();
    _updateShake(dt);
  }

  // ════════════════════════════════════════════════════════════════════════
  // 屏幕震动
  // ════════════════════════════════════════════════════════════════════════

  /// 触发屏幕震动 [intensity]幅度(像素) [duration]持续时间(秒)
  void triggerShake({double intensity = 8, double duration = 0.3}) {
    if (intensity > _shakeIntensity) {
      _shakeIntensity = intensity;
      _shakeDuration = duration;
      _shakeElapsed = 0;
    }
  }

  /// 触发胜利庆祝特效（金色粒子雨）
  /// 性能模式：粒子数从60减半到30
  void triggerVictoryEffect() {
    // 屏幕金闪
    add(_ScreenFlash(color: const Color(0xFFFFD700).withAlpha(40), duration: 0.4));
    // 金色粒子雨
    final count = performanceMode ? 30 : 60;
    for (int i = 0; i < count; i++) {
      Future.delayed(Duration(milliseconds: i * 30), () {
        final x = Random().nextDouble() * size.x;
        add(_ScreenFlash(
          color: const Color(0xFFFFD700).withAlpha(30),
          duration: 0.3,
        ));
        add(_VictoryParticle(
          position: Vector2(x, -10),
          velocity: Vector2((Random().nextDouble() - 0.5) * 100, 150 + Random().nextDouble() * 100),
        ));
      });
    }
    triggerShake(intensity: 15, duration: 0.5);
  }

  /// 触发失败特效（灰色粒子）
  /// 性能模式：减弱效果
  void triggerDefeatEffect() {
    add(_ScreenFlash(color: Colors.black.withAlpha(performanceMode ? 40 : 80), duration: 0.5));
    triggerShake(intensity: performanceMode ? 3 : 6, duration: 0.6);
  }

  void _updateShake(double dt) {
    if (_shakeDuration <= 0) return;
    _shakeElapsed += dt;
    if (_shakeElapsed >= _shakeDuration) {
      _shakeDuration = 0;
      _shakeIntensity = 0;
      return;
    }
    final progress = _shakeElapsed / _shakeDuration;
    final currentIntensity = _shakeIntensity * (1 - progress);
    final rnd = Random();
    camera.viewfinder.zoom = 1.0 + sin(_shakeElapsed * 60) * currentIntensity * 0.003;
  }

  Vector2 get shakeOffset {
    if (_shakeDuration <= 0) return Vector2.zero();
    final progress = _shakeElapsed / _shakeDuration;
    final currentIntensity = _shakeIntensity * (1 - progress);
    final rnd = Random();
    return Vector2(
      (rnd.nextDouble() * 2 - 1) * currentIntensity,
      (rnd.nextDouble() * 2 - 1) * currentIntensity,
    );
  }

  /// 每帧处理战斗事件队列
  void _processEvents() {
    final events = battleSystem.drainEvents();
    for (final event in events) {
      _handleBattleEvent(event);
    }
    // 每帧都同步一次卡牌状态
    _syncFieldCards();
  }

  void _handleBattleEvent(BattleEvent event) {
    switch (event.type) {
      case 'deploy':
        _playDeployEffect(event);
        break;
      case 'attack':
        _playAttackAnimation(event);
        break;
      case 'directHit':
        _playDirectHitEffect(event);
        break;
      case 'death':
        _playDeathEffect(event);
        break;
      case 'damage':
        _playDamageNumber(event);
        break;
      case 'heal':
        _playHealEffect(event);
        break;
      case 'shield':

  // Static color helpers (mirrors CardSprite methods for use in FlameBattleGame context)
  static Color rarityColor(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.ur: return const Color(0xFFE040FB);
      case CardRarity.ssr: return const Color(0xFFFFD700);
      case CardRarity.sr: return const Color(0xFF9C27B0);
      case CardRarity.r: return const Color(0xFF4A90D9);
      case CardRarity.n: return const Color(0xFF888888);
    }
  }

  static Color getElementParticleColor(String element) {
    switch (element) {
      case 'fire': return const Color(0xFFFF6B35);
      case 'water': return const Color(0xFF4A90D9);
      case 'wood': return const Color(0xFF7CB342);
      case 'thunder': return const Color(0xFF9C27B0);
      case 'light': return const Color(0xFFFFD700);
      case 'dark': return const Color(0xFF6A1B9A);
      case 'earth': return const Color(0xFF8D6E63);
      default: return const Color(0xFFFFD700);
    }
  }
        _playShieldEffect(event);
        break;
      case 'fullPowerStrike':
        // 全力一击视觉特效：金色闪电边框 + 全屏震屏
        add(FullPowerStrikeBorder(duration: 0.5));
        triggerShake(intensity: 12, duration: 0.6);
        add(_ScreenFlash(
          color: const Color(0xFFFFD700).withAlpha(50),
          duration: 0.3,
        ));
        break;
    }
  }

  void _playDeployEffect(BattleEvent event) {
    battleSounds.playDeploy();
    final sprite = _cardSprites[event.attackerId];
    if (sprite != null) {
      final rarity = sprite.battleCard.card.rarity;

      // SSR/UR 触发专属召唤演出（SNAP风格能量聚集→爆发）
      if (rarity == CardRarity.ssr || rarity == CardRarity.ur) {
        add(SummonAnimationComponent(
          cardPosition: sprite.absoluteCenter.clone(),
          isUR: rarity == CardRarity.ur,
          rarityColor: _FlameBattleGame.rarityColor(rarity),
          onComplete: () {
            // 召唤演出完成后才显示卡牌入场
            sprite.playDeployAnimation();
          },
        ));
        // 短暂延迟后显示入场动画
        return;
      }

      sprite.playDeployAnimation();
      // 部署粒子特效（性能模式减半）
      _addParticleEffect(
        sprite.absoluteCenter,
        _deployParticleColor(sprite.battleCard.card.rarity),
        ParticleGenerator(
          lifespan: 0.4,
          count: performanceMode ? 10 : 20,
          speed: 200,
          spread: pi * 2,
          colors: [
            _rarityColor(sprite.battleCard.card.rarity),
            Colors.white,
            _rarityColor(sprite.battleCard.card.rarity).withAlpha(200),
          ],
          size: 8,
        ),
      );
    }
  }

  void _playAttackAnimation(BattleEvent event) async {
    battleSounds.playAttack();
    final attacker = _cardSprites[event.attackerId];
    if (attacker == null) return;

    // 计算目标槽位置
    final targetSlotPos = _slotPosition(
      event.targetLane ?? 0,
      event.targetSlot ?? 0,
      isPlayer: !event.isPlayerAttacking,
    );

    // 突进动画（非阻塞）- 三阶段蓄力突进回弹
    final isCrit = event.extra['isCrit'] == true;
    attacker.animateAttackTo(targetSlotPos, isCrit: isCrit);

    // 添加攻击光线轨迹（攻击线和光效）
    // 元素着色：fire红/water蓝/wood绿/earth棕/thunder紫/light金/dark紫黑
    final beamColor = _getElementBeamColor(attacker.battleCard.card, isCrit, event.isPlayerAttacking);
    add(AttackBeam(
      start: attacker.absoluteCenter,
      end: targetSlotPos,
      color: beamColor,
      isCrit: isCrit,
    ));

    // 暴击时屏幕闪白
    if (isCrit) {
      add(_ScreenFlash(color: Colors.white.withAlpha(60), duration: 0.15));
    }

    // 延迟后在目标位置播放命中特效
    await Future.delayed(const Duration(milliseconds: 50));

    // 命中特效（粒子颜色随攻击者元素变化）
    final target = _cardSprites[event.targetId];
    final particleColor = getElementParticleColor(attacker.battleCard.card, event.isPlayerAttacking);

    if (target != null) {
      final isCrit = event.extra['isCrit'] == true;
      final elemMult = event.extra['elementMultiplier'] as double? ?? 1.0;
      target.playHitEffect(isCrit: isCrit);
      target.showDamageNumber(
        event.damage,
        isCrit: isCrit,
        elementMultiplier: elemMult,
      );
      // 命中粒子
      _addParticleEffect(
        target.absolutePosition,
        particleColor,
        _makeHitParticles(particleColor, isCrit: isCrit),
      );
      // 暴击特殊音效
      if (isCrit) {
        battleSounds.playCrit();
      } else {
        battleSounds.playHit();
      }
    } else {
      // 直击基地：更强震动
      triggerShake(intensity: 18, duration: 0.45);
      _addParticleEffect(targetSlotPos, particleColor, _makeHitParticles(particleColor));
    }

    // 所有攻击都触发轻度震动
    triggerShake(intensity: 4, duration: 0.12);
  }

  Vector2 _slotPosition(int lane, int slot, {required bool isPlayer}) {
    final laneWidth = size.x / 3;
    final laneX = lane * laneWidth;
    final laneY = isPlayer ? size.y * 0.35 : size.y * 0.55;
    return Vector2(laneX + slot * 90.0 + 10, laneY + 30);
  }

  void _playDirectHitEffect(BattleEvent event) {
    final targetPos = Vector2(
      (event.targetLane ?? 1) * size.x / 3 + size.x / 6,
      event.isPlayerAttacking ? size.y * 0.05 : size.y * 0.95,
    );
    final attacker = _cardSprites[event.attackerId];
    final isCrit = event.extra['isCrit'] == true;
    if (attacker != null) {
      attacker.animateAttackTo(targetPos, isCrit: isCrit);
    }

    final particleColor = event.isPlayerAttacking
        ? const Color(0xFFFF5722)
        : const Color(0xFF2196F3);

    triggerShake(intensity: 20, duration: 0.5);
    _addParticleEffect(targetPos, particleColor, _makeHitParticles(particleColor));
  }

  void _playHealEffect(BattleEvent event) {
    battleSounds.playHeal();
    // 治疗效果：在对应生命值条上方显示绿色数字+粒子
    final healthBar = event.isPlayerAttacking
        ? _playerHealthBar
        : _enemyHealthBar;
    if (healthBar != null) {
      final pos = healthBar.position + Vector2(healthBar.size.x / 2, 0);
      // 显示 +数字 文字特效
      add(HealText(
        healAmount: event.damage ?? 5,
        position: Vector2(pos.x - 15, pos.y - 20),
      ));
      // 保留粒子特效
      add(_HealParticleComponent(position: pos, healAmount: event.damage ?? 5));
    }
  }

  void _playShieldEffect(BattleEvent event) {
    battleSounds.playShield();
    // 护盾效果：在对应生命值条上方显示蓝色◇数字+粒子
    final healthBar = event.isPlayerAttacking
        ? _playerHealthBar
        : _enemyHealthBar;
    if (healthBar != null) {
      final pos = healthBar.position + Vector2(healthBar.size.x / 2, 0);
      // 显示 ◇+数字 文字特效
      add(ShieldText(
        shieldAmount: event.damage ?? 10,
        position: Vector2(pos.x - 15, pos.y - 20),
      ));
      // 保留粒子特效
      add(_ShieldParticleComponent(position: pos));
    }
  }

  void _playDeathEffect(BattleEvent event) {
    battleSounds.playDeath();
    final target = _cardSprites[event.targetId];
    if (target != null) {
      target.playDeathAnimation();
      // 紫色闪电弧特效
      if (true) {
        add(_DeathLightningBolt(sprite: target));
      }
      // 死亡粒子（紫黑红白四色飘散）
      _addParticleEffect(
        target.absolutePosition,
        _rarityColor(target.battleCard.card.rarity),
        _makeDeathParticles(),
      );
      triggerShake(intensity: 6, duration: 0.18);
    }
  }

  void _playDamageNumber(BattleEvent event) {
    final target = _cardSprites[event.targetId];
    target?.showDamageNumber(event.damage);
  }

  /// 受击粒子（支持暴击增强版）
  /// 性能模式：粒子数减半
  Particle _makeHitParticles(Color color, {bool isCrit = false}) {
    final perf = performanceMode;
    return ParticleGenerator(
      lifespan: isCrit ? 0.6 : 0.4,
      count: isCrit ? (perf ? 12 : 25) : (perf ? 6 : 12),
      speed: isCrit ? 250 : 150,
      spread: pi * 2,
      colors: isCrit
          ? [color, Colors.yellow, Colors.white, const Color(0xFFFFD700)]
          : [Colors.red, Colors.orange, Colors.white],
      size: isCrit ? 10 : 6,
    );
  }

  /// 死亡：紫黑红白四色飘散（性能模式减半）
  Particle _makeDeathParticles() {
    final perf = performanceMode;
    return ParticleGenerator(
      lifespan: 0.8,
      count: perf ? 12 : 25,
      speed: 180,
      spread: pi * 2,
      colors: [Colors.purple, const Color(0xFF1A0A2E), Colors.redAccent, Colors.white],
      size: 10,
    );
  }

  Color _deployParticleColor(CardRarity rarity) => _FlameBattleGame.rarityColor(rarity);

  void _addParticleEffect(Vector2 position, Color color, Particle particle) {
    add(ParticleSystemComponent(
      position: position,
      particle: particle,
    ));
  }

  void _buildBattlefield() {
    // 3 条玩家线路 (底部)
    _playerLanes = List.generate(3, (i) {
      return LaneComponent(
        laneIndex: i,
        isPlayer: true,
        width: size.x / 3,
        height: size.y * 0.35,
        position: Vector2(i * size.x / 3, size.y * 0.55),
      )..addToParent(this);
    });

    // 3 条敌方线路 (顶部)
    _enemyLanes = List.generate(3, (i) {
      return LaneComponent(
        laneIndex: i,
        isPlayer: false,
        width: size.x / 3,
        height: size.y * 0.35,
        position: Vector2(i * size.x / 3, size.y * 0.10),
      )..addToParent(this);
    });

    // 道路分隔线
    for (int i = 1; i < 3; i++) {
      add(LineComponent(
        from: Vector2(i * size.x / 3, size.y * 0.10),
        to: Vector2(i * size.x / 3, size.y * 0.90),
        color: laneDividerColor.withAlpha(100),
        strokeWidth: 1,
      ));
    }

    // 法力水晶显示
    _manaDisplay = ManaDisplayComponent(
      position: Vector2(size.x - 80, size.y * 0.45),
      mana: battleSystem.playerMana,
    )..addToParent(this);

    // 生命值条
    _playerHealthBar = HealthBarComponent(
      position: Vector2(20, size.y - 40),
      currentHp: battleSystem.playerHealth,
      maxHp: 30,
      isPlayer: true,
    )..addToParent(this);

    _enemyHealthBar = HealthBarComponent(
      position: Vector2(20, 10),
      currentHp: battleSystem.enemyHealth,
      maxHp: 30,
      isPlayer: false,
    )..addToParent(this);

    // 同步现有卡牌
    _syncFieldCards();
  }

  /// 同步战场卡牌状态到 Flame 组件
  void _syncFieldCards() {
    // 清理已消失的卡牌
    final activeIds = <String>{};
    for (int lane = 0; lane < 3; lane++) {
      for (final bc in battleSystem.playerField[lane]) {
        if (bc != null) activeIds.add(bc.card.id);
      }
      for (final bc in battleSystem.enemyField[lane]) {
        if (bc != null) activeIds.add(bc.card.id);
      }
    }
    _cardSprites.keys.toList().forEach((id) {
      if (!activeIds.contains(id)) {
        _cardSprites[id]!.removeFromParent();
        _cardSprites.remove(id);
      }
    });

    // 添加/更新卡牌
    for (int lane = 0; lane < 3; lane++) {
      _syncLane(
        battleSystem.playerField[lane],
        _playerLanes![lane],
        lane,
        isPlayer: true,
      );
      _syncLane(
        battleSystem.enemyField[lane],
        _enemyLanes![lane],
        lane,
        isPlayer: false,
      );
    }

    // 更新血量和法力
    _playerHealthBar?.updateHp(battleSystem.playerHealth,
        newShield: battleSystem.playerShield);
    _enemyHealthBar?.updateHp(battleSystem.enemyHealth,
        newShield: battleSystem.enemyShield);
    _manaDisplay?.updateMana(battleSystem.playerMana);
  }

  void _syncLane(
    List<BattleCard?> lane,
    LaneComponent laneComp,
    int laneIndex, {
    required bool isPlayer,
  }) {
    final occupiedPositions = <int>{};

    for (int slot = 0; slot < lane.length; slot++) {
      final bc = lane[slot];
      if (bc == null || !bc.isAlive) continue;
      occupiedPositions.add(slot);

      final cardId = bc.card.id;
      if (_cardSprites.containsKey(cardId)) {
        // 更新位置和状态
        _cardSprites[cardId]!.updateBattleCard(bc);
        _cardSprites[cardId]!.targetSlot = slot;
      } else {
        // 新增卡牌
        final sprite = CardSprite(
          battleCard: bc,
          laneIndex: laneIndex,
          slot: slot,
          isPlayerCard: isPlayer,
          onTap: (String cardId, int laneIndex) => _onCardTapped(cardId, laneIndex),
        );
        _cardSprites[cardId] = sprite;
        laneComp.add(sprite);
      }
    }

    // 同步线路占领状态
    final isOwned = isPlayer
        ? battleSystem.playerLanes[laneIndex]
        : battleSystem.enemyLanes[laneIndex];
    laneComp.setOwned(isOwned);
  }

  void _onCardTapped(String cardId, int lane) {
    _cardSprites.values.forEach((s) => s.isSelected = false);
    _cardSprites[cardId]?.isSelected = true;
  }

  /// 执行攻击动画
  Future<void> playAttackAnimation({
    required String attackerId,
    required int targetLane,
    required bool targetIsPlayer,
    required int targetSlot,
  }) async {
    final attacker = _cardSprites[attackerId];
    if (attacker == null) return;

    final targetLaneComp =
        targetIsPlayer ? _playerLanes![targetLane] : _enemyLanes![targetLane];
    final targetSprite = targetLaneComp.children
        .whereType<CardSprite>()
        .where((s) => s.slot == targetSlot)
        .firstOrNull;

    final targetPos = targetSprite?.position ?? targetLaneComp.position;

    attacker.animateAttackTo(targetPos);

    await Future.delayed(const Duration(milliseconds: 50));

    if (targetSprite != null) {
      targetSprite.playHitEffect();
    }
  }

  /// 刷新战场显示
  void refresh() {
    _syncFieldCards();
  }
}

// ---------------------------------------------------------------------------
// 攻击光线轨迹
// ---------------------------------------------------------------------------


/// 攻击光线轨迹组件 - 攻击时在攻击者和目标之间绘制一条发光轨迹
class AttackBeam extends PositionComponent {
  final Vector2 start;
  final Vector2 end;
  final Color color;
  final bool isCrit;
  double _elapsed = 0;
  final double duration;

  AttackBeam({
    required this.start,
    required this.end,
    required this.color,
    this.isCrit = false,
    this.duration = 0.25,
  }) : super(position: start, size: Vector2(2000, 60));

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
    final t = (_elapsed / duration).clamp(0.0, 1.0);
    // 光线从起点向终点扩展
    final currentEnd = Vector2(
      lerp(start.x, end.x, t),
      lerp(start.y, end.y, t),
    );

    // 外发光
    final outerPaint = Paint()
      ..color = color.withAlpha(((1 - t) * 100).round())
      ..strokeWidth = isCrit ? 18 : 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawLine(start.toOffset(), currentEnd.toOffset(), outerPaint);

    // 中间亮线
    final midPaint = Paint()
      ..color = color.withAlpha(((1 - t) * 200).round())
      ..strokeWidth = isCrit ? 6 : 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start.toOffset(), currentEnd.toOffset(), midPaint);

    // 核心白线
    final corePaint = Paint()
      ..color = Colors.white.withAlpha(((1 - t) * 180).round())
      ..strokeWidth = isCrit ? 2.5 : 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start.toOffset(), currentEnd.toOffset(), corePaint);

    // 暴击时的附加十字闪光
    if (isCrit && t > 0.3 && t < 0.8) {
      final alpha = ((1 - (t - 0.3) / 0.5) * 150).round();
      final cp = Paint()
        ..color = Colors.yellow.withAlpha(alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(currentEnd.toOffset(), 20, cp);
    }
  }

  static double lerp(double a, double b, double t) => a + (b - a) * t;
}

// 卡牌精灵组件
// ---------------------------------------------------------------------------

/// 卡牌精灵组件
class CardSprite extends PositionComponent with TapCallbacks {
  final BattleCard battleCard;
  int laneIndex;
  int slot;
  final bool isPlayerCard;
  bool isSelected = false;
  final Function(String cardId, int lane)? onTap;

  // 初始位置记录（用于动画返回）
  Vector2 _homePosition;

  CardSprite({
    required this.battleCard,
    required this.laneIndex,
    required this.slot,
    required this.isPlayerCard,
    this.onTap,
  }) : _homePosition = _slotPosition(slot),
       super(
         size: Vector2(80, 110),
         position: _slotPosition(slot),
       );

  static Vector2 _slotPosition(int slot) {
    return Vector2(slot * 90.0 + 10, 30);
  }

  Vector2 get absoluteCenter =>
      Vector2(absolutePosition.x + size.x / 2, absolutePosition.y + size.y / 2);

  @override
  NotifyingVector2 get position => super.position;

  set targetSlot(int s) {
    slot = s;
    _homePosition = _slotPosition(s);
  }

  // ─── 呼吸动画 ────────────────────────────────────────────────────────────
  double _breathPhase = 0;
  static const _breathSpeed = 2.5; // rad/s
  static const _breathAmount = 0.025; // ±2.5% 缩放

  // ─── 受击闪烁 ────────────────────────────────────────────────────────────
  double _hitFlashElapsed = 0;
  static const double _hitFlashDuration = 0.12;
  bool _hitFlashActive = false;
  bool _hitFlashCrit = false;

  @override
  void update(double dt) {
    super.update(dt);
    _updateBreathing(dt);
    _updateHitFlash(dt);
    _updateAnimation(dt);
  }

  void _updateBreathing(double dt) {
    // Breathing only runs when idle AND not deploying
    if (_animState != _AnimState.idle) return;
    _breathPhase += dt * _breathSpeed;
    final breathScale = 1.0 + sin(_breathPhase) * _breathAmount;
    scale = Vector2.all(breathScale);
  }

  void _updateHitFlash(double dt) {
    if (!_hitFlashActive) return;
    _hitFlashElapsed += dt;
    if (_hitFlashElapsed >= _hitFlashDuration) {
      _hitFlashActive = false;
      _hitFlashElapsed = 0;
    }
  }

  void updateBattleCard(BattleCard bc) {
    if (bc.currentHp != battleCard.currentHp) {
      battleCard.currentHp = bc.currentHp;
    }
  }

  @override
  void render(Canvas canvas) {
    final card = battleCard.card;
    final rarityColor = _rarityColor(card.rarity);

    // 选中高亮
    if (isSelected) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(toRect().deflate(-4), const Radius.circular(10)),
        Paint()
          ..color = const Color(0xFFFFEB3B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    // ── 护盾蓝色遮罩 ──────────────────────────────────────────────────────
    if (battleCard.buffDefense > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(toRect(), const Radius.circular(8)),
        Paint()
          ..color = const Color(0x3000BFFF)
          ..style = PaintingStyle.fill,
      );
    }

    // ── 卡牌背景 ──────────────────────────────────────────────────────────
    final bgPaint = Paint()..color = rarityColor.withAlpha(220);
    canvas.drawRRect(
      RRect.fromRectAndRadius(toRect(), const Radius.circular(8)),
      bgPaint,
    );

    // ── 元素主题插画 ────────────────────────────────────────────────────
    _drawElementArt(canvas, card.element, size);

    // ── 受击闪烁效果（白→红/橙）────────────────────────────────────────────
    if (_hitFlashActive) {
      final progress = _hitFlashElapsed / _hitFlashDuration;
      final flashColor = _hitFlashCrit
          ? Color.lerp(Colors.white, const Color(0xFFFF1744), progress)!
          : Color.lerp(Colors.white, const Color(0xFFFF6D00), progress)!;
      canvas.drawRRect(
        RRect.fromRectAndRadius(toRect(), const Radius.circular(8)),
        Paint()
          ..color = flashColor.withAlpha((200 * (1 - progress)).round())
          ..style = PaintingStyle.fill,
      );
    }

    // 边框
    canvas.drawRRect(
      RRect.fromRectAndRadius(toRect(), const Radius.circular(8)),
      Paint()
        ..color = rarityColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // 站位标签（前/中/后排），显示在卡牌顶部背景上
    final posLabel = battleCard.position == CardPosition.front
        ? '▲前'
        : battleCard.position == CardPosition.middle
            ? '◆中'
            : '●后';
    final posColor = battleCard.position == CardPosition.front
        ? const Color(0xFFFF6B6B)
        : battleCard.position == CardPosition.middle
            ? const Color(0xFF4ECDC4)
            : const Color(0xFF95A5A6);
    final posPainter = TextPainter(
      text: TextSpan(
        text: posLabel,
        style: TextStyle(
          color: posColor,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    posPainter.paint(canvas, Offset((size.x - posPainter.width) / 2, 2));

    // 卡名
    final textPainter = TextPainter(
      text: TextSpan(
        text: card.name.length > 6
            ? '${card.name.substring(0, 5)}…'
            : card.name,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.x - 8);

    textPainter.paint(canvas, Offset((size.x - textPainter.width) / 2, 14));

    // HP / ATK 显示
    _drawStat(canvas, '❤️', battleCard.actualHp.toString(),
        Offset(4, size.y - 20));
    _drawStat(canvas, '⚔️', battleCard.actualAttack.toString(),
        Offset(size.x - 28, size.y - 20));

    // ── Buff 图标行 ───────────────────────────────────────────────────────
    _drawBuffIconsRow(canvas);

    // 攻击警告（不可攻击时遮罩）
    if (!battleCard.canAttack && isPlayerCard) {
      canvas.drawRect(
        toRect().deflate(2),
        Paint()..color = Colors.black.withAlpha(50),
      );
    }
  }


  /// 绘制元素主题插画（战场卡牌缩小版）
  void _drawElementArt(Canvas canvas, String element, Vector2 size) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final elemColor = _elementColor(element);

    switch (element.toLowerCase()) {
      case 'fire':
        _drawFireArt(canvas, size, cx, cy, elemColor);
        break;
      case 'water':
        _drawWaterArt(canvas, size, cx, cy, elemColor);
        break;
      case 'wood':
        _drawWoodArt(canvas, size, cx, cy, elemColor);
        break;
      case 'thunder':
        _drawThunderArt(canvas, size, cx, cy, elemColor);
        break;
      case 'light':
        _drawLightArt(canvas, size, cx, cy, elemColor);
        break;
      case 'dark':
        _drawDarkArt(canvas, size, cx, cy, elemColor);
        break;
      case 'earth':
        _drawEarthArt(canvas, size, cx, cy, elemColor);
        break;
    }
  }

  Color _elementColor(String element) {
    switch (element.toLowerCase()) {
      case 'fire':    return const Color(0xFFFF4500);
      case 'water':   return const Color(0xFF1E90FF);
      case 'wood':    return const Color(0xFF32CD32);
      case 'earth':   return const Color(0xFF8B4513);
      case 'thunder': return const Color(0xFFFFD700);
      case 'light':   return const Color(0xFFFFF176);
      case 'dark':    return const Color(0xFF7B1FA2);
      default:        return Colors.grey;
    }
  }

  void _drawFireArt(Canvas canvas, Vector2 size, double cx, double cy, Color c) {
    // 中心光芒
    canvas.drawCircle(Offset(cx, cy), size.x * 0.22, Paint()..color = c.withAlpha(100));
    // 火焰轮廓
    final p = Paint()
      ..color = c.withAlpha(200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final fp = Paint()..color = c.withAlpha(140);
    // 火焰山形
    fp.style = PaintingStyle.fill;
    final flamePath = Path()..moveTo(size.x * 0.15, size.y * 0.8);
    flamePath.quadraticBezierTo(size.x * 0.25, size.y * 0.3, cx, size.y * 0.15);
    flamePath.quadraticBezierTo(size.x * 0.75, size.y * 0.3, size.x * 0.85, size.y * 0.8);
    flamePath.close();
    canvas.drawPath(flamePath, fp);
    canvas.drawPath(flamePath, p);
    // 内焰
    final innerPath = Path()..moveTo(size.x * 0.28, size.y * 0.8);
    innerPath.quadraticBezierTo(size.x * 0.38, size.y * 0.4, cx, size.y * 0.22);
    innerPath.quadraticBezierTo(size.x * 0.62, size.y * 0.4, size.x * 0.72, size.y * 0.8);
    innerPath.close();
    canvas.drawPath(innerPath, Paint()..color = const Color(0xFFFFD700).withAlpha(120));
  }

  void _drawWaterArt(Canvas canvas, Vector2 size, double cx, double cy, Color c) {
    canvas.drawCircle(Offset(cx, cy), size.x * 0.2, Paint()..color = c.withAlpha(80));
    // 水滴
    final p = Paint()..color = c.withAlpha(180);
    final dt = size.y * 0.2;
    final drop = Path()
      ..moveTo(cx, dt)
      ..quadraticBezierTo(cx + size.x * 0.18, dt + size.y * 0.1, cx + size.x * 0.12, dt + size.y * 0.25)
      ..quadraticBezierTo(cx, dt + size.y * 0.35, cx - size.x * 0.12, dt + size.y * 0.25)
      ..quadraticBezierTo(cx - size.x * 0.18, dt + size.y * 0.1, cx, dt);
    canvas.drawPath(drop, p);
    // 波纹
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(Offset(cx, size.y * 0.6), size.x * 0.12 * i,
        Paint()..color = c.withAlpha(60 - i * 15)..style = PaintingStyle.stroke..strokeWidth = 1);
    }
  }

  void _drawWoodArt(Canvas canvas, Vector2 size, double cx, double cy, Color c) {
    // 树干
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, size.y * 0.65), width: size.x * 0.1, height: size.y * 0.3),
      Paint()..color = const Color(0xFF8B4513).withAlpha(200),
    );
    // 树冠
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(cx, size.y * (0.35 - i * 0.1)),
        size.x * (0.25 - i * 0.04),
        Paint()..color = c.withAlpha(180 - i * 40),
      );
    }
    // 叶子光斑
    final rng = Random(5);
    for (int i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(cx + (rng.nextDouble() - 0.5) * size.x * 0.3,
               size.y * (0.2 + rng.nextDouble() * 0.2)),
        size.x * 0.04,
        Paint()..color = Colors.white.withAlpha(80),
      );
    }
  }

  void _drawThunderArt(Canvas canvas, Vector2 size, double cx, double cy, Color c) {
    canvas.drawCircle(Offset(cx, cy), size.x * 0.2, Paint()..color = c.withAlpha(60));
    // 闪电
    final p = Paint()
      ..color = c
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final boltPath = Path()
      ..moveTo(cx, 0)
      ..lineTo(cx - size.x * 0.06, size.y * 0.35)
      ..lineTo(cx + size.x * 0.04, size.y * 0.35)
      ..lineTo(cx, size.y);
    canvas.drawPath(boltPath, p);
    // 侧边电弧
    final arcP = Paint()..color = c.withAlpha(150)..strokeWidth = 1.5..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx - size.x * 0.1, size.y * 0.25), Offset(cx - size.x * 0.22, size.y * 0.4), arcP);
    canvas.drawLine(Offset(cx + size.x * 0.1, size.y * 0.3), Offset(cx + size.x * 0.2, size.y * 0.5), arcP);
  }

  void _drawLightArt(Canvas canvas, Vector2 size, double cx, double cy, Color c) {
    // 太阳
    canvas.drawCircle(Offset(cx, cy), size.x * 0.15, Paint()..color = c.withAlpha(220));
    canvas.drawCircle(Offset(cx, cy), size.x * 0.1, Paint()..color = Colors.white.withAlpha(150));
    // 光芒
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4;
      canvas.drawLine(
        Offset(cx + cos(angle) * size.x * 0.18, cy + sin(angle) * size.x * 0.18),
        Offset(cx + cos(angle) * size.x * 0.35, cy + sin(angle) * size.x * 0.35),
        Paint()..color = c.withAlpha(150)..strokeWidth = 2,
      );
    }
  }

  void _drawDarkArt(Canvas canvas, Vector2 size, double cx, double cy, Color c) {
    // 月亮
    canvas.drawCircle(Offset(cx, cy), size.x * 0.16, Paint()..color = const Color(0xFF424242).withAlpha(220));
    canvas.drawCircle(Offset(cx - size.x * 0.04, cy - size.x * 0.04), size.x * 0.14,
      Paint()..color = const Color(0xFF9E9E9E).withAlpha(180));
    // 星空点
    final rng = Random(7);
    for (int i = 0; i < 8; i++) {
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.x, rng.nextDouble() * size.y),
        0.8 + rng.nextDouble() * 1.2,
        Paint()..color = Colors.white.withAlpha(100 + rng.nextInt(80)),
      );
    }
  }

  void _drawEarthArt(Canvas canvas, Vector2 size, double cx, double cy, Color c) {
    // 晶体
    final crP = Paint()..color = c.withAlpha(200);
    // 主晶体
    final crPath = Path()
      ..moveTo(cx, size.y * 0.15)
      ..lineTo(cx + size.x * 0.12, cy)
      ..lineTo(cx + size.x * 0.06, size.y * 0.75)
      ..lineTo(cx - size.x * 0.06, size.y * 0.75)
      ..lineTo(cx - size.x * 0.12, cy)
      ..close();
    canvas.drawPath(crPath, crP);
    // 左右晶体
    for (int side = -1; side <= 1; side += 2) {
      final sidePath = Path()
        ..moveTo(cx + side * size.x * 0.15, cy + size.y * 0.1)
        ..lineTo(cx + side * size.x * 0.28, cy + size.y * 0.3)
        ..lineTo(cx + side * size.x * 0.2, size.y * 0.72)
        ..lineTo(cx + side * size.x * 0.1, cy + size.y * 0.25)
        ..close();
      canvas.drawPath(sidePath, Paint()..color = c.withAlpha(140));
    }
    // 地面
    canvas.drawRect(
      Rect.fromLTWH(0, size.y * 0.75, size.x, size.y * 0.25),
      Paint()..color = c.withAlpha(80),
    );
  }


  void _drawBuffIconsRow(Canvas canvas) {
    double iconX = 4;
    const iconY = 18.0;

    // 攻击加成
    if (battleCard.buffAttack != 0) {
      _drawMiniIcon(canvas, '⬆', iconX, iconY,
          battleCard.buffAttack > 0 ? const Color(0xFF69F0AE) : const Color(0xFFFF5252));
      iconX += 14;
    }
    // 防御加成
    if (battleCard.buffDefense != 0) {
      _drawMiniIcon(canvas, '🛡', iconX, iconY,
          const Color(0xFF82B1FF));
      iconX += 14;
    }
    // HP加成
    if (battleCard.buffHp != 0) {
      _drawMiniIcon(canvas, '❤', iconX, iconY,
          battleCard.buffHp > 0 ? const Color(0xFFFF80AB) : const Color(0xFF9E9E9E));
    }
  }

  void _drawMiniIcon(Canvas canvas, String icon, double x, double y, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: icon, style: TextStyle(fontSize: 10, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x, y));
  }

  void _drawStat(Canvas canvas, String icon, String value, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(
        text: '$icon$value',
        style: const TextStyle(fontSize: 11, color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  Color rarityColor(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n:
        return const Color(0xFF9E9E9E);
      case CardRarity.r:
        return const Color(0xFF2196F3);
      case CardRarity.sr:
        return const Color(0xFF9C27B0);
      case CardRarity.ssr:
        return const Color(0xFFFF9800);
      case CardRarity.ur:
        return const Color(0xFFFFD700);
    }
  }

  // ─── 元素系统 ──────────────────────────────────────────────────────────

  /// 根据卡牌名称判断元素属性
  static String _getCardElement(GameCard card) {
    final name = card.name;
    if (name.contains('火') || name.contains('焰') || name.contains('凤')) return 'fire';
    if (name.contains('水') || name.contains('龙')) return 'water';
    if (name.contains('木') || name.contains('林') || name.contains('竹')) return 'wood';
    if (name.contains('土') || name.contains('岩') || name.contains('石')) return 'earth';
    if (name.contains('雷') || name.contains('电')) return 'thunder';
    if (name.contains('光') || name.contains('圣') || name.contains('天使')) return 'light';
    if (name.contains('暗') || name.contains('冥') || name.contains('妖') || name.contains('邪')) return 'dark';
    return 'dark';
  }

  /// 获取攻击光线颜色（基于攻击者元素）
  /// 暴击时统一用亮红高光，普通时使用元素对应颜色
  Color _getElementBeamColor(GameCard card, bool isCrit, bool isPlayer) {
    if (isCrit) {
      return const Color(0xFFFF1744); // 暴击统一亮红
    }
    final elem = _getCardElement(card);
    switch (elem) {
      case 'fire':    return const Color(0xFFFF4500); // 火焰橙红
      case 'water':   return const Color(0xFF00BFFF); // 水蓝
      case 'wood':    return const Color(0xFF32CD32); // 木绿
      case 'earth':   return const Color(0xFF8B4513); // 土棕
      case 'thunder': return const Color(0xFFBA55D3); // 雷紫
      case 'light':   return const Color(0xFFFFD700); // 光金
      case 'dark':    return const Color(0xFF8B008B); // 暗紫
      default:        return isPlayer ? const Color(0xFF2196F3) : const Color(0xFFFF5722);
    }
  }

  /// 获取命中粒子颜色（基于攻击者元素）
  Color getElementParticleColor(GameCard card, bool isPlayer) {
    final elem = _getCardElement(card);
    switch (elem) {
      case 'fire':    return const Color(0xFFFF6347);
      case 'water':   return const Color(0xFF00CED1);
      case 'wood':    return const Color(0xFF90EE90);
      case 'earth':   return const Color(0xFFD2691E);
      case 'thunder': return const Color(0xFFDA70D6);
      case 'light':   return const Color(0xFFFFE135);
      case 'dark':    return const Color(0xFF9932CC);
      default:        return isPlayer ? const Color(0xFF2196F3) : const Color(0xFFFF5722);
    }
  }

  // -------------------------------------------------------------------------
  // 非阻塞动画 — 状态机 + update() 驱动
  // -------------------------------------------------------------------------

  /// 根据稀有度获取部署动画时长（稀有度越高越华丽）
  double get _deployDurationByRarity {
    switch (battleCard.card.rarity) {
      case CardRarity.n:  return 0.2;
      case CardRarity.r:  return 0.3;
      case CardRarity.sr: return 0.4;
      case CardRarity.ssr:return 0.55;
      case CardRarity.ur: return 0.7;
    }
  }

  static const double _attackDuration = 0.15;
  static const double _returnDuration = 0.15;
  static const double _deathDuration = 0.3;

  _AnimState _animState = _AnimState.idle;
  Vector2 _animStart = Vector2.zero();
  Vector2 _animTarget = Vector2.zero();
  double _animElapsed = 0;
  bool _isReturning = false;
  Vector2 _preAttackHome = Vector2.zero();
  // 攻击方向（用于倾斜rotation）
  double _attackAngle = 0;
  // 暴击时记录
  bool _isCritAttack = false;

  /// 攻击突进动画（非阻塞，在 update() 里执行）
  /// 三阶段：蓄力(0-0.05s) → 突进(0.05-0.20s) → 回弹(0.20-0.35s)
  void animateAttackTo(Vector2 target, {bool isCrit = false}) {
    if (_animState != _AnimState.idle) return; // 动画中禁止新动画
    _animState = _AnimState.attacking;
    _animStart = position.clone();
    _animTarget = Vector2(target.x, target.y - 25);
    _animElapsed = 0;
    _isReturning = false;
    _preAttackHome = _homePosition;
    _isCritAttack = isCrit;
    // 计算攻击方向角度（用于突进时的rotation倾斜）
    final dx = _animTarget.x - _animStart.x;
    final dy = _animTarget.y - _animStart.y;
    _attackAngle = (dx != 0 || dy != 0) ? (dy != 0 ? (dx / dy).clamp(-3, 3) : dx.sign * 3) : 0;
  }

  void _updateAnimation(double dt) {
    if (_animState == _AnimState.idle) return;

    _animElapsed += dt;

    if (_animState == _AnimState.attacking) {
      const chargeDur = 0.05;  // 蓄力阶段
      const rushDur = 0.15;   // 突进阶段
      const returnDur = 0.15; // 回弹阶段
      const totalDur = chargeDur + rushDur + returnDur;

      if (!_isReturning) {
        if (_animElapsed < chargeDur) {
          // ── Phase 0: 蓄力阶段 (0-0.05s) ──
          // 向后微退3px，scale略微缩小到0.95
          final t = (_animElapsed / chargeDur).clamp(0.0, 1.0);
          final retreat = t * 3.0;
          position = Vector2(
            _animStart.x - retreat * (_animTarget.x - _animStart.x).sign,
            _animStart.y,
          );
          scale = Vector2.all(1.0 - t * 0.05);
          angle = 0;
        } else if (_animElapsed < chargeDur + rushDur) {
          // ── Phase 1: 突进阶段 (0.05-0.20s) ──
          final t = ((_animElapsed - chargeDur) / rushDur).clamp(0.0, 1.0);
          final easeT = 1 - (1 - t) * (1 - t); // ease-out
          // 从蓄力位置突进到目标
          final rushStart = Vector2(
            _animStart.x - 3.0 * (_animTarget.x - _animStart.x).sign,
            _animStart.y,
          );
          position = Vector2(
            rushStart.x + (_animTarget.x - rushStart.x) * easeT,
            rushStart.y + (_animTarget.y - rushStart.y) * easeT,
          );
          // 突进放大 + rotation倾斜
          final attackScale = 1.0 + sin(t * pi) * 0.20;
          scale = Vector2.all(attackScale);
          // rotation向目标方向倾斜5-10度
          angle = _attackAngle * sin(t * pi) * 0.12;
          if (t >= 1.0) {
            _isReturning = true;
            _animElapsed = 0;
            position = _animTarget;
            angle = 0;
          }
        } else {
          // ── Phase 2: 回弹阶段 (0.20-0.35s) ──
          final t = ((_animElapsed - chargeDur - rushDur) / returnDur).clamp(0.0, 1.0);
          // overshoot bounce: 从目标侧+5px开始，弹性回到原位
          final overshoot = 5.0;
          final overshootX = _animTarget.x + overshoot * (_animTarget.x - _animStart.x).sign;
          final overshootY = _animTarget.y;
          final bounceT = t < 0.6
              ? t / 0.6
              : 1.0 - (1 - (t - 0.6) / 0.4) * (1 - (t - 0.6) / 0.4);
          position = Vector2(
            overshootX + (_preAttackHome.x - overshootX) * bounceT,
            overshootY + (_preAttackHome.y - overshootY) * bounceT,
          );
          // scale回弹
          final returnScale = t < 0.4 ? 1.0 : 1.0 - (t - 0.4) / 0.6 * 0.05;
          scale = Vector2.all(returnScale.clamp(0.95, 1.05));
          if (t >= 1.0) {
            position = _preAttackHome;
            scale = Vector2.all(1.0);
            angle = 0;
            _animState = _AnimState.idle;
          }
        }
      }
    } else if (_animState == _AnimState.deploying) {
      // 部署动画：从 0.3 缩放弹入到 1.0（带弹性），时长随稀有度增加
      final deployDur = _deployDurationByRarity;
      final t = (_animElapsed / deployDur).clamp(0.0, 1.0);
      double scaleVal;
      if (t < 0.65) {
        // 前半段：从0.3快速弹到1.1（超出）
        scaleVal = 0.3 + 0.8 * (t / 0.65);
      } else {
        // 后半段：从1.1回落稳定到1.0
        final rt = (t - 0.65) / 0.35;
        scaleVal = 1.1 - 0.1 * (1 - (1 - rt) * (1 - rt));
      }
      scale = Vector2.all(scaleVal.clamp(0.0, 1.15));
      if (t >= 1.0) {
        scale = Vector2.all(1.0);
        _animState = _AnimState.idle;
      }
    } else if (_animState == _AnimState.dying) {
      // ── 死亡动画 v3：紫色电弧+闪电效果 ──
      final flashPhaseEnd = 0.25;
      final t = (_animElapsed / _deathDuration).clamp(0.0, 1.0);
      
      if (t < flashPhaseEnd) {
        // 前25%：白闪+紫色电弧效果
        final flashT = t / flashPhaseEnd;
        scale = Vector2.all(1.0 + flashT * 0.15);
      } else {
        // 后75%：向上飘散+紫色粒子
        final driftT = (t - flashPhaseEnd) / (1 - flashPhaseEnd);
        position = Vector2(
          _animStart.x + sin(driftT * pi * 1.5) * 12,
          _animStart.y - driftT * 90,
        );
        scale = Vector2.all((1.0 - driftT * 0.9).clamp(0.0, 1.0));
      }
      
      if (t >= 1.0) {
        removeFromParent();
        _animState = _AnimState.idle;
      }
    }
  }

  void animateReturnHome(Vector2 originalPos) {
    if (_animState != _AnimState.idle) return;
    _homePosition = originalPos;
    // 快速返回直接设置
    position = originalPos;
  }

  void playHitEffect({bool isCrit = false}) {
    _hitFlashActive = true;
    _hitFlashCrit = isCrit;
    _hitFlashElapsed = 0;
    final originalPriority = priority;
    priority = 999;
    // 受击时增加"向后仰"微小旋转效果（由_hitRecoil管理）
    if (findGame() != null) {
      findGame()!.add(_HitRecoilComponent(sprite: this));
      findGame()!.add(_HitRecoveryComponent(
        sprite: this,
        delay: _hitFlashDuration,
        originalPriority: originalPriority,
      ));
    }
  }

  /// 显示伤害数字（增强版 v2）
  /// [elementMultiplier] 元素克制倍率 >1.0 为优势 <1.0 为劣势
  void showDamageNumber(int damage, {bool isCrit = false, double elementMultiplier = 1.0}) {
    if (damage <= 0) return;
    
    // 根据伤害类型选择颜色
    Color dmgColor;
    if (isCrit) {
      dmgColor = const Color(0xFFFF1744);
    } else if (battleCard.buffAttack > 0 || battleCard.buffHp > 0) {
      dmgColor = const Color(0xFF69F0AE);
    } else {
      dmgColor = const Color(0xFFFF5252);
    }
    
    String? elemIcon;
    if (elementMultiplier > 1.25) {
      elemIcon = '▲';
    } else if (elementMultiplier < 0.85) {
      elemIcon = '▼';
    }
    
    final dmgText = DamageText(
      text: '-$damage',
      position: Vector2(absolutePosition.x + size.x / 2 - 15,
                        absolutePosition.y - 15),
      color: dmgColor,
      isCrit: isCrit,
      elementIcon: elemIcon,
      multiplier: elementMultiplier,
    );
    add(dmgText);
    
    // 暴击时：攻击方卡牌短暂放大 + 金色光圈扩散
    if (isCrit && findGame() != null) {
      findGame()!.add(_CritGlowComponent(sprite: this));
    }
  }

  /// 部署入场动画
  void playDeployAnimation() {
    if (_animState != _AnimState.idle) return;
    _animState = _AnimState.deploying;
    _animElapsed = 0;
  }

  /// 死亡动画（向上飘散 + 渐隐）
  void playDeathAnimation() {
    if (_animState == _AnimState.dying) return;
    _animState = _AnimState.dying;
    _animStart = position.clone();
    _animElapsed = 0;
  }

  @override
  bool onTapDown(TapDownEvent event) {
    onTap?.call(battleCard.card.id, laneIndex);
    return true;
  }
}

enum _AnimState { idle, attacking, deploying, dying }

// ---------------------------------------------------------------------------
// HitFlash 组件 — 非阻塞受击闪烁
// ---------------------------------------------------------------------------

class _HitRecoveryComponent extends PositionComponent {
  final CardSprite sprite;
  final double delay;
  double _elapsed = 0;
  final int originalPriority;

  _HitRecoveryComponent({
    required this.sprite,
    required this.delay,
    required this.originalPriority,
  }) : super(size: Vector2.zero());

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= delay) {
      sprite.priority = originalPriority;
      removeFromParent();
    }
  }
}

/// 受击时"向后仰"微小旋转效果
class _HitRecoilComponent extends PositionComponent {
  final CardSprite sprite;
  double _elapsed = 0;
  static const _duration = 0.18;

  _HitRecoilComponent({required this.sprite}) : super(size: Vector2.zero());

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    final t = (_elapsed / _duration).clamp(0.0, 1.0);
    // 向后仰：先倾斜-8度，再弹回0度
    if (t < 0.3) {
      sprite.angle = -0.14 * (t / 0.3); // 0 → -0.14 rad
    } else {
      final rt = (t - 0.3) / 0.7;
      final easeT = 1 - (1 - rt) * (1 - rt);
      sprite.angle = -0.14 * (1 - easeT);
    }
    if (_elapsed >= _duration) {
      sprite.angle = 0;
      removeFromParent();
    }
  }
}

/// 暴击时金色光圈扩散效果
class _CritGlowComponent extends PositionComponent {
  final CardSprite sprite;
  double _elapsed = 0;
  static const _duration = 0.6;

  _CritGlowComponent({required this.sprite}) : super(size: Vector2.zero());

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    // 暴击时卡牌短暂放大
    if (_elapsed < 0.15) {
      final t = _elapsed / 0.15;
      sprite.scale = Vector2.all(1.0 + (1 - t) * 0.25);
    } else if (_elapsed < 0.35) {
      final t = (_elapsed - 0.15) / 0.20;
      final easeT = 1 - (1 - t) * (1 - t);
      sprite.scale = Vector2.all(1.0 + 0.25 * (1 - easeT));
    } else {
      sprite.scale = Vector2.all(1.0);
    }
    if (_elapsed >= _duration) {
      sprite.scale = Vector2.all(1.0);
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / _duration).clamp(0.0, 1.0);
    if (t >= 0.7) return;
    final opacity = (1 - t / 0.7) * 0.6;
    final radius = 20 + t * 60;
    final cx = sprite.absolutePosition.x + sprite.size.x / 2;
    final cy = sprite.absolutePosition.y + sprite.size.y / 2;
    final glowPaint = Paint()
      ..color = const Color(0xFFFFD700).withAlpha((opacity * 255).round())
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(cx, cy), radius, glowPaint);
  }
}

/// 死亡紫色闪电弧效果
class _DeathLightningBolt extends PositionComponent {
  final CardSprite sprite;
  double _elapsed = 0;
  static const _duration = 0.5;
  final List<List<Offset>> _boltPaths = [];
  final Random _rnd = Random();

  _DeathLightningBolt({required this.sprite}) : super(size: Vector2.zero()) {
    _generateBoltPaths();
  }

  void _generateBoltPaths() {
    final cx = sprite.absolutePosition.x + sprite.size.x / 2;
    final cy = sprite.absolutePosition.y + sprite.size.y / 2;
    // 生成3条闪电路径
    for (int b = 0; b < 3; b++) {
      final path = <Offset>[];
      final angle = _rnd.nextDouble() * pi * 2;
      final length = 40.0 + _rnd.nextDouble() * 30.0;
      var px = cx;
      var py = cy;
      path.add(Offset(px, py));
      const segments = 6;
      for (int i = 0; i < segments; i++) {
        final segAngle = angle + (_rnd.nextDouble() - 0.5) * 1.2;
        final segLen = length / segments;
        px = px + cos(segAngle) * segLen;
        py = py + sin(segAngle) * segLen;
        path.add(Offset(px, py));
      }
      _boltPaths.add(path);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / _duration).clamp(0.0, 1.0);
    final opacity = (1 - t) * 0.9;
    // 外发光
    final glowPaint = Paint()
      ..color = const Color(0xFF9C27B0).withAlpha((opacity * 100).round())
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    // 核心线
    final corePaint = Paint()
      ..color = Colors.white.withAlpha((opacity * 200).round())
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final path in _boltPaths) {
      if (path.length < 2) continue;
      final scaledPath = path.map((o) => Offset(
        o.dx + (_rnd.nextDouble() - 0.5) * 4,
        o.dy + (_rnd.nextDouble() - 0.5) * 4,
      )).toList();
      canvas.drawPath(
        Path()..moveTo(scaledPath[0].dx, scaledPath[0].dy)
          ..lineTo(scaledPath[1].dx, scaledPath[1].dy),
        glowPaint,
      );
      canvas.drawPath(
        Path()..moveTo(scaledPath[0].dx, scaledPath[0].dy)
          ..lineTo(scaledPath[1].dx, scaledPath[1].dy),
        corePaint,
      );
      for (int i = 1; i < scaledPath.length - 1; i++) {
        canvas.drawLine(scaledPath[i], scaledPath[i + 1], glowPaint);
        canvas.drawLine(scaledPath[i], scaledPath[i + 1], corePaint);
      }
    }
  }
}

// ---------------------------------------------------------------------------
// 伤害数字漂浮组件
// ---------------------------------------------------------------------------

/// 伤害数字漂浮组件（增强版 v2）
/// - 元素克制时显示 ▲/▼ 符号
/// - 暴击时弹跳缩放+金色描边
/// - 治疗显示 + 符号
/// - 护盾显示 ▽ 符号
class DamageText extends PositionComponent {
  final String text;
  final Color color;
  final bool isCrit;
  final String? elementIcon; // 元素克制图标: ▲(优势) ▼(劣势)
  final double multiplier; // 克制倍率
  double _elapsed = 0;
  final double duration = 1.1;

  DamageText({
    required this.text,
    required Vector2 position,
    this.color = const Color(0xFFFF5252),
    this.isCrit = false,
    this.elementIcon,
    this.multiplier = 1.0,
  }) : super(
          position: position,
          size: Vector2(90, isCrit || elementIcon != null ? 36 : 24),
        );

  @override
  void render(Canvas canvas) {
    final progress = _elapsed / duration;
    final opacity = (1 - progress).clamp(0.0, 1.0);
    final yOffset = -progress * 40; // 上浮距离增加

    // 暴击时的弹跳缩放 + 金色外发光
    double scale = 1.0;
    double glowRadius = 0;
    if (isCrit && progress < 0.3) {
      scale = 1.0 + (1 - progress / 0.3) * 0.8;
      glowRadius = (1 - progress / 0.3) * 8;
    }

    canvas.save();
    canvas.translate(
      position.x + size.x / 2,
      position.y + yOffset + size.y / 2,
    );
    canvas.scale(scale, scale);

    // 暴击金色外发光
    if (isCrit && glowRadius > 0) {
      final glowPaint = Paint()
        ..color = const Color(0xFFFFD700).withAlpha((opacity * 150).round())
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius);
      canvas.drawCircle(Offset.zero, 20, glowPaint);
    }

    // 元素克制图标（上方小三角）
    if (elementIcon != null && progress < 0.5) {
      final iconOpacity = (1 - progress * 2).clamp(0.0, 1.0);
      final iconColor = elementIcon == '▲'
          ? const Color(0xFF4CAF50).withAlpha((iconOpacity * 255).round())
          : const Color(0xFFFF5722).withAlpha((iconOpacity * 255).round());
      final iconText = TextPainter(
        text: TextSpan(
          text: '$elementIcon${multiplier.toStringAsFixed(1)}x',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: iconColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      iconText.paint(canvas, Offset(-iconText.width / 2, -size.y / 2 - 8));
    }

    // 暴击标签（文字前缀）
    String displayText = text;
    if (isCrit) {
      displayText = '!! $text';
    }

    final fillOpacity = color.withAlpha((opacity * 255).round());
    final outlineOpacity = isCrit
        ? const Color(0xFFFFD700).withAlpha((opacity * 255).round())
        : Colors.black.withAlpha((opacity * 220).round());

    // 描边（暴击时金色，普通时黑色）
    final outline = TextPainter(
      text: TextSpan(
        text: displayText,
        style: TextStyle(
          fontSize: isCrit ? 24 : 16,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = isCrit ? 5 : 4
            ..color = outlineOpacity,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    outline.paint(canvas, Offset(-outline.width / 2, -outline.height / 2));

    // 填充
    final fill = TextPainter(
      text: TextSpan(
        text: displayText,
        style: TextStyle(
          fontSize: isCrit ? 24 : 16,
          fontWeight: FontWeight.w900,
          color: fillOpacity,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    fill.paint(canvas, Offset(-fill.width / 2, -fill.height / 2));

    canvas.restore();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }
}

/// 治疗数字漂浮组件（绿色+）
class HealText extends PositionComponent {
  final int healAmount;
  double _elapsed = 0;
  final double duration = 1.2;

  HealText({
    required this.healAmount,
    required Vector2 position,
  }) : super(
          position: position,
          size: Vector2(60, 24),
        );

  @override
  void render(Canvas canvas) {
    final progress = _elapsed / duration;
    final opacity = (1 - progress).clamp(0.0, 1.0);
    final yOffset = -progress * 40;

    canvas.save();
    canvas.translate(
      position.x + size.x / 2,
      position.y + yOffset + size.y / 2,
    );

    final fillOpacity = const Color(0xFF4CAF50).withAlpha((opacity * 255).round());
    final outlineOpacity = Colors.black.withAlpha((opacity * 200).round());

    final text = '+$healAmount';

    final outline = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = outlineOpacity,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    outline.paint(canvas, Offset(-outline.width / 2, -outline.height / 2));

    final fill = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: fillOpacity,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    fill.paint(canvas, Offset(-fill.width / 2, -fill.height / 2));

    canvas.restore();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }
}

/// 护盾数字漂浮组件（蓝色◇）
class ShieldText extends PositionComponent {
  final int shieldAmount;
  double _elapsed = 0;
  final double duration = 1.0;

  ShieldText({
    required this.shieldAmount,
    required Vector2 position,
  }) : super(
          position: position,
          size: Vector2(60, 24),
        );

  @override
  void render(Canvas canvas) {
    final progress = _elapsed / duration;
    final opacity = (1 - progress).clamp(0.0, 1.0);
    final yOffset = -progress * 35;

    canvas.save();
    canvas.translate(
      position.x + size.x / 2,
      position.y + yOffset + size.y / 2,
    );

    final fillOpacity = const Color(0xFF2196F3).withAlpha((opacity * 255).round());
    final outlineOpacity = Colors.black.withAlpha((opacity * 200).round());

    final text = '◇ +$shieldAmount';

    final outline = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = outlineOpacity,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    outline.paint(canvas, Offset(-outline.width / 2, -outline.height / 2));

    final fill = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: fillOpacity,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    fill.paint(canvas, Offset(-fill.width / 2, -fill.height / 2));

    canvas.restore();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }
}

// ---------------------------------------------------------------------------
// 战场 UI 组件
// ---------------------------------------------------------------------------

/// 道路组件
class LaneComponent extends PositionComponent {
  final int laneIndex;
  final bool isPlayer;
  bool isOwned = false;
  double _glowPhase = 0;

  LaneComponent({
    required this.laneIndex,
    required this.isPlayer,
    required double width,
    required double height,
    required Vector2 position,
  }) : super(size: Vector2(width, height), position: position);

  void setOwned(bool owned) {
    if (isOwned != owned) {
      isOwned = owned;
      _glowPhase = 0;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isOwned) {
      _glowPhase += dt * 2.0;
    }
  }

  @override
  void render(Canvas canvas) {
    final baseColor = isPlayer
        ? const Color(0xFF1A73E8)
        : const Color(0xFFEA4335);

    if (isOwned) {
      // 占领状态：底部发光脉冲
      final glowIntensity = (sin(_glowPhase) * 0.5 + 0.5) * 0.4;
      canvas.drawRect(
        toRect().deflate(2),
        Paint()
          ..color = baseColor.withAlpha((glowIntensity * 255).round())
          ..style = PaintingStyle.fill,
      );
      // 占领边框高亮
      canvas.drawRect(
        toRect(),
        Paint()
          ..color = baseColor.withAlpha(180)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    } else {
      // 普通状态：淡底色
      canvas.drawRect(
        toRect(),
        Paint()..color = baseColor.withAlpha(25),
      );
    }

    final label = TextPainter(
      text: TextSpan(
        text: isPlayer ? '我方线路${laneIndex + 1}' : '敌方线路${laneIndex + 1}',
        style: TextStyle(color: Colors.white.withAlpha(isOwned ? 150 : 80), fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(size.x - label.width - 4, 4));
  }
}

/// 生命值条组件（带平滑动画）
class HealthBarComponent extends PositionComponent {
  int currentHp;
  final int maxHp;
  final bool isPlayer;
  int shield = 0;

  // 平滑显示用
  double _displayHp;
  double _targetHp;
  static const _hpLerpSpeed = 8.0; // 血量变化插值速度

  HealthBarComponent({
    required Vector2 position,
    required this.currentHp,
    required this.maxHp,
    required this.isPlayer,
  }) : _displayHp = currentHp.toDouble(),
       _targetHp = currentHp.toDouble(),
       super(position: position, size: Vector2(150, 20));

  void updateHp(int hp, {int? newShield}) {
    _targetHp = hp.toDouble();
    if (currentHp != hp) {
      currentHp = hp;
    }
    if (newShield != null) shield = newShield;
  }

  @override
  void update(double dt) {
    super.update(dt);
    // 平滑插值血量显示
    if ((_displayHp - _targetHp).abs() > 0.1) {
      _displayHp += (_targetHp - _displayHp) * dt * _hpLerpSpeed;
    } else {
      _displayHp = _targetHp;
    }
  }

  @override
  void render(Canvas canvas) {
    // 底色
    canvas.drawRRect(
      RRect.fromRectAndRadius(toRect(), const Radius.circular(10)),
      Paint()..color = Colors.grey.shade800,
    );

    final ratio = (_displayHp / maxHp).clamp(0.0, 1.0);
    final fillWidth = size.x * ratio;
    final displayColor = ratio > 0.5
        ? const Color(0xFF4CAF50)
        : ratio > 0.25
            ? const Color(0xFFFF9800)
            : const Color(0xFFF44336);

    // 护盾条（蓝色，叠加在HP条下方）
    if (shield > 0) {
      final shieldWidth = (shield / maxHp * size.x).clamp(0.0, size.x);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, shieldWidth, size.y),
          const Radius.circular(10),
        ),
        Paint()..color = const Color(0xFF2196F3).withAlpha(180),
      );
    }

    // 填充
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, fillWidth, size.y),
        const Radius.circular(10),
      ),
      Paint()..color = displayColor,
    );

    // 低血量警告闪烁
    if (ratio <= 0.25 && ratio > 0) {
      final pulse = (sin(DateTime.now().millisecondsSinceEpoch / 200.0) * 0.5 + 0.5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, fillWidth, size.y),
          const Radius.circular(10),
        ),
        Paint()
          ..color = Colors.red.withAlpha((pulse * 80).round())
          ..style = PaintingStyle.fill,
      );
    }

    // 护盾图标
    if (shield > 0) {
      final tp2 = TextPainter(
        text: TextSpan(
          text: '🛡$shield',
          style: const TextStyle(fontSize: 9, color: Color(0xFF82B1FF)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp2.paint(canvas, Offset(size.x - tp2.width - 4, 2));
    }

    final tp = TextPainter(
      text: TextSpan(
        text: '${_displayHp.round()} / $maxHp',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.x - tp.width) / 2, (size.y - tp.height) / 2));

    // 标签
    final label = TextPainter(
      text: TextSpan(
        text: isPlayer ? '我方' : '敌方',
        style: TextStyle(
          color: isPlayer ? const Color(0xFF1A73E8) : const Color(0xFFEA4335),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(-label.width - 8, (size.y - label.height) / 2));
  }
}

/// 法力水晶显示（宝石造型 v2）
class ManaDisplayComponent extends PositionComponent {
  int mana;
  double _pulsePhase = 0;

  ManaDisplayComponent({
    required Vector2 position,
    required this.mana,
  }) : super(position: position, size: Vector2(80, 75));

  void updateMana(int m) {
    mana = m;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (mana >= 10) {
      _pulsePhase += dt * 3;
    }
  }

  /// 绘制宝石形状路径
  void _drawGem(Canvas canvas, Offset center, double radius, bool filled, double glow) {
    final path = Path();
    // 菱形宝石造型
    path.moveTo(center.dx, center.dy - radius); // 上
    path.lineTo(center.dx + radius, center.dy);   // 右
    path.lineTo(center.dx, center.dy + radius); // 下
    path.lineTo(center.dx - radius, center.dy);  // 左
    path.close();

    if (filled) {
      // 发光效果
      if (glow > 0) {
        final glowPaint = Paint()
          ..color = const Color(0xFF2196F3).withAlpha((glow * 200).round())
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, glow * 8);
        canvas.drawPath(path, glowPaint);
      }

      // 渐变填充（蓝色宝石）
      final grad = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF64B5F6),
          const Color(0xFF2196F3),
          const Color(0xFF0D47A1),
        ],
      );
      final rect = Rect.fromCenter(center: center, width: radius * 2, height: radius * 2);
      canvas.drawPath(path, Paint()..shader = grad.createShader(rect));

      // 内部高光
      canvas.drawPath(
        Path()
          ..moveTo(center.dx - radius * 0.3, center.dy - radius * 0.5)
          ..lineTo(center.dx + radius * 0.1, center.dy - radius * 0.3)
          ..lineTo(center.dx - radius * 0.1, center.dy + radius * 0.1)
          ..close(),
        Paint()..color = Colors.white.withAlpha(120),
      );

      // 边框
      canvas.drawPath(path, Paint()
        ..color = const Color(0xFF90CAF9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
    } else {
      // 空槽：暗色玻璃
      canvas.drawPath(path, Paint()
        ..color = const Color(0xFF263238)
        ..style = PaintingStyle.fill);
      canvas.drawPath(path, Paint()
        ..color = const Color(0xFF37474F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1);
    }
  }

  @override
  void render(Canvas canvas) {
    final isMax = mana >= 10;
    final pulse = isMax ? (sin(_pulsePhase) * 0.5 + 0.5) : 0.0;

    // 法力标签
    final label = TextPainter(
      text: TextSpan(
        text: '法力',
        style: TextStyle(
          color: isMax
              ? Color.lerp(const Color(0xFF2196F3), const Color(0xFFFFD700), pulse)!
              : const Color(0xFF2196F3),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, const Offset(0, 0));

    // 10颗宝石水晶（5x2 排列）
    const gemSize = 7.0;
    const gemSpacing = 13.0;
    for (int i = 0; i < 10; i++) {
      final col = i % 5;
      final row = i ~/ 5;
      final cx = col * gemSpacing + gemSize;
      final cy = 16 + row * (gemSize * 2 + 4);
      final filled = i < mana;
      final glow = filled ? (isMax ? pulse : 0.0) : 0.0;
      _drawGem(canvas, Offset(cx, cy), gemSize, filled, glow);
    }

    // 数值显示
    final tp = TextPainter(
      text: TextSpan(
        text: '$mana/10',
        style: TextStyle(
          color: isMax
              ? Color.lerp(const Color(0xFF2196F3), const Color(0xFFFFD700), pulse)!
              : Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(55, 58));
  }
}

/// 线条组件 (用于道路分隔)
class LineComponent extends PositionComponent {
  final Vector2 from;
  final Vector2 to;
  final Color color;
  final double strokeWidth;

  LineComponent({
    required this.from,
    required this.to,
    required this.color,
    required this.strokeWidth,
  }) : super(position: Vector2.zero(), size: Vector2.zero());

  @override
  void render(Canvas canvas) {
    canvas.drawLine(from.toOffset(), to.toOffset(), Paint()
      ..color = color
      ..strokeWidth = strokeWidth);
  }
}

// ════════════════════════════════════════════════════════════════════════════
// 治疗飘浮特效组件
// ════════════════════════════════════════════════════════════════════════════

class _HealParticleComponent extends PositionComponent {
  final int healAmount;
  double _elapsed = 0;
  final double duration = 1.2;
  final List<_HealParticle> _particles = [];

  _HealParticleComponent({
    required Vector2 position,
    required this.healAmount,
  }) : super(position: position, size: Vector2.zero()) {
    final random = Random();
    for (int i = 0; i < 10; i++) {
      _particles.add(_HealParticle(
        x: (random.nextDouble() - 0.5) * 40,
        speed: 60 + random.nextDouble() * 40,
        size: 5 + random.nextDouble() * 4,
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
    final progress = _elapsed / duration;
    final opacity = (1 - progress).clamp(0.0, 1.0);

    if (progress < 0.6) {
      final textScale = 1.0 + (1 - progress / 0.3) * 0.5;
      final tp = TextPainter(
        text: TextSpan(
          text: '+$healAmount',
          style: TextStyle(
            fontSize: 18 * textScale,
            fontWeight: FontWeight.bold,
            color: Colors.green.withAlpha((opacity * 255).round()),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -30 - progress * 25));
    }

    for (final p in _particles) {
      final yOff = -p.speed * progress;
      final xOff = p.x * sin(progress * pi * 2);
      canvas.drawCircle(
        Offset(xOff, yOff),
        p.size * (1 - progress * 0.5),
        Paint()
          ..color = Colors.lightGreenAccent.withAlpha((opacity * 200).round())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }
}

class _HealParticle {
  final double x;
  final double speed;
  final double size;
  _HealParticle({required this.x, required this.speed, required this.size});
}

// ════════════════════════════════════════════════════════════════════════════
// 护盾获得特效组件
// ════════════════════════════════════════════════════════════════════════════

class _ShieldParticleComponent extends PositionComponent {
  double _elapsed = 0;
  final double duration = 1.0;
  final List<_ShieldParticle> _particles = [];

  _ShieldParticleComponent({required Vector2 position})
      : super(position: position, size: Vector2.zero()) {
    final random = Random();
    for (int i = 0; i < 8; i++) {
      _particles.add(_ShieldParticle(
        angle: random.nextDouble() * pi * 2,
        speed: 30 + random.nextDouble() * 30,
        size: 4 + random.nextDouble() * 4,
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
    final progress = _elapsed / duration;
    final opacity = (1 - progress).clamp(0.0, 1.0);

    for (final p in _particles) {
      final dist = p.speed * progress;
      final x = cos(p.angle) * dist;
      final y = sin(p.angle) * dist - 20 * progress;
      canvas.drawCircle(
        Offset(x, y),
        p.size * (1 - progress * 0.5),
        Paint()
          ..color = Colors.cyanAccent.withAlpha((opacity * 200).round())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }
}

class _ShieldParticle {
  final double angle;
  final double speed;
  final double size;
  _ShieldParticle({required this.angle, required this.speed, required this.size});
}

/// 全屏闪烁特效（暴击/胜利/失败时使用）
class _ScreenFlash extends PositionComponent {
  final Color color;
  final double duration;
  double _elapsed = 0;

  _ScreenFlash({required this.color, this.duration = 0.2});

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
    final t = (_elapsed / duration).clamp(0.0, 1.0);
    // 快入快出：前20%变亮，后80%渐暗
    double opacity;
    if (t < 0.2) {
      opacity = t / 0.2;
    } else {
      opacity = 1.0 - (t - 0.2) / 0.8;
    }
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = color.withAlpha((opacity * 180).round()),
    );
  }
}
/// 胜利金色粒子（从上往下落的星星）
class _VictoryParticle extends PositionComponent {
  final Vector2 velocity;
  double _elapsed = 0;
  static const _lifespan = 2.0;

  _VictoryParticle({required Vector2 position, required this.velocity})
      : super(position: position);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position = Vector2(
      position.x + velocity.x * dt,
      position.y + velocity.y * dt,
    );
    if (_elapsed >= _lifespan) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = _elapsed / _lifespan;
    final opacity = (1 - t).clamp(0.0, 1.0);
    // 绘制一个小星星形状
    final colors = [Colors.yellow, const Color(0xFFFFD700), Colors.orange];
    final color = colors[(position.x ~/ 50) % colors.length];
    final size = 4.0 + (1 - t) * 4;
    canvas.drawCircle(
      Offset(position.x, position.y),
      size,
      Paint()..color = color.withAlpha((opacity * 255).round()),
    );
    // 高光
    canvas.drawCircle(
      Offset(position.x - 1, position.y - 1),
      size * 0.3,
      Paint()..color = Colors.white.withAlpha((opacity * 200).round()),
    );
  }
}
