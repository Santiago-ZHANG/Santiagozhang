import 'package:flutter/material.dart';
import '../models/card.dart';

class CardDetailScreen extends StatelessWidget {
  final GameCard card;

  const CardDetailScreen({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final color = _getRarityColor(card.rarity);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(card.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share card
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Card preview
            Container(
              width: 250,
              height: 350,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withOpacity(0.8),
                    color.withOpacity(0.4),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Card image placeholder
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.style,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Name
                  Text(
                    card.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Rarity
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      card.rarity.name.toUpperCase(),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Stats
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStat('费用', '${card.stats.cost}', Icons.monetization_on),
                        _buildStat('生命', '${card.stats.hp}', Icons.favorite),
                        _buildStat('攻击', '${card.stats.attack}', Icons.flash_on),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Card type
            _buildInfoRow('类型', _getTypeName(card.type), Icons.category),

            // Stats details
            const SizedBox(height: 20),
            _buildSectionTitle('属性详情'),
            const SizedBox(height: 12),
            _buildStatsGrid(),

            // Visual stat bars
            const SizedBox(height: 20),
            _buildSectionTitle('强度评估'),
            const SizedBox(height: 12),
            _buildStatBars(color),

            // Keywords
            if (card.keywords.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildSectionTitle('词条'),
              const SizedBox(height: 12),
              ...card.keywords.map((k) => _buildKeywordCard(k, color)),
            ],

            // Skills
            if (card.skills.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildSectionTitle('主动技能'),
              const SizedBox(height: 12),
              ...card.skills.map((s) => _buildSkillCard(s, color)),
            ],

            // Card lore
            const SizedBox(height: 20),
            _buildSectionTitle('卡牌故事'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Text(
                _generateCardLore(),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                ),
              ),
            ),

            // Created time
            const SizedBox(height: 30),
            Text(
              '创建时间：${_formatDate(card.createdAt)}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildStatBar('生命', card.stats.hp, 200, Colors.red),
          _buildStatBar('攻击', card.stats.attack, 100, Colors.orange),
          _buildStatBar('防御', card.stats.defense, 100, Colors.blue),
          _buildStatBar('速度', card.stats.speed, 100, Colors.green),
          _buildStatBar('效果', card.stats.effect, 100, Colors.purple),
        ],
      ),
    );
  }

  Widget _buildStatBar(String label, int value, int max, Color color) {
    final percentage = (value / max).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage,
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 30,
            child: Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBars(Color rarityColor) {
    // 以该稀有度上限为100%基准
    final maxHp = GameCard.getMaxHp(card.rarity);
    final maxAtk = GameCard.getMaxAttack(card.rarity);
    final maxDef = GameCard.getMaxDefense(card.rarity);
    final maxSpd = GameCard.getMaxSpeed(card.rarity);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rarityColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildRarityStatBar('❤️ 生命', card.stats.hp, maxHp, Colors.red, rarityColor),
          const SizedBox(height: 10),
          _buildRarityStatBar('⚔️ 攻击', card.stats.attack, maxAtk, Colors.orange, rarityColor),
          const SizedBox(height: 10),
          _buildRarityStatBar('🛡 防御', card.stats.defense, maxDef, Colors.blue, rarityColor),
          const SizedBox(height: 10),
          _buildRarityStatBar('⚡ 速度', card.stats.speed, maxSpd, Colors.yellow, rarityColor),
          if (card.stats.effect > 0) ...[
            const SizedBox(height: 10),
            _buildRarityStatBar('✨ 效果', card.stats.effect, 50, Colors.purple, rarityColor),
          ],
          const SizedBox(height: 12),
          // 总评
          _buildPowerRating(rarityColor),
        ],
      ),
    );
  }

  Widget _buildRarityStatBar(
    String label,
    int value,
    int maxValue,
    Color barColor,
    Color rarityColor,
  ) {
    final percentage = (value / maxValue).clamp(0.0, 1.0);
    final grade = _getGrade(percentage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
            Row(
              children: [
                Text(
                  '$value / $maxValue',
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: grade['color'] as Color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    grade['label'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            FractionallySizedBox(
              widthFactor: percentage,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [barColor.withOpacity(0.7), barColor]),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: percentage > 0.7
                      ? [BoxShadow(color: barColor.withOpacity(0.5), blurRadius: 4)]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Map<String, dynamic> _getGrade(double percentage) {
    if (percentage >= 0.9) return {'label': 'SSS', 'color': const Color(0xFFFFD700)};
    if (percentage >= 0.8) return {'label': 'SS', 'color': const Color(0xFFFF9800)};
    if (percentage >= 0.7) return {'label': 'S', 'color': const Color(0xFFFF5722)};
    if (percentage >= 0.5) return {'label': 'A', 'color': const Color(0xFF4CAF50)};
    if (percentage >= 0.3) return {'label': 'B', 'color': const Color(0xFF2196F3)};
    return {'label': 'C', 'color': Colors.grey};
  }

  Widget _buildPowerRating(Color rarityColor) {
    final total = card.stats.totalPoints;
    final maxTotal = GameCard.getMaxPoints(card.rarity);
    final ratio = (total / maxTotal).clamp(0.0, 1.0);
    final grade = _getGrade(ratio);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (grade['color'] as Color).withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: (grade['color'] as Color).withOpacity(0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up, color: grade['color'] as Color, size: 20),
              const SizedBox(width: 8),
              const Text('总评',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
          Row(
            children: [
              Text(
                '$total / $maxTotal',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: grade['color'],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '评级 ${grade['label']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkillCard(CardSkill skill, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.2), Colors.white.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.auto_awesome, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  skill.name,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt, color: Colors.amber, size: 14),
                    const SizedBox(width: 2),
                    Text(
                      '${skill.cost}',
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            skill.description,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          // Effect type tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _getEffectColor(skill.effect).withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _getEffectTypeName(skill.effect),
              style: TextStyle(
                color: _getEffectColor(skill.effect),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeywordCard(CardKeyword keyword, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  keyword.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  keyword.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '+${keyword.points}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _generateCardLore() {
    // 根据卡牌类型和稀有度生成故事文本
    final lores = <String>[];
    
    lores.add('这张卡承载着 ${card.name} 的传说。');
    
    switch (card.type) {
      case CardType.unit:
        lores.add('在无数次战斗中，它展现出无与伦比的力量。');
        break;
      case CardType.spell:
        lores.add('古老的咒语蕴含其中，蕴含着神秘的力量。');
        break;
      case CardType.equip:
        lores.add('这件神器经过岁月的洗礼，依旧锋利无比。');
        break;
      case CardType.env:
        lores.add('这片领域的规则由它而改变。');
        break;
      default:
        lores.add('它的力量在世界中留下了深刻的印记。');
    }
    
    switch (card.rarity) {
      case CardRarity.ur:
        lores.add('传说级别的存在，只有真正的强者才能驾驭。');
        break;
      case CardRarity.ssr:
        lores.add('稀有而珍贵，每一张都独一无二。');
        break;
      case CardRarity.sr:
        lores.add('超越普通的品质，在战场上罕有敌手。');
        break;
      case CardRarity.r:
        lores.add('稳定而出色，是可靠的战场伙伴。');
        break;
      case CardRarity.n:
        lores.add('虽然普通，但潜力无限。');
        break;
    }
    
    return lores.join(' ');
  }

  Color _getEffectColor(String effect) {
    switch (effect) {
      case 'damage':
      case 'true_damage':
        return Colors.red;
      case 'heal':
      case 'draw_heal':
        return Colors.green;
      case 'shield':
      case 'buff_atk':
      case 'buff_def':
        return Colors.blue;
      case 'destroy':
      case 'banish':
        return Colors.purple;
      case 'absorb':
        return Colors.orange;
      case 'seal':
      case 'negate':
        return Colors.cyan;
      default:
        return Colors.grey;
    }
  }

  String _getEffectTypeName(String effect) {
    switch (effect) {
      case 'damage': return '伤害';
      case 'true_damage': return '无视防御伤害';
      case 'heal': return '治疗';
      case 'draw_heal': return '抽卡+治疗';
      case 'shield': return '护盾';
      case 'buff_atk': return '攻击强化';
      case 'buff_def': return '防御强化';
      case 'destroy': return '破坏';
      case 'banish': return '除外';
      case 'absorb': return '吸收';
      case 'seal': return '封印';
      case 'negate': return '无效';
      case 'revive': return '复苏';
      case 'draw': return '抽卡';
      case 'aoe_damage': return '范围伤害';
      case 'skip_turn': return '跳过回合';
      default: return '特殊效果';
    }
  }

  Color _getRarityColor(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.ur:
        return Colors.purple;
      case CardRarity.ssr:
        return Colors.orange;
      case CardRarity.sr:
        return Colors.blue;
      case CardRarity.r:
        return Colors.green;
      case CardRarity.n:
        return Colors.grey;
    }
  }

  String _getTypeName(CardType type) {
    switch (type) {
      case CardType.unit:
        return '灵影卡';
      case CardType.spell:
        return '咒术卡';
      case CardType.equip:
        return '武装卡';
      case CardType.env:
        return '境域卡';
      case CardType.ritual:
        return '仪式卡';
      case CardType.counter:
        return '反击卡';
      case CardType.continuous:
        return '持续卡';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
