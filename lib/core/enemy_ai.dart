import 'dart:math';
import '../models/card.dart';
import 'battle_system.dart';

/// 敌方AI决策器
/// 实现有策略的对战AI，而非随机乱打
class EnemyAI {
  final BattleSystem battle;
  final Random _random = Random();

  /// 日志回调，由 BattleProvider 传入
  final void Function(String message)? onLog;

  EnemyAI(this.battle, {this.onLog});

  void _log(String message) {
    onLog?.call('🤖 $message');
  }

  /// 执行完整AI回合
  void takeTurn() {
    // 1. 分析当前战场局势
    final situation = _analyzeSituation();

    // 2. 根据局势选择策略
    final strategy = _chooseStrategy(situation);

    // 3. 按策略出牌
    final cardsPlayed = _executeStrategy(strategy, situation);
    if (cardsPlayed > 0) {
      _log('出牌 $cardsPlayed 张');
    }

    // 4. 触发战斗阶段
    battle.combatPhase();

    // 5. 结束回合
    battle.endTurn();
    _log('结束回合');
  }

  /// 分析当前局势
  _Situation _analyzeSituation() {
    int playerLanesControlled = 0;
    int enemyLanesControlled = 0;
    int playerTotalPower = 0;
    int enemyTotalPower = 0;

    for (int lane = 0; lane < 3; lane++) {
      if (battle.playerLanes[lane]) playerLanesControlled++;
      if (battle.enemyLanes[lane]) enemyLanesControlled++;

      playerTotalPower += _lanePower(battle.playerField[lane]);
      enemyTotalPower += _lanePower(battle.enemyField[lane]);
    }

    final playerAdvantage = playerTotalPower - enemyTotalPower;
    final isLosing = playerLanesControlled > 1 ||
        battle.playerHealth < battle.enemyHealth;

    // 找出最弱线路（敌人进攻目标）
    int weakestLane = 0;
    int weakestPower = 9999;
    for (int lane = 0; lane < 3; lane++) {
      final power = _lanePower(battle.playerField[lane]);
      if (power < weakestPower) {
        weakestPower = power;
        weakestLane = lane;
      }
    }

    // 找出最强己方卡（用于重点保护/出击）
    GameCard? strongestCard = _getStrongestCard(battle.enemyHand);

    return _Situation(
      playerLanesControlled: playerLanesControlled,
      enemyLanesControlled: enemyLanesControlled,
      playerAdvantage: playerAdvantage,
      playerTotalPower: playerTotalPower,
      enemyTotalPower: enemyTotalPower,
      weakestLane: weakestLane,
      weakestLanePower: weakestPower,
      isLosing: isLosing,
      strongestCard: strongestCard,
    );
  }

  /// 选择AI策略
  _Strategy _chooseStrategy(_Situation situation) {
    // 危急情况：对方快赢了，用全力
    if (situation.playerLanesControlled >= 2 ||
        battle.playerHealth <= 10) {
      return _Strategy.aggressive;
    }

    // 局势领先：稳扎稳打
    if (situation.enemyLanesControlled >= 2 ||
        situation.enemyTotalPower > situation.playerTotalPower * 1.3) {
      return _Strategy.control;
    }

    // 前期（费用低）：铺场为主
    if (battle.enemyMana <= 3) {
      return _Strategy.earlyGame;
    }

    // 中期：平衡进攻和防守
    if (battle.enemyMana <= 6) {
      return _Strategy.balanced;
    }

    // 后期：集中火力
    return _Strategy.aggressive;
  }

  /// 执行策略
  int _executeStrategy(_Strategy strategy, _Situation situation) {
    // 按费用从高到低出牌（高费先出，避免卡手）
    final sortedHand = List<GameCard>.from(battle.enemyHand)
      ..sort((a, b) => b.stats.cost.compareTo(a.stats.cost));

    int count = 0;
    for (final card in sortedHand) {
      if (card.stats.cost > battle.enemyMana) continue;

      // 选择最优线路
      final targetLane = _chooseLaneForCard(card, strategy, situation);
      if (targetLane != null) {
        battle.playCard(card, targetLane, isPlayer: false);
        _log('打出「${card.name}」至线路${targetLane + 1}');
        count++;
      }
    }
    return count;
  }

