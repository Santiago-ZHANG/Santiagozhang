import 'package:flutter/material.dart';
import 'card_illustration_painter.dart';
import '../models/card.dart';

/// 元素颜色映射（火/水/木/土/雷/光/暗）
Color getElementColor(String element) {
  switch (element.toLowerCase()) {
    case 'fire':    return const Color(0xFFFF4500);
    case 'water':   return const Color(0xFF1E90FF);
    case 'wood':    return const Color(0xFF32CD32);
    case 'earth':   return const Color(0xFF8B4513);
    case 'thunder': return const Color(0xFFFFD700);
    case 'light':   return const Color(0xFFFFF176);
    case 'dark':    return const Color(0xFF7B1FA2);
    default:        return Colors.grey;
  }
}

/// 元素图标
IconData getElementIcon(String element) {
  switch (element.toLowerCase()) {
    case 'fire':    return Icons.local_fire_department;
    case 'water':   return Icons.water_drop;
    case 'wood':    return Icons.eco;
    case 'earth':   return Icons.terrain;
    case 'thunder': return Icons.flash_on;
    case 'light':   return Icons.wb_sunny;
    case 'dark':    return Icons.dark_mode;
    default:        return Icons.help_outline;
  }
}

/// 关键词能力定义（类炉石风格）
class KeywordAbility {
  final String name;
  final String abbr;
  final IconData icon;
  final Color color;
  const KeywordAbility(this.name, this.abbr, this.icon, this.color);
}

const List<KeywordAbility> KEYWORD_ABILITIES = [
  KeywordAbility('突袭', 'RU', Icons.directions_run, Color(0xFFFF6B35)),
  KeywordAbility('嘲讽', 'TA', Icons.shield, Color(0xFF4FC3F7)),
  KeywordAbility('剧毒', 'PO', Icons.warning_amber, Color(0xFF9C27B0)),
  KeywordAbility('圣盾', 'DS', Icons.blur_on, Color(0xFFFFD700)),
  KeywordAbility('吸血', 'LC', Icons.bloodtype, Color(0xFFB71C1C)),
  KeywordAbility('冲锋', 'CH', Icons.rocket_launch, Color(0xFFFF5252)),
  KeywordAbility('冻结', 'FZ', Icons.severe_cold, Color(0xFF00BCD4)),
  KeywordAbility('隐匿', 'SL', Icons.visibility_off, Color(0xFF607D8B)),
];

/// 根据关键词文本获取对应能力定义
KeywordAbility? getKeywordAbility(String keyword) {
  for (var kw in KEYWORD_ABILITIES) {
    if (keyword.contains(kw.name) || keyword.contains(kw.abbr)) return kw;
  }
  return null;
}

/// 获取关键词列表（从卡牌技能描述中解析）
List<String> getCardKeywords(GameCard card) {
  if (card.skills == null) return [];
  final keywords = <String>[];
  for (var skill in card.skills!) {
    final desc = skill.description.toLowerCase();
    for (var kw in KEYWORD_ABILITIES) {
      if (desc.contains(kw.name.toLowerCase())) {
        keywords.add(kw.abbr);
      }
    }
  }
  return keywords;
}

/// 稀有度对应颜色（带渐变）
Color getRarityPrimaryColor(String rarity) {
  switch (rarity.toLowerCase()) {
    case 'n':   return const Color(0xFF9E9E9E);
    case 'r':   return const Color(0xFF1E88E5);
    case 'sr':  return const Color(0xFF8E24AA);
    case 'ssr': return const Color(0xFFE65100);
    case 'ur':  return const Color(0xFFFFD600);
    default:    return const Color(0xFF9E9E9E);
  }
}

