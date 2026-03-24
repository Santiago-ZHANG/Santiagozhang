import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import '../core/battle_system.dart';
import '../models/card.dart';

/// Flame 战场游戏核心
/// 负责渲染 3 线路战场、单位移动、攻击动画、特效粒子
class FlameBattleGame extends FlameGame with TapCallbacks {
  final BattleSystem battleSystem;

  FlameBattleGame({required this.battleSystem});

  // 组件引用
  final Map<String, CardSprite> _cardSprites = {};
  LaneComponent[]? _playerLanes;
  LaneComponent[]? _enemyLanes;
  HealthBarComponent? _playerHealthBar;
  HealthBarComponent? _enemyHealthBar;
  ManaDisplayComponent? _manaDisplay;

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
    }
  }

  void _playDeployEffect(BattleEvent event) {
    final sprite = _cardSprites[event.attackerId];
    if (sprite != null) {
      sprite.playDeployAnimation();
      // 部署粒子特效
      _addParticleEffect(
        sprite.absoluteCenter,
        _deployParticleColor(sprite.battleCard.card.rarity),
        ParticleGenerator(
          lifespan: 0.6,
          count: 20,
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
    final attacker = _cardSprites[event.attackerId];
    if (attacker == null) return;

    // 计算目标槽位置
    final targetSlotPos = _slotPosition(
      event.targetLane ?? 0,
      event.targetSlot ?? 0,
      isPlayer: !event.isPlayerAttacking,
    );

    // 突进动画（非阻塞）
    attacker.animateAttackTo(targetSlotPos);

    // 延迟后在目标位置播放命中特效
    await Future.delayed(const Duration(milliseconds: 150));

    // 命中特效
    final target = _cardSprites[event.targetId];
    final particleColor = event.isPlayerAttacking
        ? const Color(0xFF2196F3)
        : const Color(0xFFFF5722);

    if (target != null) {
      target.playHitEffect();
      target.showDamageNumber(event.damage);
      // 命中粒子
      _addParticleEffect(
        target.absolutePosition,
        particleColor,
        _makeHitParticles(particleColor),
      );
    } else {
      // 直击基地特效
      _addParticleEffect(targetSlotPos, particleColor, _makeHitParticles(particleColor));
    }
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
    if (attacker != null) {
      attacker.animateAttackTo(targetPos);
    }

    final particleColor = event.isPlayerAttacking
        ? const Color(0xFFFF5722)
        : const Color(0xFF2196F3);

    _addParticleEffect(targetPos, particleColor, _makeHitParticles(particleColor));
  }

  void _playDeathEffect(BattleEvent event) {
    final target = _cardSprites[event.targetId];
    if (target != null) {
      // 死亡飘散动画
      target.playDeathAnimation();
      // 死亡粒子
      _addParticleEffect(
        target.absolutePosition,
        _rarityColor(target.battleCard.card.rarity),
        _makeDeathParticles(_rarityColor(target.battleCard.card.rarity)),
      );
    }
  }

  void _playDamageNumber(BattleEvent event) {
    final target = _cardSprites[event.targetId];
    target?.showDamageNumber(event.damage);
  }

  Particle _makeHitParticles(Color color) {
    return ParticleGenerator(
      lifespan: 0.4,
      count: 12,
      speed: 150,
      spread: pi * 2,
      colors: [color, color.withAlpha(180), Colors.white],
      size: 6,
    );
  }

  Particle _makeDeathParticles(Color cardColor) {
    return ParticleGenerator(
      lifespan: 0.8,
      count: 25,
      speed: 180,
      spread: pi * 2,
      colors: [cardColor, Colors.grey, Colors.black87],
      size: 10,
    );
  }

  Color _deployParticleColor(CardRarity rarity) => _rarityColor(rarity);

  void _addParticleEffect(Vector2 position, Color color, Particle particle) {
    add(ParticleEffectComponent(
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
    _playerHealthBar?.updateHp(battleSystem.playerHealth);
    _enemyHealthBar?.updateHp(battleSystem.enemyHealth);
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
          onTap: () => _onCardTapped(cardId, laneIndex),
        );
        _cardSprites[cardId] = sprite;
        laneComp.add(sprite);
      }
    }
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

    await Future.delayed(const Duration(milliseconds: 150));

    if (targetSprite != null) {
      targetSprite.playHitEffect();
    }
  }

  /// 刷新战场显示
  void refresh() {
    _syncFieldCards();
  }

  @override
  void update(double dt) {
    super.update(dt);
  }
}

// ---------------------------------------------------------------------------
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
  Vector2 get position => super.position;

  set targetSlot(int s) {
    slot = s;
    _homePosition = _slotPosition(s);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _updateAnimation(dt);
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
        RRect.fromRectAndRadius(toRect().deflate(-3), const Radius.circular(4)),
        Paint()
          ..color = const Color(0xFFFFEB3B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    // 卡牌背景
    final bgPaint = Paint()..color = rarityColor.withAlpha(220);
    canvas.drawRRect(
      RRect.fromRectAndRadius(toRect(), const Radius.circular(8)),
      bgPaint,
    );

    // 边框
    canvas.drawRRect(
      RRect.fromRectAndRadius(toRect(), const Radius.circular(8)),
      Paint()
        ..color = rarityColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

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

    textPainter.paint(canvas, Offset((size.x - textPainter.width) / 2, 4));

    // HP / ATK 显示
    _drawStat(canvas, '❤️', battleCard.actualHp.toString(),
        Offset(4, size.y - 20));
    _drawStat(canvas, '⚔️', battleCard.actualAttack.toString(),
        Offset(size.x - 24, size.y - 20));

    // 攻击警告
    if (!battleCard.canAttack && isPlayerCard) {
      canvas.drawRect(
        toRect().deflate(2),
        Paint()..color = Colors.black.withAlpha(50),
      );
    }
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

  Color _rarityColor(CardRarity rarity) {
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

  // -------------------------------------------------------------------------
  // 非阻塞动画 — 状态机 + update() 驱动
  // -------------------------------------------------------------------------

  static const double _attackDuration = 0.15;
  static const double _returnDuration = 0.15;
  static const double _deployDuration = 0.3;
  static const double _deathDuration = 0.4;

  _AnimState _animState = _AnimState.idle;
  Vector2 _animStart = Vector2.zero();
  Vector2 _animTarget = Vector2.zero();
  double _animElapsed = 0;
  bool _isReturning = false;
  Vector2 _preAttackHome = Vector2.zero();
  Vector2 _scaleFrom = Vector2.all(1.0);
  Vector2 _scaleTo = Vector2.all(1.0);

  /// 攻击突进动画（非阻塞，在 update() 里执行）
  void animateAttackTo(Vector2 target) {
    if (_animState != _AnimState.idle) return; // 动画中禁止新动画
    _animState = _AnimState.attacking;
    _animStart = position.clone();
    _animTarget = Vector2(target.x, target.y - 20);
    _animElapsed = 0;
    _isReturning = false;
    _preAttackHome = _homePosition;
  }

  void _updateAnimation(double dt) {
    if (_animState == _AnimState.idle) return;

    _animElapsed += dt;

    if (_animState == _AnimState.attacking) {
      if (!_isReturning) {
        // 突进阶段
        final t = (_animElapsed / _attackDuration).clamp(0.0, 1.0);
        final easeT = t * t;
        position = Vector2(
          _animStart.x + (_animTarget.x - _animStart.x) * easeT,
          _animStart.y + (_animTarget.y - _animStart.y) * easeT,
        );
        if (t >= 1.0) {
          _isReturning = true;
          _animElapsed = 0;
          position = _animTarget;
        }
      } else {
        // 返回阶段
        final t = (_animElapsed / _returnDuration).clamp(0.0, 1.0);
        final easeT = 1 - (1 - t) * (1 - t);
        position = Vector2(
          _animTarget.x + (_preAttackHome.x - _animTarget.x) * easeT,
          _animTarget.y + (_preAttackHome.y - _animTarget.y) * easeT,
        );
        if (t >= 1.0) {
          position = _preAttackHome;
          _animState = _AnimState.idle;
        }
      }
    } else if (_animState == _AnimState.deploying) {
      // 部署动画：从 0.5 缩放到 1.0
      final t = (_animElapsed / _deployDuration).clamp(0.0, 1.0);
      final easeT = 1 - (1 - t) * (1 - t); // ease out
      scale = Vector2(
        _scaleFrom.x + (_scaleTo.x - _scaleFrom.x) * easeT,
        _scaleFrom.y + (_scaleTo.y - _scaleFrom.y) * easeT,
      );
      if (t >= 1.0) {
        scale = _scaleTo;
        _animState = _AnimState.idle;
      }
    } else if (_animState == _AnimState.dying) {
      // 死亡动画：向上飘 + 渐隐
      final t = (_animElapsed / _deathDuration).clamp(0.0, 1.0);
      position = Vector2(
        _animStart.x,
        _animStart.y - t * 40,
      );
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

  void playHitEffect() {
    // 通过优先级闪烁来表现受击，延迟恢复
    final originalPriority = priority;
    priority = 999;
    // 使用游戏内的 timer 来延迟恢复
    if (game != null) {
      game!.add(_HitFlashComponent(
        sprite: this,
        originalPriority: originalPriority,
        delay: 0.1,
      ));
    }
  }

  /// 显示伤害数字
  void showDamageNumber(int damage) {
    if (damage <= 0) return;
    final dmgText = DamageText(
      text: '-$damage',
      position: Vector2(absolutePosition.x + size.x / 2 - 10,
                        absolutePosition.y - 10),
    );
    game?.add(dmgText);
  }

  /// 部署入场动画
  void playDeployAnimation() {
    if (_animState != _AnimState.idle) return;
    _animState = _AnimState.deploying;
    _scaleFrom = Vector2.all(0.5);
    _scaleTo = Vector2.all(1.0);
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

class _HitFlashComponent extends PositionComponent {
  final CardSprite sprite;
  final int originalPriority;
  final double delay;
  double _elapsed = 0;

  _HitFlashComponent({
    required this.sprite,
    required this.originalPriority,
    required this.delay,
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

// ---------------------------------------------------------------------------
// 伤害数字漂浮组件
// ---------------------------------------------------------------------------

/// 伤害数字漂浮组件
class DamageText extends PositionComponent {
  final String text;
  double _elapsed = 0;
  final double duration = 1.0;

  DamageText({required this.text, required Vector2 position})
      : super(position: position, size: Vector2(60, 20));

  @override
  void render(Canvas canvas) {
    final progress = _elapsed / duration;
    final opacity = (1 - progress).clamp(0.0, 1.0);

    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: const Color(0xFFFF5252).withAlpha((opacity * 255).round()),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset.zero);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position = Vector2(position.x, position.y - 0.8);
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

  LaneComponent({
    required this.laneIndex,
    required this.isPlayer,
    required double width,
    required double height,
    required Vector2 position,
  }) : super(size: Vector2(width, height), position: position);

  @override
  void render(Canvas canvas) {
    final color = isPlayer
        ? const Color(0xFF1A73E8).withAlpha(30)
        : const Color(0xFFEA4335).withAlpha(30);

    canvas.drawRect(toRect(), Paint()..color = color);

    final label = TextPainter(
      text: TextSpan(
        text: isPlayer ? '我方线路${laneIndex + 1}' : '敌方线路${laneIndex + 1}',
        style: TextStyle(color: Colors.white.withAlpha(80), fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(size.x - label.width - 4, 4));
  }
}

/// 生命值条组件
class HealthBarComponent extends PositionComponent {
  int currentHp;
  final int maxHp;
  final bool isPlayer;

  HealthBarComponent({
    required Vector2 position,
    required this.currentHp,
    required this.maxHp,
    required this.isPlayer,
  }) : super(position: position, size: Vector2(150, 20));

  void updateHp(int hp) {
    currentHp = hp;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(toRect(), const Radius.circular(10)),
      Paint()..color = Colors.grey.shade800,
    );

    final ratio = (currentHp / maxHp).clamp(0.0, 1.0);
    final fillWidth = size.x * ratio;
    final color = ratio > 0.5
        ? const Color(0xFF4CAF50)
        : ratio > 0.25
            ? const Color(0xFFFF9800)
            : const Color(0xFFF44336);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, fillWidth, size.y),
        const Radius.circular(10),
      ),
      Paint()..color = color,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '$currentHp / $maxHp',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.x - tp.width) / 2, (size.y - tp.height) / 2));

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

/// 法力水晶显示
class ManaDisplayComponent extends PositionComponent {
  int mana;

  ManaDisplayComponent({
    required Vector2 position,
    required this.mana,
  }) : super(position: position, size: Vector2(60, 60));

  void updateMana(int m) {
    mana = m;
  }

  @override
  void render(Canvas canvas) {
    for (int i = 0; i < 10; i++) {
      final filled = i < mana;
      final cx = 6 + i * 6.0;
      canvas.drawCircle(
        Offset(cx, 30),
        4,
        Paint()
          ..color = filled ? const Color(0xFF2196F3) : Colors.grey.shade700!,
      );
    }

    final tp = TextPainter(
      text: TextSpan(
        text: '法力 $mana/10',
        style: const TextStyle(
          color: Color(0xFF2196F3),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(0, 45));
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
    canvas.drawLine(from, to, Paint()
      ..color = color
      ..strokeWidth = strokeWidth);
  }
}
