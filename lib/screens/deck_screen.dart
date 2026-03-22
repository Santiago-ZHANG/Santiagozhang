import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/card_collection.dart';
import '../models/card.dart';
import 'card_detail_screen.dart';

class DeckScreen extends StatefulWidget {
  const DeckScreen({super.key});

  @override
  State<DeckScreen> createState() => _DeckScreenState();
}

class _DeckScreenState extends State<DeckScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterRarity = '全部';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collection = Provider.of<CardCollection>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('我的卡牌'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '全部'),
            Tab(text: '单位'),
            Tab(text: '法术'),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _filterRarity = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: '全部', child: Text('全部')),
              const PopupMenuItem(value: 'UR', child: Text('UR 限定')),
              const PopupMenuItem(value: 'SSR', child: Text('SSR 典藏')),
              const PopupMenuItem(value: 'SR', child: Text('SR 超稀有')),
              const PopupMenuItem(value: 'R', child: Text('R 稀有')),
              const PopupMenuItem(value: 'N', child: Text('N 普通')),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCardGrid(collection.cards),
          _buildCardGrid(
            collection.cards.where((c) => c.type == CardType.unit).toList(),
          ),
          _buildCardGrid(
            collection.cards.where((c) => c.type == CardType.spell).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCardGrid(List<GameCard> cards) {
    // Apply filter
    List<GameCard> filteredCards = cards;
    if (_filterRarity != '全部') {
      final rarity = CardRarity.values.firstWhere(
        (r) => r.name.toUpperCase() == _filterRarity,
        orElse: () => CardRarity.n,
      );
      filteredCards = cards.where((c) => c.rarity == rarity).toList();
    }

    if (filteredCards.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.collections_bookmark,
              size: 80,
              color: Colors.white.withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            Text(
              '还没有卡牌',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '去拍照生成你的第一张卡牌吧！',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: filteredCards.length,
      itemBuilder: (context, index) {
        return _buildCardItem(filteredCards[index]);
      },
    );
  }

  Widget _buildCardItem(GameCard card) {
    final color = _getRarityColor(card.rarity);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CardDetailScreen(card: card),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.8),
              color.withOpacity(0.4),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Card image placeholder
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.style,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 8),
            // Card name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                card.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 4),
            // Rarity badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                card.rarity.name.toUpperCase(),
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
}
