import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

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
  int get winRate => _user?.winRate ?? 0;
  int get totalWins => _user?.totalWins ?? 0;
  int get totalLosses => _user?.totalLosses ?? 0;

  UserProvider() {
    _loadUser();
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
