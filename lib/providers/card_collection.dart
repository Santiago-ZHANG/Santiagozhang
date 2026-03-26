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

  // ============================================================
  // 卡组构成验证（防止单一类型/全SSR+）
  // ============================================================

  /// 验证卡组构成约束
  /// 返回空字符串表示通过，返回具体警告文字表示有问题
  String validateDeckComposition(List<GameCard> deck) {
    if (deck.isEmpty) return '卡组为空';

    // 规则1: 不能全部是SSR+稀有度（至少30%是R/SR/N）
    int highRarityCount = deck.where((c) => 
      c.rarity == CardRarity.ssr || c.rarity == CardRarity.ur).length;
    int lowRarityCount = deck.length - highRarityCount;
    double highRarityRatio = highRarityCount / deck.length;
    
    if (highRarityRatio > 0.7) {
      return '稀有卡过多（${(highRarityRatio * 100).round()}%），SSR+卡不能超过70%，请添加R/SR/N级卡';
    }

    // 规则2: 不能全部是同一类型（至少包含2种不同类型）
    Set<CardType> types = deck.map((c) => c.type).toSet();
    if (types.length == 1) {
      return '卡组类型单一，卡组中必须包含至少2种不同类型的卡（灵影/咒术/武装/境域等）';
    }

    // 规则3: 灵影卡(unit)不能超过卡组70%（保证非灵影卡至少30%）
    int unitCount = deck.where((c) => c.type == CardType.unit).length;
    if (unitCount / deck.length > 0.7) {
      return '灵影卡过多（${(unitCount / deck.length * 100).round()}%），灵影卡不能超过70%，请添加咒术/武装/境域等卡';
    }

    return ''; // 通过验证
  }

  /// 获取卡组构成报告（用于UI显示）
  Map<String, dynamic> getDeckReport(List<GameCard> deck) {
    if (deck.isEmpty) {
      return {'valid': false, 'warning': '卡组为空', 'stats': {}};
    }

    // 按类型统计
    Map<CardType, int> typeStats = {};
    for (var card in deck) {
      typeStats[card.type] = (typeStats[card.type] ?? 0) + 1;
    }

    // 按稀有度统计
    Map<CardRarity, int> rarityStats = {};
    for (var card in deck) {
      rarityStats[card.rarity] = (rarityStats[card.rarity] ?? 0) + 1;
    }

    String warning = validateDeckComposition(deck);

    return {
      'valid': warning.isEmpty,
      'warning': warning,
      'stats': {
        'total': deck.length,
        'types': typeStats,
        'rarities': rarityStats,
        'unitRatio': (typeStats[CardType.unit] ?? 0) / deck.length,
        'highRarityRatio': ((rarityStats[CardRarity.ssr] ?? 0) + (rarityStats[CardRarity.ur] ?? 0)) / deck.length,
      }
    };
  }

  /// 检查收藏中是否有足够的类型多样性（用于提示用户）
  Map<String, int> getCollectionDiversity() {
    Map<CardType, int> typeStats = {};
    Map<CardRarity, int> rarityStats = {};
    
    for (var card in _cards) {
      typeStats[card.type] = (typeStats[card.type] ?? 0) + 1;
      rarityStats[card.rarity] = (rarityStats[card.rarity] ?? 0) + 1;
    }
    
    return {'typeCount': typeStats.length, 'rarityCount': rarityStats.length};
  }
}
