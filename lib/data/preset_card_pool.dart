import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/card.dart';

/// 预置卡池加载器
/// 从 assets/data/preset_cards.json 加载100+张预置卡牌
class PresetCardPool {
  static List<GameCard>? _cached;

  /// 加载所有预置卡牌
  static Future<List<GameCard>> load() async {
    if (_cached != null) return _cached!;
    try {
      final json = await rootBundle.loadString('assets/data/preset_cards.json');
      final List<dynamic> data = jsonDecode(json);
      _cached = data.map((e) => _fromJson(e as Map<String, dynamic>)).toList();
      return _cached!;
    } catch (e) {
      print('[PresetCardPool] Load error: $e');
      return [];
    }
  }

  /// 按稀有度获取
  static Future<List<GameCard>> getByRarity(CardRarity rarity) async {
    final all = await load();
    return all.where((c) => c.rarity == rarity).toList();
  }

  /// 随机获取N张
  static Future<List<GameCard>> getRandom(int count) async {
    final all = await load();
    final shuffled = List<GameCard>.from(all)..shuffle();
    return shuffled.take(count).toList();
  }

  /// 获取总数量
  static Future<int> get count async => (await load()).length;

  static GameCard _fromJson(Map<String, dynamic> j) {
    return GameCard(
      id: j['id'] as String,
      name: j['name'] as String,
      type: CardType.values.firstWhere(
        (t) => t.name == (j['type'] as String? ?? 'unit'),
        orElse: () => CardType.unit,
      ),
      rarity: CardRarity.values.firstWhere(
        (r) => r.name == (j['rarity'] as String? ?? 'r'),
        orElse: () => CardRarity.r,
      ),
      stats: CardStats(
        cost: j['cost'] as int? ?? 3,
        hp: j['hp'] as int? ?? 0,
        attack: j['atk'] as int? ?? 0,
        defense: (j['def'] as int?) ?? (j['defense'] as int?) ?? 0,
        speed: j['spd'] as int? ?? 50,
        effect: j['effect'] as int? ?? 0,
      ),
      keywords: (j['keywords'] as List<dynamic>?)
          ?.map((e) => CardKeyword(name: e.toString(), description: '', points: 10))
          .toList() ?? [],
      skills: (j['skills'] as List<dynamic>?)
          ?.map((e) {
            final skill = e as Map<String, dynamic>;
            return CardSkill(
              id: 'preset_${j['id']}_${skill['name'] ?? 0}',
              name: skill['name']?.toString() ?? '',
              description: skill['desc']?.toString() ?? skill['description']?.toString() ?? '',
              cost: (skill['cost'] as num?)?.toInt() ?? 0,
              effect: skill['effect']?.toString() ?? 'preset',
            );
          }).toList() ?? [],
      imageUrl: j['art'] as String? ?? '',
      sourceImage: null,
      createdAt: DateTime.now(),
      isCustom: false,
    );
  }
}
