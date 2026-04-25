import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// User service - handles user data persistence
class UserService extends ChangeNotifier {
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
  int get level => _user?.level ?? 1;
  int get exp => _user?.exp ?? 0;
  int get maxCards => _user?.maxCards ?? 30;
  List<int> get unlockedDecks => _user?.unlockedDecks ?? [1];

  UserService() {
    _loadUser();
  }

  /// Load user from storage
  Future<void> _loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);

      if (userJson != null) {
        _user = User.fromJson(jsonDecode(userJson));
      } else {
        // Create new user
        _user = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: '玩家${DateTime.now().millisecondsSinceEpoch % 10000}',
        );
        await _saveUser();
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
      // Create default user on error
      _user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '玩家',
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Save user to storage
  Future<void> _saveUser() async {
    if (_user == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(_user!.toJson()));
    } catch (e) {
      debugPrint('Error saving user: $e');
    }
  }

  /// Add coins
  Future<void> addCoins(int amount) async {
    if (_user == null) return;
    _user!.coins += amount;
    await _saveUser();
    notifyListeners();
  }

  /// Spend coins
  Future<bool> spendCoins(int amount) async {
    if (_user == null || _user!.coins < amount) return false;
    _user!.coins -= amount;
    await _saveUser();
    notifyListeners();
    return true;
  }

  /// Use free card credit
  bool useCardCredit() {
    if (_user == null || _user!.freeCardCredits <= 0) return false;
    _user!.freeCardCredits--;
    _saveUser();
    notifyListeners();
    return true;
  }

  /// Add card credits
  Future<void> addCardCredits(int amount) async {
    if (_user == null) return;
    _user!.freeCardCredits += amount;
    await _saveUser();
    notifyListeners();
  }

  /// Add experience points
  Future<void> addExp(int amount) async {
    if (_user == null) return;
    _user!.addExp(amount);
    await _saveUser();
    notifyListeners();
  }

  /// Record win (获得20经验)
  Future<void> recordWin() async {
    if (_user == null) return;
    _user!.addWin();
    _user!.addExp(20);
    await _saveUser();
    notifyListeners();
  }

  /// Record loss (获得5经验)
  Future<void> recordLoss() async {
    if (_user == null) return;
    _user!.addLoss();
    _user!.addExp(5);
    await _saveUser();
    notifyListeners();
  }

  /// Update user name
  Future<void> updateName(String name) async {
    if (_user == null) return;
    _user!.name = name;
    await _saveUser();
    notifyListeners();
  }

  /// Add owned skin
  Future<void> addSkin(String skinId) async {
    if (_user == null) return;
    if (!_user!.ownedSkins.contains(skinId)) {
      _user!.ownedSkins.add(skinId);
      await _saveUser();
      notifyListeners();
    }
  }

  /// Add owned card frame
  Future<void> addCardFrame(String frameId) async {
    if (_user == null) return;
    if (!_user!.ownedCardFrames.contains(frameId)) {
      _user!.ownedCardFrames.add(frameId);
      await _saveUser();
      notifyListeners();
    }
  }
}
