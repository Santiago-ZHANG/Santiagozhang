import 'dart:collection';
import 'package:flutter/material.dart';
import '../core/battle_system.dart';
import '../models/card.dart';

/// 对战 Provider - 管理对战状态
class BattleProvider extends ChangeNotifier {
  BattleSystem? _battle;
  BattleState? _state;
  bool _isPlayerTurn = true;
  int? _selectedLane;
  GameCard? _selectedCard;
  BattleResult? _battleResult;
  bool _isBattleActive = false;

  /// 战斗日志（最近10条）
  final Queue<String> _combatLog = Queue();
  static const int _maxLogEntries = 10;

  BattleSystem? get battle => _battle;
  BattleState? get state => _state;
  bool get isPlayerTurn => _isPlayerTurn;
  int? get selectedLane => _selectedLane;
  GameCard? get selectedCard => _selectedCard;
  BattleResult? get battleResult => _battleResult;
  bool get isBattleActive => _isBattleActive;
  List<String> get combatLog => _combatLog.toList();

  /// 添加战斗日志
  void addLog(String message) {
    _combatLog.add(message);
    while (_combatLog.length > _maxLogEntries) {
      _combatLog.removeFirst();
    }
    notifyListeners();
  }

  /// 开始新对战
  void startBattle(List<GameCard> playerCards) {
    _battle = BattleSystem();
    _battle!.initBattle(playerCards);
    _battle!.setLogCallback(addLog);
    _state = _battle!.getState();
    _isPlayerTurn = true;
    _selectedLane = null;
    _selectedCard = null;
    _battleResult = null;
    _isBattleActive = true;
    _combatLog.clear();
    addLog('⚔️ 对战开始！');
    notifyListeners();
  }

  /// 选择卡牌
  void selectCard(GameCard? card) {
    if (_selectedCard?.id == card?.id) {
      _selectedCard = null;
    } else {
      _selectedCard = card;
    }
    notifyListeners();
  }

  /// 选择线路
  void selectLane(int? lane) {
    if (_selectedLane == lane) {
      _selectedLane = null;
    } else {
      _selectedLane = lane;
    }
    notifyListeners();
  }

  /// 打出手牌
  bool playCard() {
    if (_battle == null || _selectedCard == null || _selectedLane == null) {
      return false;
    }

    final cardName = _selectedCard!.name;
    final laneNum = _selectedLane! + 1;
    final success = _battle!.playCard(
      _selectedCard!,
      _selectedLane!,
      isPlayer: true,
    );

    if (success) {
      addLog('📤 你出牌「$cardName」至线路$laneNum');
      _selectedCard = null;
      _selectedLane = null;
      _state = _battle!.getState();

      // 检查胜利
      final result = _battle!.checkWinner();
      if (result != null) {
        _battleResult = result;
        _isBattleActive = false;
      }

      notifyListeners();
    }

    return success;
  }

  /// 结束回合
  void endTurn() {
    if (_battle == null) return;

    addLog(_isPlayerTurn ? '🔚 你结束回合' : '🤖 敌方结束回合');
    _battle!.endTurn();
    _state = _battle!.getState();
    _isPlayerTurn = _battle!.isPlayerTurn;
    _selectedCard = null;
    _selectedLane = null;

    // 检查胜利
    final result = _battle!.checkWinner();
    if (result != null) {
      _battleResult = result;
      _isBattleActive = false;
    }

    notifyListeners();
  }

  /// 获取敌方意图描述
  String getEnemyIntentDescription() {
    if (_state == null) return '';
    final enemyHand = _state!.enemyHand;
    final enemyMana = _state!.enemyMana;

    if (enemyHand.isEmpty) return '无牌';

    final playableCards = enemyHand.where((c) => c.stats.cost <= enemyMana).toList();
    if (playableCards.isEmpty) {
      return '手牌${enemyHand.length}张（费不足）';
    }
    if (playableCards.any((c) => c.type == CardType.unit)) {
      return '可能进攻';
    }
    return '可能出牌';
  }

  IconData get enemyIntentIcon {
    if (_state == null) return Icons.psychology;
    final enemyHand = _state!.enemyHand;
    final enemyMana = _state!.enemyMana;
    if (enemyHand.isEmpty) return Icons.hourglass_empty;
    final playable = enemyHand.where((c) => c.stats.cost <= enemyMana).toList();
    if (playable.isEmpty) return Icons.lock;
    if (playable.any((c) => c.type == CardType.unit)) return Icons.flash_on;
    return Icons.auto_awesome;
  }

  /// 重置对战
  void resetBattle() {
    _battle = null;
    _state = null;
    _isPlayerTurn = true;
    _selectedLane = null;
    _selectedCard = null;
    _battleResult = null;
    _isBattleActive = false;
    notifyListeners();
  }

  /// 检查是否可以选择卡牌
  bool get canPlayCard {
    return _selectedCard != null &&
        _selectedLane != null &&
        _isPlayerTurn &&
        _isBattleActive &&
        (_selectedCard!.stats.cost <= (_state?.playerMana ?? 0));
  }
}