  /// 为单张卡选择最优线路
  int? _chooseLaneForCard(
    GameCard card,
    _Strategy strategy,
    _Situation situation,
  ) {
    final emptyLanes = <int>[];
    final weakLanes = <int>[];
    final contestedLanes = <int>[];

    for (int lane = 0; lane < 3; lane++) {
      if (battle.enemyField[lane].length < 5) {
        emptyLanes.add(lane);
      }

      final pPower = _lanePower(battle.playerField[lane]);
      if (pPower <= 20) {
        weakLanes.add(lane);
      }

      if (battle.playerField[lane].isNotEmpty &&
          battle.enemyField[lane].isNotEmpty) {
        contestedLanes.add(lane);
      }
    }

    // 单位卡优先去能形成击杀/抢夺的线路
    if (card.type == CardType.unit) {
      // 有荆棘/护盾的单位优先去薄血线路
      if (card.keywords.any((k) => k.name == '荆棘' || k.name == '护盾')) {
        // 去敌人血量低的线路蹭伤害
        final hpLanes = List<int>.generate(3, (i) => i)
          ..sort((a, b) =>
              battle.playerHealth.compareTo(battle.enemyHealth));
        for (var lane in hpLanes) {
          if (battle.enemyField[lane].length < 5) return lane;
        }
      }

      // 攻击型单位集中到同一线路形成火力
      if (card.stats.attack > card.stats.hp * 0.8) {
        // 优先去已经有一张己方卡的线路（强化优势路）
        for (int lane = 0; lane < 3; lane++) {
          if (battle.enemyField[lane].isNotEmpty &&
              battle.enemyField[lane].length < 5 &&
              _lanePower(battle.enemyField[lane]) >
                  _lanePower(battle.enemyField[(lane + 1) % 3])) {
            return lane;
          }
        }
      }

      // 去最弱线路抢占领
      for (var lane in weakLanes) {
        if (battle.enemyField[lane].length < 5) return lane;
      }
    }

    // 法术卡去己方有卡的线路（强化进攻）
    if (card.type == CardType.spell) {
      for (var lane in contestedLanes) {
        if (battle.enemyField[lane].isNotEmpty &&
            battle.enemyField[lane].length < 5) {
          return lane;
        }
      }
    }

    // 有空线路优先
    for (var lane in emptyLanes) {
      return lane;
    }

    // 随机选一条能放的线路
    for (int lane = 0; lane < 3; lane++) {
      if (battle.enemyField[lane].length < 5) {
        return lane;
      }
    }

    return null;
  }

  int _lanePower(List<BattleCard?> cards) {
    int power = 0;
    for (var card in cards) {
      if (card != null && card.isAlive) {
        power += card.actualAttack + card.currentHp ~/ 2;
      }
    }
    return power;
  }

  GameCard? _getStrongestCard(List<GameCard> cards) {
    if (cards.isEmpty) return null;
    return cards.reduce((a, b) =>
        a.stats.totalPoints > b.stats.totalPoints ? a : b);
  }
}

/// 局势分析结果
class _Situation {
  final int playerLanesControlled;
  final int enemyLanesControlled;
  final int playerAdvantage;
  final int playerTotalPower;
  final int enemyTotalPower;
  final int weakestLane;
  final int weakestLanePower;
  final bool isLosing;
  final GameCard? strongestCard;

  _Situation({
    required this.playerLanesControlled,
    required this.enemyLanesControlled,
    required this.playerAdvantage,
    required this.playerTotalPower,
    required this.enemyTotalPower,
    required this.weakestLane,
    required this.weakestLanePower,
    required this.isLosing,
    this.strongestCard,
  });
}

/// AI策略
enum _Strategy {
  earlyGame,  // 前期铺场
  balanced,  // 均衡进攻
  aggressive, // 全力进攻
  control,   // 控场稳定
}
