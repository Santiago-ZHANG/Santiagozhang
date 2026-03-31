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

  void _buyPackage(BuildContext context, int price, int credits) async {
    final userService = Provider.of<UserService>(context, listen: false);

    // 真实 IAP 集成占位（这里做金币购买演示）
    // 后续接入：Flutter InAppPurchase 或 支付宝/微信 SDK
    if (credits > 0) {
      // 金币不足时提示
      if (userService.coins < price) {
        _showShopDialog(
          context,
          title: '💰 金币不足',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '需要 $price 金币，你当前只有 ${userService.coins} 金币',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              const Text(
                '💡 提示：完成故事关卡可获得金币奖励',
                style: TextStyle(color: Colors.amber, fontSize: 13),
              ),
            ],
          ),
          actionLabel: '去充值',
          actionColor: Colors.amber,
          onAction: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('充值功能即将上线，敬请期待！'),
                backgroundColor: Colors.orange,
              ),
            );
          },
        );
        return;
      }

      // 扣金币，加次数
      await userService.spendCoins(price);
      await userService.addCardCredits(credits);

      if (context.mounted) {
        _showShopDialog(
          context,
          title: '🎉 购买成功',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 48),
              const SizedBox(height: 12),
              Text(
                '+$credits 次制作次数',
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '剩余金币: ${userService.coins}',
                style: const TextStyle(color: Colors.white54),
              ),
            ],
          ),
          actionLabel: '太好了',
          actionColor: Colors.green,
          onAction: () => Navigator.pop(context),
        );
      }
    }
  }

  void _showShopDialog(
    BuildContext context, {
    required String title,
    required Widget content,
    required String actionLabel,
    required Color actionColor,
    required VoidCallback onAction,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        content: content,
        actions: [
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel,
                style: TextStyle(color: actionColor, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
