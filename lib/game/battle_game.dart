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

    // 突进
    await attacker.animateAttack(targetSlotPos);

    // 命中特效
    final target = _cardSprites[event.targetId];
    if (target != null) {
      target.playHitEffect();
      target.showDamageNumber(event.damage);
    } else {
      // 直击基地特效
      playSpellEffect(
        targetSlotPos,
        event.isPlayerAttacking ? const Color(0xFFFF5722) : const Color(0xFF2196F3),
      );
    }

    // 返回
    await attacker.animateReturn();
  }

  Vector2 _slotPosition(int lane, int slot, {required bool isPlayer}) {
    final laneWidth = size.x / 3;
    final laneX = lane * laneWidth;
    final laneY = isPlayer ? size.y * 0.35 : size.y * 0.55;
    return Vector2(laneX + slot * 90.0 + 10, laneY + 30);
  }

  void _playDirectHitEffect(BattleEvent event) {
    // 直击玩家 - 目标位置是对方基地中心
    final targetPos = Vector2(
      (event.targetLane ?? 1) * size.x / 3 + size.x / 6,
      event.isPlayerAttacking ? size.y * 0.05 : size.y * 0.95,
    );
    final attacker = _cardSprites[event.attackerId];
    if (attacker != null) {
      _ = attacker.animateAttack(targetPos).then((_) => attacker.animateReturn());
    }
    playSpellEffect(
      targetPos,
      event.isPlayerAttacking ? const Color(0xFFFF5722) : const Color(0xFF2196F3),
    );
  }

  void _playDeathEffect(BattleEvent event) {
    final target = _cardSprites[event.targetId];
    if (target != null) {
      target.playDeathAnimation().then((_) {
        _cardSprites.remove(event.targetId);
        target.removeFromParent();
      });
    }
  }

  void _playDamageNumber(BattleEvent event) {
    final target = _cardSprites[event.targetId];
    target?.showDamageNumber(event.damage);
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
    // 选中卡牌高亮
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

    // 获取目标坐标
    final targetLaneComp =
        targetIsPlayer ? _playerLanes![targetLane] : _enemyLanes![targetLane];
    final targetSprite = targetLaneComp.children
        .whereType<CardSprite>()
        .where((s) => s.slot == targetSlot)
        .firstOrNull;

    final targetPos = targetSprite?.position ?? targetLaneComp.position;

    // 突进动画
    await attacker.animateAttack(targetPos);

    // 命中粒子特效
    if (targetSprite != null) {
      targetSprite.playHitEffect();
    }

    // 攻击后摇
    await attacker.animateReturn();
  }

  /// 播放法术/技能特效
  void playSpellEffect(Vector2 position, Color color) {
    add(ParticleEffectComponent(
      position: position,
      particle: MovingParticle(
        speed: 100,
        size: 10,
        color: color,
        direction: pi / 2,
        directionVariation: pi,
      ),
    ));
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

/// 卡牌精灵组件
class CardSprite extends PositionComponent with TapCallbacks {
  final BattleCard battleCard;
  int laneIndex;
  int slot;
  final bool isPlayerCard;
  bool isSelected = false;
  final Function(String cardId, int lane)? onTap;

  CardSprite({
    required this.battleCard,
    required this.laneIndex,
    required this.slot,
    required this.isPlayerCard,
    this.onTap,
  }) : super(
          size: Vector2(80, 110),
          position: _slotPosition(slot),
        );

  static Vector2 _slotPosition(int slot) {
    return Vector2(slot * 90.0 + 10, 30);
  }

  @override
  Vector2 get position => super.position;

  set targetSlot(int s) {
    slot = s;
  }

  void updateBattleCard(BattleCard bc) {
    // 更新战斗状态
    if (bc.currentHp != battleCard.currentHp) {
      battleCard.currentHp = bc.currentHp;
      // HP 变化数字动画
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

    textPainter.paint(
      canvas,
      Offset((size.x - textPainter.width) / 2, 4),
    );

    // HP / ATK 显示
    _drawStat(canvas, '❤️', battleCard.actualHp.toString(),
        Offset(4, size.y - 20));
    _drawStat(canvas, '⚔️', battleCard.actualAttack.toString(),
        Offset(size.x - 24, size.y - 20));

    // 攻击警告 (如果已攻击过)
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

  Future<void> animateAttack(Vector2 target) async {
    final original = position.clone();
    final adjustedTarget = Vector2(target.x, target.y - 20);
    const duration = 0.15;
    const steps = 9; // ~0.15s at 60fps

    for (int i = 1; i <= steps; i++) {
      final t = i / steps;
      position = Vector2(
        original.x + (adjustedTarget.x - original.x) * t,
        original.y + (adjustedTarget.y - original.y) * t,
      );
      await Future.delayed(const Duration(milliseconds: 16));
    }
    position = adjustedTarget;
  }

  Future<void> animateReturn() async {
    final original = position.clone();
    final startPos = position.clone();
    const duration = 0.15;
    const steps = 9;

    for (int i = 1; i <= steps; i++) {
      final t = i / steps;
      position = Vector2(
        startPos.x + (original.x - startPos.x) * t,
        startPos.y + (original.y - startPos.y) * t,
      );
      await Future.delayed(const Duration(milliseconds: 16));
    }
    position = original;
  }

  void playHitEffect() {
    // 闪烁红色
    final original = priority;
    priority = 999;
    Future.delayed(const Duration(milliseconds: 100), () {
      priority = original;
    });
  }

  /// 显示伤害数字
  void showDamageNumber(int damage) {
    if (damage <= 0) return;
    final dmgText = DamageText(
      text: '-$damage',
      position: Vector2(size.x / 2 - 10, -10),
    );
    parent?.add(dmgText);
  }

  /// 部署入场动画
  void playDeployAnimation() {
    // 从透明渐入 + 轻微放大
    final originalScale = scale.scale(Vector2.all(0.5));
    scale = originalScale;
    final targetScale = Vector2.all(1.0);

    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 16));
      scale = Vector2(
        scale.x + (targetScale.x - scale.x) * 0.2,
        scale.y + (targetScale.y - scale.y) * 0.2,
      );
      return (scale.x - targetScale.x).abs() > 0.01;
    });
  }

  /// 死亡动画
  Future<void> playDeathAnimation() async {
    // 向上飘散 + 渐隐
    final originalY = position.y;
    for (int i = 0; i < 10; i++) {
      await Future.delayed(const Duration(milliseconds: 30));
      position = Vector2(position.x, position.y - 5);
    }
  }

  @override
  bool onTapDown(TapDownEvent event) {
    onTap?.call(battleCard.card.id, laneIndex);
    return true;
  }
}

/// 伤害数字漂浮组件
class DamageText extends PositionComponent {
  final String text;

  DamageText({required this.text, required Vector2 position})
      : super(position: position, size: Vector2(60, 20));

  @override
  void render(Canvas canvas) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFFFF5252),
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
    position = Vector2(position.x, position.y - 1);
    // 向上飘动
    final opacity = opacity < 0 ? 0 : opacity - 0.05;
    // 渐隐后移除
    if (opacity <= 0) {
      removeFromParent();
    }
  }
}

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

    canvas.drawRect(
      toRect(),
      Paint()..color = color,
    );

    // 道路名
    final label = TextPainter(
      text: TextSpan(
        text: isPlayer ? '我方线路${laneIndex + 1}' : '敌方线路${laneIndex + 1}',
        style: TextStyle(
          color: Colors.white.withAlpha(80),
          fontSize: 10,
        ),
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
    // 背景
    canvas.drawRRect(
      RRect.fromRectAndRadius(toRect(), const Radius.circular(10)),
      Paint()..color = Colors.grey.shade800,
    );

    // 血条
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

    // 文字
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
          ..color = filled
              ? const Color(0xFF2196F3)
              : Colors.grey.shade700,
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
