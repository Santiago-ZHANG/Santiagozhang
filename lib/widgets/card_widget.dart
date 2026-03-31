import 'package:flutter/material.dart';
import '../models/card.dart';

/// 元素颜色映射
Color getElementColor(String element) {
  switch (element.toLowerCase()) {
    case 'fire': return const Color(0xFFFF4500);
    case 'water': return const Color(0xFF1E90FF);
    case 'wood': return const Color(0xFF32CD32);
    case 'earth': return const Color(0xFF8B4513);
    case 'thunder': return const Color(0xFFFFD700);
    case 'light': return const Color(0xFFFFD700);
    case 'dark': return const Color(0xFF4B0082);
    default: return Colors.grey;
  }
}

/// 元素图标
IconData getElementIcon(String element) {
  switch (element.toLowerCase()) {
    case 'fire': return Icons.local_fire_department;
    case 'water': return Icons.water_drop;
    case 'wood': return Icons.eco;
    case 'earth': return Icons.terrain;
    case 'thunder': return Icons.flash_on;
    case 'light': return Icons.wb_sunny;
    case 'dark': return Icons.dark_mode;
    default: return Icons.help_outline;
  }
}

/// 元素克制关系
double getElementAdvantage(String attacker, String defender) {
  final adv = {
    'fire': {'wood': 1.5, 'water': 0.67, 'thunder': 1.0},
    'water': {'fire': 1.5, 'earth': 0.67, 'thunder': 0.67},
    'wood': {'earth': 1.5, 'fire': 0.67},
    'earth': {'thunder': 1.5, 'wood': 0.67},
    'thunder': {'water': 1.5, 'earth': 1.5, 'fire': 0.67},
    'light': {'dark': 1.5},
    'dark': {'light': 1.5},
  };
  return (adv[attacker]?[defender] ?? 1.0);
}

/// 卡牌组件 - 完整版
class CardWidget extends StatelessWidget {
  final GameCard card;
  final bool isSelected;
  final VoidCallback? onTap;
  final double scale;
  final bool showKeywords; // 是否显示关键词
  final bool showSkills; // 是否显示技能
  final bool showDescription; // 是否显示描述
  final bool isSmall; // 小尺寸模式（用于手牌）
  final bool hasAttacked; // 是否已攻击（暗淡效果）

