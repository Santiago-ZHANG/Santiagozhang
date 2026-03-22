import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/user_service.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userService = Provider.of<UserService>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('商店'),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                const SizedBox(width: 6),
                Text(
                  '${userService.coins}',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Card credits section
          _buildSectionTitle('卡牌制作次数'),
          const SizedBox(height: 12),
          _buildCreditPackage(
            context: context,
            title: '小包',
            credits: 20,
            price: 6,
            icon: Icons.style,
            color: Colors.green,
          ),
          _buildCreditPackage(
            context: context,
            title: '中包',
            credits: 120,
            price: 30,
            icon: Icons.style,
            color: Colors.blue,
            bonus: '+10',
          ),
          _buildCreditPackage(
            context: context,
            title: '大包',
            credits: 300,
            price: 68,
            icon: Icons.star,
            color: Colors.purple,
            bonus: '+50',
          ),

          const SizedBox(height: 30),

          // Monthly card
          _buildSectionTitle('月卡'),
          const SizedBox(height: 12),
          _buildMonthlyCard(context, userService),

          const SizedBox(height: 30),

          // Battle pass
          _buildSectionTitle('战令'),
          const SizedBox(height: 12),
          _buildBattlePass(context),

          const SizedBox(height: 30),

          // Skins
          _buildSectionTitle('外观'),
          const SizedBox(height: 12),
          _buildSkinItem(
            context: context,
            name: '能量探测仪 - 赛博风',
            price: 30,
            icon: Icons.radar,
          ),
          _buildSkinItem(
            context: context,
            name: '卡牌边框 - 霓虹',
            price: 20,
            icon: Icons.grid_on,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildCreditPackage({
    required BuildContext context,
    required String title,
    required int credits,
    required int price,
    required IconData icon,
    required Color color,
    String? bonus,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (bonus != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          bonus,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$credits 次制作次数',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _buyPackage(context, price, credits),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
            ),
            child: Text('¥$price'),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyCard(BuildContext context, UserService userService) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.amber, Colors.orange],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.card_membership, color: Colors.white, size: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '月卡',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '每日10次 + 专属卡框',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _buyPackage(context, 25, 0, isMonthly: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.orange,
            ),
            child: const Text('¥25/月'),
          ),
        ],
      ),
    );
  }

  Widget _buildBattlePass(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.purple, Colors.deepPurple],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.military_tech, color: Colors.white, size: 48),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '战令',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '专属奖励 + 限定道具',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _buyPackage(context, 45, 0, isBattlePass: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.purple,
            ),
            child: const Text('¥45'),
          ),
        ],
      ),
    );
  }

  Widget _buildSkinItem({
    required BuildContext context,
    required String name,
    required int price,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.cyan, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => _buyPackage(context, price, 0),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyan,
            ),
            child: Text('¥$price'),
          ),
        ],
      ),
    );
  }

  void _buyPackage(BuildContext context, int price, int credits, {
    bool isMonthly = false,
    bool isBattlePass = false,
  }) async {
    final userService = Provider.of<UserService>(context, listen: false);

    // Demo: just show success
    // In real app, integrate payment SDK
    if (credits > 0) {
      await userService.addCardCredits(credits);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isMonthly
                ? '月卡购买成功！'
                : isBattlePass
                    ? '战令购买成功！'
                    : '购买成功！+$credits 次',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
