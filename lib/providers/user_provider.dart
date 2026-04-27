import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// 对战记录条目
class MatchRecord {
  final DateTime timestamp;
  final bool isWin;
  final int playerHealth;
  final int enemyHealth;
  final int turns;
  final int cardsPlayed;

  MatchRecord({
    required this.timestamp,
    required this.isWin,
    required this.playerHealth,
    required this.enemyHealth,
    required this.turns,
    required this.cardsPlayed,
  });

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'isWin': isWin,
    'playerHealth': playerHealth,
    'enemyHealth': enemyHealth,
    'turns': turns,
    'cardsPlayed': cardsPlayed,
  };

  factory MatchRecord.fromJson(Map<String, dynamic> json) => MatchRecord(
    timestamp: DateTime.parse(json['timestamp'] as String),
    isWin: json['isWin'] as bool,
    playerHealth: json['playerHealth'] as int,
    enemyHealth: json['enemyHealth'] as int,
    turns: json['turns'] as int,
    cardsPlayed: json['cardsPlayed'] as int,
  );
}

/// 用户 Provider - 管理用户数据、金币、段位
class UserProvider extends ChangeNotifier {
  static const String _userKey = 'card_realm_user';

  User? _user;
  bool _isLoading = true;

  User? get user => _user;
  bool get isLoading => _isLoading;

  // Convenience getters
  int get coins => _user?.coins ?? 0;
  int get freeCardCredits => _user?.freeCardCredits ?? 50;
  String get rank => _user?.rank ?? '青铜';
  int get ladderStars => _user?.ladderStars ?? 0;
  String get starsDisplay => _user?.starsDisplay ?? '☆';
  int get winRate => _user?.winRate ?? 0;
  int get totalWins => _user?.totalWins ?? 0;
  int get totalLosses => _user?.totalLosses ?? 0;
  String get playerName => _user?.name ?? '玩家';
  String get playerId => _user?.id ?? '';

  // ─── 对战记录 ──────────────────────────────────────────────────────────────
  static const int _maxHistory = 30;
  List<MatchRecord> _matchHistory = [];
  List<MatchRecord> get matchHistory => List.unmodifiable(_matchHistory);

  /// 当前连胜场数（从最近一场往前数）
  int get currentWinStreak {
    int streak = 0;
    for (final m in _matchHistory) {
      if (m.isWin) streak++;
      else break;
    }
    return streak;
  }

  /// 当前连败场数
  int get currentLossStreak {
    int streak = 0;
    for (final m in _matchHistory) {
      if (!m.isWin) streak++;
      else break;
    }
    return streak;
  }

  /// 最高连胜
  int get maxWinStreak {
    int best = 0, current = 0;
    for (final m in _matchHistory) {
      if (m.isWin) { current++; if (current > best) best = current; }
      else current = 0;
    }
    return best;
  }

  Future<void> recordMatch({
    required bool isWin,
    required int playerHealth,
    required int enemyHealth,
    required int turns,
    required int cardsPlayed,
  }) async {
    _matchHistory.insert(
      0,
      MatchRecord(
        timestamp: DateTime.now(),
        isWin: isWin,
        playerHealth: playerHealth,
        enemyHealth: enemyHealth,
        turns: turns,
        cardsPlayed: cardsPlayed,
      ),
    );
    if (_matchHistory.length > _maxHistory) {
      _matchHistory.removeLast();
    }
    // 天梯星星更新
    if (_user != null) {
      _user!.onLadderResult(isWin: isWin);
      await _saveUser();
    }
    await _saveMatchHistory();
    notifyListeners();
  }

  Future<void> _saveMatchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _matchHistory.map((r) => r.toJson()).toList();
      await prefs.setString('card_realm_match_history', jsonEncode(data));
    } catch (_) {}
  }

  Future<void> _loadMatchHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('card_realm_match_history');
      if (data != null) {
        final list = jsonDecode(data) as List;
        _matchHistory = list
            .map((e) => MatchRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
  }

  UserProvider() {
    _loadUser();
    _loadMatchHistory();
  }

  Future<void> _loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);

      if (userJson != null) {
        _user = User.fromJson(jsonDecode(userJson));
      } else {
        _user = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: '玩家${DateTime.now().millisecondsSinceEpoch % 10000}',
        );
        await _saveUser();
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
      _user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '玩家',
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveUser() async {
    if (_user == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(_user!.toJson()));
    } catch (e) {
      debugPrint('Error saving user: $e');
    }
  }

  Future<void> addCoins(int amount) async {
    if (_user == null) return;
    _user!.coins += amount;
    await _saveUser();
    notifyListeners();
  }

  Future<bool> spendCoins(int amount) async {
    if (_user == null || _user!.coins < amount) return false;
    _user!.coins -= amount;
    await _saveUser();
    notifyListeners();
    return true;
  }

  bool useCardCredit() {
    if (_user == null || _user!.freeCardCredits <= 0) return false;
    _user!.freeCardCredits--;
    _saveUser();
    notifyListeners();
    return true;
  }

  Future<void> addCardCredits(int amount) async {
    if (_user == null) return;
    _user!.freeCardCredits += amount;
    await _saveUser();
    notifyListeners();
  }

  Future<void> recordWin() async {
    if (_user == null) return;
    _user!.addWin();
    await _saveUser();
    notifyListeners();
  }

  Future<void> recordLoss() async {
    if (_user == null) return;
    _user!.addLoss();
    await _saveUser();
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    if (_user == null) return;
    _user!.name = name;
    await _saveUser();
    notifyListeners();
  }

  Future<void> addSkin(String skinId) async {
    if (_user == null) return;
    if (!_user!.ownedSkins.contains(skinId)) {
      _user!.ownedSkins.add(skinId);
      await _saveUser();
      notifyListeners();
    }
  }

  Future<void> addCardFrame(String frameId) async {
    if (_user == null) return;
    if (!_user!.ownedCardFrames.contains(frameId)) {
      _user!.ownedCardFrames.add(frameId);
      await _saveUser();
      notifyListeners();
    }
  }
}
