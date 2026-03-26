import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/card.dart';

/// 卡牌收藏 Provider - 管理玩家所有卡牌
/// 按卡组编号存储，每30张为一个卡组
/// 卡组编号: 1=新手组(1-30), 2=进阶组(31-60), 3=精英组(61-90)...
class CardCollection extends ChangeNotifier {
  static const String _cardsKey = 'card_realm_cards';
  static const int cardsPerDeck = 30;

  List<GameCard> _cards = [];
  bool _isLoading = true;

  List<GameCard> get cards => List.unmodifiable(_cards);
  bool get isLoading => _isLoading;
  int get totalCards => _cards.length;

  // 按稀有度统计
  Map<CardRarity, int> get rarityStats {
    final stats = <CardRarity, int>{};
    for (var rarity in CardRarity.values) {
      stats[rarity] = _cards.where((c) => c.rarity == rarity).length;
    }
    return stats;
  }

  // 按类型统计
  Map<CardType, int> get typeStats {
    final stats = <CardType, int>{};
    for (var type in CardType.values) {
      stats[type] = _cards.where((c) => c.type == type).length;
    }
    return stats;
  }

  CardCollection() {
    _loadCards();
  }

  /// 从存储加载卡牌
  Future<void> _loadCards() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cardsJson = prefs.getString(_cardsKey);

      if (cardsJson != null) {
        final List<dynamic> decoded = jsonDecode(cardsJson);
        _cards = decoded.map((json) => GameCard.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading cards: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 保存卡牌到存储
  Future<void> _saveCards() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cardsJson = jsonEncode(_cards.map((c) => c.toJson()).toList());
      await prefs.setString(_cardsKey, cardsJson);
    } catch (e) {
      debugPrint('Error saving cards: $e');
    }
  }

  /// 添加卡牌
  Future<void> addCard(GameCard card) async {
    _cards.insert(0, card); // 最新卡牌放最前
    await _saveCards();
    notifyListeners();
  }

  /// 移除卡牌
  Future<void> removeCard(String cardId) async {
    _cards.removeWhere((c) => c.id == cardId);
    await _saveCards();
    notifyListeners();
  }

  /// 获取单张卡牌
  GameCard? getCard(String cardId) {
    try {
      return _cards.firstWhere((c) => c.id == cardId);
    } catch (_) {
      return null;
    }
  }

  /// 更新卡牌
  Future<void> updateCard(GameCard updatedCard) async {
    final index = _cards.indexWhere((c) => c.id == updatedCard.id);
    if (index != -1) {
      _cards[index] = updatedCard;
      await _saveCards();
      notifyListeners();
    }
  }

  /// 按稀有度筛选
  List<GameCard> filterByRarity(CardRarity rarity) {
    return _cards.where((c) => c.rarity == rarity).toList();
  }

  /// 按类型筛选
  List<GameCard> filterByType(CardType type) {
    return _cards.where((c) => c.type == type).toList();
  }

  /// 搜索卡牌
  List<GameCard> searchCards(String query) {
    final lowerQuery = query.toLowerCase();
    return _cards.where((c) {
      return c.name.toLowerCase().contains(lowerQuery) ||
          c.rarity.name.toLowerCase().contains(lowerQuery) ||
          c.type.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// 获取玩家卡组（用于对战）
  /// 根据玩家等级和已解锁的卡组确定可用卡牌
  /// Level 1-49: 只有卡组1, 最多30张
  /// Level 50-99: 卡组1+2, 最多60张
  /// Level 100-149: 卡组1+2+3, 最多90张
  /// ...
  List<GameCard> getPlayerDeck({int maxCards = 30, List<int> unlockedDecks = const [1]}) {
    if (_cards.isEmpty) return [];

    // 解锁的卡组对应的卡牌索引范围
    // 卡组1: 索引 0-29, 卡组2: 索引 30-59, 卡组3: 索引 60-89...
    Set<int> allowedIndices = {};
    for (int deckNum in unlockedDecks) {
      int start = (deckNum - 1) * cardsPerDeck;
      int end = start + cardsPerDeck;
      for (int i = start; i < end; i++) {
        allowedIndices.add(i);
      }
    }

    // 取可用范围内的前maxCards张
    List<GameCard> available = [];
    for (int i = 0; i < _cards.length && available.length < maxCards; i++) {
      if (allowedIndices.contains(i)) {
        available.add(_cards[i]);
      }
    }

    return available;
  }

  /// 检查卡牌是否存在
  bool hasCard(String cardId) {
    return _cards.any((c) => c.id == cardId);
  }

  /// 统计总数
  int countByRarity(CardRarity rarity) {
    return _cards.where((c) => c.rarity == rarity).length;
  }
}
