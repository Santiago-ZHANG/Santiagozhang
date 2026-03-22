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

  BattleSystem? get battle => _battle;
  BattleState? get state => _state;
  bool get isPlayerTurn => _isPlayerTurn;
  int? get selectedLane => _selectedLane;
  GameCard? get selectedCard => _selectedCard;
  BattleResult? get battleResult => _battleResult;
  bool get isBattleActive => _isBattleActive;

  /// 开始新对战
  void startBattle(List<GameCard> playerCards) {
    _battle = BattleSystem();
    _battle!.initBattle(playerCards);
    _state = _battle!.getState();
    _isPlayerTurn = true;
    _selectedLane = null;
    _selectedCard = null;
    _battleResult = null;
    _isBattleActive = true;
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

    final success = _battle!.playCard(
      _selectedCard!,
      _selectedLane!,
      isPlayer: true,
    );

    if (success) {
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