Color getRaritySecondaryColor(String rarity) {
  switch (rarity.toLowerCase()) {
    case 'n':   return const Color(0xFF757575);
    case 'r':   return const Color(0xFF64B5F6);
    case 'sr':  return const Color(0xFFCE93D8);
    case 'ssr': return const Color(0xFFFFCA28);
    case 'ur':  return const Color(0xFFFFF176);
    default:    return const Color(0xFF757575);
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
    final elemColor = getElementColor(_getCardElement());
    final rarColor  = _getRarityColor(card.rarity);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(scale),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isSmall ? 8 : 12),
          // 稀有度渐变边框
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? [Colors.yellow.shade300, Colors.yellow.shade700]
                : [
                    rarColor.withOpacity(0.8),
                    rarColor.withOpacity(0.4),
                    rarColor,
                  ],
          ),
          border: Border.all(
            color: isSelected ? Colors.yellow : rarColor,
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: [
            // 元素氛围光
            BoxShadow(
              color: elemColor.withOpacity(hasAttacked ? 0.1 : 0.3),
              blurRadius: isSelected ? 20 : 12,
              spreadRadius: isSelected ? 4 : 2,
            ),
            // 稀有度光晕
            BoxShadow(
              color: rarColor.withOpacity(hasAttacked ? 0.15 : 0.35),
              blurRadius: isSelected ? 16 : 8,
              spreadRadius: isSelected ? 2 : 1,
            ),
            // 攻击就绪：绿色脉冲光（用边框暗示）
            if (!hasAttacked)
              BoxShadow(
                color: Colors.green.withOpacity(0.35),
                blurRadius: 10,
                spreadRadius: 1,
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
                    // 背景融入元素色调
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        elemColor.withOpacity(0.18),
                        rarColor.withOpacity(0.08),
                        const Color(0xFF080812),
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
          // 稀有度内边框 + 元素外发光
          border: Border.all(
            color: _getRarityColor(card.rarity).withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _getRarityColor(card.rarity).withOpacity(
                  card.rarity == 'ssr' || card.rarity == 'ur' ? 0.6 : 0.3),
              blurRadius: card.rarity.name == 'ur' ? 18 : card.rarity.name == 'ssr' ? 12 : 8,
              spreadRadius: card.rarity.name == 'ur' ? 4 : card.rarity.name == 'ssr' ? 2 : 1,
            ),
            BoxShadow(
              color: getElementColor(_getCardElement()).withOpacity(0.4),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (card.imageUrl.isNotEmpty)
                Image.asset(card.imageUrl, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholder())
              else
                _buildPlaceholder(),
              // 底部分级渐变（增强卡面层次感）
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  height: 20,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    final elemColor = getElementColor(_getCardElement());
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox.expand(
        child: CustomPaint(
          painter: CardIllustrationPainter(
            element: _getCardElement(),
            cardType: card.type.name,
            baseColor: elemColor,
            opacity: 0.95,
          ),
        ),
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
            _buildStatMini(Icons.favorite, card.stats.hp, Colors.red),
            _buildStatMini(Icons.flash_on, card.stats.attack, Colors.orange),
            _buildStatMini(Icons.shield, card.stats.defense, Colors.blue),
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
              _buildStat(Icons.favorite, card.stats.hp, Colors.red),
              _buildStat(Icons.flash_on, card.stats.attack, Colors.orange),
              _buildStat(Icons.shield, card.stats.defense, Colors.blue),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat(Icons.speed, card.stats.speed, Colors.yellow),
              if (card.stats.effect > 0)
                _buildStat(Icons.auto_awesome, card.stats.effect, Colors.purple)
              else
                const SizedBox(width: 30),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, int value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 12),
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

  Widget _buildStatMini(IconData icon, int value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 9),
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
      case CardRarity.n:  return const Color(0xFF9E9E9E);
      case CardRarity.r:  return const Color(0xFF1E88E5);
      case CardRarity.sr: return const Color(0xFF8E24AA);
      case CardRarity.ssr:return const Color(0xFFE65100);
      case CardRarity.ur: return const Color(0xFFFFD600);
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
