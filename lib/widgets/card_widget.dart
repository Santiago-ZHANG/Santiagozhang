import 'package:flutter/material.dart';
import '../models/card.dart';

/// 卡牌组件 - 显示单张卡牌
class CardWidget extends StatelessWidget {
  final GameCard card;
  final bool isSelected;
  final VoidCallback? onTap;
  final double scale;

  const CardWidget({
    super.key,
    required this.card,
    this.isSelected = false,
    this.onTap,
    this.scale = 1.0,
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.yellow : _getRarityColor(card.rarity),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: _getRarityColor(card.rarity).withOpacity(0.3),
              blurRadius: isSelected ? 12 : 6,
              spreadRadius: isSelected ? 2 : 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 160,
            height: 220,
            color: const Color(0xFF1A1A2E),
            child: Column(
              children: [
                // 卡牌头部 - 名称和费用
                _buildHeader(),
                // 卡牌图片区域
                Expanded(
                  child: _buildImage(),
                ),
                // 卡牌属性
                _buildStats(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getRarityColor(card.rarity).withOpacity(0.8),
            _getRarityColor(card.rarity).withOpacity(0.4),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 费用
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue,
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: Center(
              child: Text(
                '${card.stats.cost}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          // 名称
          Expanded(
            child: Text(
              card.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // 稀有度标识
          Text(
            card.rarity.name.toUpperCase(),
            style: TextStyle(
              color: _getRarityColor(card.rarity),
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: card.imageUrl.isNotEmpty
            ? Image.network(
                card.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _getTypeIcon(card.type),
          size: 40,
          color: Colors.white54,
        ),
        const SizedBox(height: 4),
        Text(
          _getTypeName(card.type),
          style: const TextStyle(color: Colors.white54, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildStats() {
    return Container(
      padding: const EdgeInsets.all(6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStat('❤️', card.stats.hp),
          _buildStat('⚔️', card.stats.attack),
          _buildStat('🛡️', card.stats.defense),
          _buildStat('⚡', card.stats.speed),
        ],
      ),
    );
  }

  Widget _buildStat(String icon, int value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 10)),
        const SizedBox(width: 2),
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getRarityColor(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.n:
        return Colors.grey;
      case CardRarity.r:
        return Colors.green;
      case CardRarity.sr:
        return Colors.blue;
      case CardRarity.ssr:
        return Colors.purple;
      case CardRarity.ur:
        return Colors.orange;
    }
  }

  IconData _getTypeIcon(CardType type) {
    switch (type) {
      case CardType.unit:
        return Icons.person;
      case CardType.spell:
        return Icons.auto_awesome;
      case CardType.equip:
        return Icons.shield;
      case CardType.env:
        return Icons.landscape;
    }
  }

  String _getTypeName(CardType type) {
    switch (type) {
      case CardType.unit:
        return '单位';
      case CardType.spell:
        return '法术';
      case CardType.equip:
        return '装备';
      case CardType.env:
        return '环境';
    }
  }
}