  const CardWidget({
    super.key,
    required this.card,
    this.isSelected = false,
    this.onTap,
    this.scale = 1.0,
    this.showKeywords = true,
    this.showSkills = false,
    this.showDescription = true,
    this.isSmall = false,
    this.hasAttacked = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(scale),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isSmall ? 8 : 12),
          border: Border.all(
            color: isSelected
                ? Colors.yellow
                : _getRarityColor(card.rarity),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: _getRarityColor(card.rarity).withOpacity(0.4),
              blurRadius: isSelected ? 16 : 8,
              spreadRadius: isSelected ? 3 : 1,
            ),
          ],
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(isSmall ? 6 : 10),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: hasAttacked ? 0.55 : 1.0,
                child: Container(
                  width: isSmall ? 100 : 160,
                  height: isSmall ? 140 : 260,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        _getRarityColor(card.rarity).withOpacity(0.15),
                        const Color(0xFF0D0D1A),
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildHeader(),
                      if (!isSmall) _buildImage(),
                      _buildStats(),
                      if (showKeywords && !isSmall) _buildKeywords(),
                    ],
                  ),
                ),
              ),
            ),
            // 已攻击标记
            if (hasAttacked)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '已攻击',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 4 : 8, vertical: isSmall ? 2 : 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getRarityColor(card.rarity).withOpacity(0.9),
            _getRarityColor(card.rarity).withOpacity(0.5),
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 费用
              Container(
                width: isSmall ? 18 : 24,
                height: isSmall ? 18 : 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2196F3), Color(0xFF0D47A1)],
                  ),
                  border: Border.all(color: Colors.white, width: 1),
                  boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.5), blurRadius: 4)],
                ),
                child: Center(
                  child: Text(
                    '${card.stats.cost}',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: isSmall ? 9 : 12,
                    ),
                  ),
                ),
              ),
              // 名称
              Expanded(
                child: Text(
                  card.name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isSmall ? 8 : 11,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // 稀有度
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  card.rarity.name.toUpperCase(),
                  style: TextStyle(
                    color: _getRarityColor(card.rarity),
                    fontSize: isSmall ? 6 : 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (!isSmall) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 类型标签
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: _getTypeColor(card.type).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getTypeName(card.type),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // 元素标签
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: getElementColor(_getCardElement()).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        getElementIcon(_getCardElement()),
                        size: 8,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        _getCardElement(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImage() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: _getRarityColor(card.rarity).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: card.imageUrl.isNotEmpty
              ? Image.asset(
                  card.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholder(),
                )
              : _buildPlaceholder(),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getTypeIcon(card.type),
            size: isSmall ? 28 : 44,
            color: _getTypeColor(card.type).withOpacity(0.6),
          ),
          if (!isSmall) ...[
            const SizedBox(height: 4),
            Text(
              _getTypeName(card.type),
              style: TextStyle(
                color: _getTypeColor(card.type).withOpacity(0.8),
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStats() {
    if (isSmall) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatMini('❤️', card.stats.hp, Colors.red),
            _buildStatMini('⚔️', card.stats.attack, Colors.orange),
            _buildStatMini('🛡️', card.stats.defense, Colors.blue),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat('❤️', card.stats.hp, Colors.red),
              _buildStat('⚔️', card.stats.attack, Colors.orange),
              _buildStat('🛡️', card.stats.defense, Colors.blue),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat('⚡', card.stats.speed, Colors.yellow),
              if (card.stats.effect > 0)
                _buildStat('✨', card.stats.effect, Colors.purple)
              else
                const SizedBox(width: 30),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String icon, int value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 10)),
        const SizedBox(width: 2),
        Text(
          '$value',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black, blurRadius: 3)],
          ),
        ),
      ],
    );
  }

  Widget _buildStatMini(String icon, int value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 8)),
        const SizedBox(width: 1),
        Text(
          '$value',
          style: TextStyle(
            color: color,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildKeywords() {
    if (card.keywords.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black38,
      ),
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        alignment: WrapAlignment.center,
        children: card.keywords.take(4).map((k) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: _getKeywordColor(k.name).withOpacity(0.8),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              k.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 7,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getKeywordColor(String keyword) {
    // 根据关键词类型返回不同颜色
    if (['暴击', '必杀', '追击', '贯穿'].contains(keyword)) return Colors.red;
    if (['闪避', '护盾', '无效', '封印'].contains(keyword)) return Colors.blue;
    if (['恢复', '增益', '抽卡', '苏生'].contains(keyword)) return Colors.green;
    if (['领导', '协作', '迅捷'].contains(keyword)) return Colors.orange;
    return Colors.purple;
  }

  String _getCardElement() {
    // 从card数据中获取element，如果没有则根据类型推断
    if (card.name.contains('火') || card.name.contains('焰') || card.name.contains('凤')) return 'fire';
    if (card.name.contains('水') || card.name.contains('龙') && !card.name.contains('木')) return 'water';
    if (card.name.contains('木') || card.name.contains('林') || card.name.contains('竹')) return 'wood';
    if (card.name.contains('土') || card.name.contains('岩') || card.name.contains('石')) return 'earth';
    if (card.name.contains('雷') || card.name.contains('电')) return 'thunder';
    if (card.name.contains('光') || card.name.contains('圣') || card.name.contains('天使')) return 'light';
    if (card.name.contains('暗') || card.name.contains('冥') || card.name.contains('妖')) return 'dark';
    return 'dark';
  }

  Color _getRarityColor(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n: return Colors.grey;
      case CardRarity.r: return Colors.green;
      case CardRarity.sr: return Colors.blue;
      case CardRarity.ssr: return Colors.purple;
      case CardRarity.ur: return Colors.orange;
    }
  }

  Color _getTypeColor(CardType type) {
    switch (type) {
      case CardType.unit: return const Color(0xFF2196F3);
      case CardType.spell: return const Color(0xFF9C27B0);
      case CardType.equip: return const Color(0xFFFF9800);
      case CardType.env: return const Color(0xFF4CAF50);
      case CardType.ritual: return const Color(0xFFE91E63);
      case CardType.counter: return const Color(0xFF795548);
      case CardType.continuous: return const Color(0xFF607D8B);
    }
  }

  IconData _getTypeIcon(CardType type) {
    switch (type) {
      case CardType.unit: return Icons.person;
      case CardType.spell: return Icons.auto_awesome;
      case CardType.equip: return Icons.shield;
      case CardType.env: return Icons.landscape;
      case CardType.ritual: return Icons.auto_fix_high;
      case CardType.counter: return Icons.flash_on;
      case CardType.continuous: return Icons.all_inclusive;
    }
  }

  String _getTypeName(CardType type) {
    switch (type) {
      case CardType.unit: return '灵影';
      case CardType.spell: return '咒术';
      case CardType.equip: return '武装';
      case CardType.env: return '境域';
      case CardType.ritual: return '仪式';
      case CardType.counter: return '反击';
      case CardType.continuous: return '持续';
    }
  }
}
