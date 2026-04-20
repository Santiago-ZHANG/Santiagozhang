import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/daily_challenge.dart';
import '../core/daily_challenge_manager.dart';
import '../core/achievement_system.dart';
import '../core/guide_system.dart';
import '../models/card.dart';
import '../providers/card_collection.dart';
import '../providers/user_provider.dart';
import '../widgets/card_widget.dart';
import 'scanner_screen.dart';
import 'relic_scanner_screen.dart';
import 'battle_screen.dart';
import 'lan_lobby_screen.dart';
import 'deck_screen.dart';
import 'shop_screen.dart';
import 'card_detail_screen.dart';
import 'daily_challenge_screen.dart';
import 'story_screen.dart';
import 'achievement_screen.dart';
import 'match_history_screen.dart';

/// 主页 - 游戏入口
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentNavIndex,
        children: const [
          _HomeContent(),
          DeckScreen(),
          _BattleEntryScreen(),
          _ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      _NavItem(Icons.home, '首页', 0),
      _NavItem(Icons.style, '收藏', 1),
      _NavItem(Icons.people, '对战', 2),
      _NavItem(Icons.person, '我的', 3),
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252540),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items
                .map((item) => _buildNavItem(item.icon, item.label, item.index))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _currentNavIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentNavIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? const Color(0xFF6C63FF) : Colors.white54,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFF6C63FF) : Colors.white54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final int index;
  _NavItem(this.icon, this.label, this.index);
}

/// 首页内容
class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  bool _guideShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_guideShown && !GuideManager.isCompleted) {
      _guideShown = true;
      // 首次进入时显示引导
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final collection = Provider.of<CardCollection>(context, listen: false);
        if (collection.cards.isEmpty) {
          GuideManager.showGuideDialog(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(userProvider),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildCreateCardButton(context, userProvider),
                    const SizedBox(height: 24),
                    _buildFeatureGrid(context),
                    const SizedBox(height: 24),
                    _buildDailyChallenge(context),
                    const SizedBox(height: 24),
                    _buildMyCards(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(UserProvider userProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo区：渐变色标题
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFAB47BC), Color(0xFFFF6D00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds),
                child: const Text(
                  '卡灵战境',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 6, height: 6, decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Colors.green),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'CardRealm  ·  AI Card Battle',
                    style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 0.5),
                  ),
                ],
              ),
            ],
          ),
          // 制作次数徽章
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF9C27B0)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
              boxShadow: [
                BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.4), blurRadius: 10, spreadRadius: 1),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                const SizedBox(width: 7),
                Text(
                  '${userProvider.freeCardCredits}',
                  style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15,
                  ),
                ),
                const Text(
                  ' 次',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateCardButton(
      BuildContext context, UserProvider userProvider) {
    return GestureDetector(
      onTap: () {
        if (userProvider.freeCardCredits > 0) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ScannerScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('次数不足，请前往商店购买'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      },
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF4A42D4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6C63FF).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Icon(
                Icons.auto_awesome,
                size: 150,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.camera_alt,
                            color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '拍照生成卡牌',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              userProvider.freeCardCredits > 0
                                  ? '剩余 ${userProvider.freeCardCredits} 次免费机会'
                                  : '次数已用完',
                              style:
                                  TextStyle(color: Colors.white.withOpacity(0.8)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '万物皆可成卡',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureGrid(BuildContext context) {
    final features = [
      {'icon': Icons.bolt,         'title': '对战', 'subtitle': 'PVP Battle',       'color': const Color(0xFFFF5252), 'action': () => _startBattle(context)},
      {'icon': Icons.auto_stories, 'title': '故事', 'subtitle': 'Story Mode',      'color': const Color(0xFF4169E1), 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StoryScreen()))},
      {'icon': Icons.style,        'title': '卡组', 'subtitle': 'Deck Builder',   'color': const Color(0xFFFF9800), 'action': () => {}},
      {'icon': Icons.museum,       'title': '文物', 'subtitle': 'Relic Scan',     'color': const Color(0xFFD4AF37), 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RelicScannerScreen()))},
      {'icon': Icons.shopping_bag, 'title': '商店', 'subtitle': 'Shop',           'color': const Color(0xFF00C853), 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen()))},
      {'icon': Icons.emoji_events, 'title': '成就', 'subtitle': 'Achievements',  'color': const Color(0xFF9C27B0), 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementScreen()))},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.8,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        final fc = feature['color'] as Color;
        return GestureDetector(
          onTap: feature['action'] as VoidCallback,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [fc.withOpacity(0.25), fc.withOpacity(0.08)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: fc.withOpacity(0.35), width: 1.5),
              boxShadow: [
                BoxShadow(color: fc.withOpacity(0.15), blurRadius: 8, spreadRadius: 0),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(feature['icon'] as IconData, color: fc, size: 30),
                const SizedBox(height: 7),
                Text(
                  feature['title'] as String,
                  style: const TextStyle(
                    color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold,
                  ),
                ),
                if (feature.containsKey('subtitle'))
                  Text(
                    feature['subtitle'] as String,
                    style: TextStyle(color: fc.withOpacity(0.7), fontSize: 10),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDailyChallenge(BuildContext context) {
    return Consumer<DailyChallengeManager>(
      builder: (context, manager, _) {
        final info = manager.getDisplayInfo();
        final progressColor =
            info.isCompleted ? Colors.green : const Color(0xFFD4AF37);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      '📅 每日挑战',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (info.streak > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.withAlpha(40),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_fire_department,
                                color: Colors.orange, size: 12),
                            const SizedBox(width: 2),
                            Text(
                              '${info.streak}',
                              style: const TextStyle(
                                  color: Colors.orange, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DailyChallengeScreen(manager: manager),
                    ),
                  ),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: progressColor.withAlpha(50),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: progressColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          info.isCompleted ? '已完成 ✓' : '进行中',
                          style: TextStyle(color: progressColor, fontSize: 12),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right, color: progressColor, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DailyChallengeScreen(manager: manager),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B3A1B), Color(0xFF0D1F0D)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: progressColor.withAlpha(100)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.emoji_events,
                            color: Color(0xFFD4AF37), size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            info.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.white54),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      info.description,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: info.targetLabels.map((label) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37).withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: Color(0xFFD4AF37),
                              fontSize: 11,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (!info.isCompleted) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: info.progress / 100,
                                backgroundColor: Colors.white10,
                                valueColor:
                                    AlwaysStoppedAnimation(progressColor),
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${info.progress}%',
                            style:
                                TextStyle(color: progressColor, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                    if (info.isCompleted) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.check_circle,
                              color: Colors.green, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            info.isRewardClaimed
                                ? '奖励已领取'
                                : '挑战完成！点击领取奖励',
                            style: const TextStyle(
                                color: Colors.green, fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMyCards(BuildContext context) {
    final collection = Provider.of<CardCollection>(context);

    if (collection.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final displayCards = collection.cards.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '我的卡牌',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text('查看全部',
                  style: TextStyle(color: Color(0xFF6C63FF))),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (displayCards.isEmpty)
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.collections_bookmark,
                      color: Colors.white24, size: 48),
                  SizedBox(height: 12),
                  Text(
                    '还没有卡牌',
                    style: TextStyle(color: Colors.white54),
                  ),
                  Text(
                    '去拍照生成你的第一张卡牌吧！',
                    style: TextStyle(color: Colors.white30, fontSize: 12),
                  ),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: displayCards.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CardDetailScreen(card: displayCards[index]),
                        ),
                      );
                    },
                    child: CardWidget(
                      card: displayCards[index],
                      scale: 0.7,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _startBattle(BuildContext context) {
    final collection = Provider.of<CardCollection>(context, listen: false);

    if (collection.cards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请先创建至少一张卡牌！'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BattleScreen(playerDeck: collection.cards),
      ),
    );
  }
}

/// 对战入口页
class _BattleEntryScreen extends StatelessWidget {
  const _BattleEntryScreen();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.people,
                color: Colors.purple,
                size: 80,
              ),
              const SizedBox(height: 24),
              const Text(
                '对战',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '用你的卡牌与其他玩家对战',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () => _startQuickBattle(context),
                icon: const Icon(Icons.flash_on),
                label: const Text('快速匹配'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LANLobbyScreen()),
                ),
                icon: const Icon(Icons.wifi),
                label: const Text('局域网对战'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF6C63FF),
                  side: const BorderSide(color: Color(0xFF6C63FF)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startQuickBattle(BuildContext context) {
    final collection = Provider.of<CardCollection>(context, listen: false);

    if (collection.cards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请先创建至少一张卡牌！'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BattleScreen(playerDeck: collection.cards),
      ),
    );
  }
}

/// 个人中心页
class _ProfileScreen extends StatefulWidget {
  const _ProfileScreen();
  @override
  State<_ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<_ProfileScreen> {
  void _claimMonthlyReward(UserProvider up) {
    final amount = up.user?.claimMonthlyReward();
    if (amount != null) {
      up.notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('领取成功！+$amount 制作次数'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Color _getRankColor(String rank) {
    switch (rank) {
      case '大师': return const Color(0xFF9C27B0);
      case '钻石': return const Color(0xFF2196F3);
      case '黄金': return const Color(0xFFFFD700);
      case '白银': return const Color(0xFFB0BEC5);
      case '青铜': return const Color(0xFFCD7F32);
      default:    return Colors.amber;
    }
  }

  Widget _buildMonthlyCardBanner(BuildContext context, UserProvider up) {
    final user = up.user;
    if (user == null) return const SizedBox();
    final hasCard = user.hasMonthlyCard;
    final canClaim = user.canClaimMonthlyReward;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: hasCard
            ? const LinearGradient(colors: [Color(0xFF1A1500), Color(0xFF2D2000)])
            : const LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFF252545)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasCard ? Colors.amber.withOpacity(0.5) : Colors.white12,
          width: hasCard ? 2 : 1,
        ),
        boxShadow: hasCard
            ? [BoxShadow(color: Colors.amber.withOpacity(0.2), blurRadius: 12)]
            : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // 图标
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: hasCard ? Colors.amber.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  hasCard ? Icons.workspace_premium : Icons.workspace_premium_outlined,
                  color: hasCard ? Colors.amber : Colors.white30,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasCard ? '月卡已激活' : '月卡特权',
                      style: TextStyle(
                        color: hasCard ? Colors.amber : Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasCard
                          ? '剩余 ${user.monthlyCardDaysLeft} 天 | 每日免费领取'
                          : '¥25/月 · 每日10次制作次数',
                      style: TextStyle(
                        color: hasCard ? Colors.amber.withOpacity(0.7) : Colors.white38,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // 按钮
              if (hasCard)
                ElevatedButton(
                  onPressed: canClaim ? () => _claimMonthlyReward(up) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canClaim ? Colors.amber : Colors.grey.shade700,
                    foregroundColor: canClaim ? Colors.black : Colors.white30,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Text(canClaim ? '领取+10' : '已领取'),
                )
              else
                OutlinedButton(
                  onPressed: () => _showMonthlyCardDialog(context, up),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.amber,
                    side: const BorderSide(color: Colors.amber),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text('开通'),
                ),
            ],
          ),
          // 月卡专属卡框提示
          if (hasCard) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.amber, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    '月卡专属卡框已激活',
                    style: TextStyle(color: Colors.amber.withOpacity(0.8), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showMonthlyCardDialog(BuildContext context, UserProvider up) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Row(
          children: [
            Icon(Icons.workspace_premium, color: Colors.amber),
            SizedBox(width: 8),
            Text('开通月卡', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BenefitRow('每日免费领取 10 次制作次数'),
            _BenefitRow('专属月卡卡框'),
            _BenefitRow('对战经验 +20%'),
            _BenefitRow('每月赠送 30 金币'),
            SizedBox(height: 12),
            Text('¥25/月', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
            Text('（测试环境：免费激活）', style: TextStyle(color: Colors.white38, fontSize: 11)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              up.user?.activateMonthlyCard(days: 30);
              up.notifyListeners();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('月卡激活成功！'),
                  backgroundColor: Colors.green,
                ),
              );
              setState(() {});
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('免费开通（测试）', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // 头像
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF4A42D4)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.4),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 50),
              ),
              const SizedBox(height: 16),
              Text(
                userProvider.user?.name ?? '玩家',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: _getRankColor(userProvider.rank).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _getRankColor(userProvider.rank)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      userProvider.rank,
                      style: TextStyle(
                        color: _getRankColor(userProvider.rank),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      userProvider.starsDisplay,
                      style: TextStyle(
                        color: _getRankColor(userProvider.rank),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // 月卡横幅
              _buildMonthlyCardBanner(context, userProvider),

              // 数据统计
              Row(
                children: [
                  _buildStatCard('胜场', '${userProvider.totalWins}', Colors.green),
                  const SizedBox(width: 12),
                  _buildStatCard('负场', '${userProvider.totalLosses}', Colors.red),
                  const SizedBox(width: 12),
                  _buildStatCard('胜率', '${userProvider.winRate}%', Colors.blue),
                ],
              ),
              // 连胜/连败徽章
              if (userProvider.currentWinStreak >= 2 || userProvider.currentLossStreak >= 2)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (userProvider.currentWinStreak >= 2)
                        _buildStreakBadge(
                          '🔥 连胜 ${userProvider.currentWinStreak} 场',
                          const Color(0xFFFF6D00),
                        ),
                      if (userProvider.currentLossStreak >= 2)
                        _buildStreakBadge(
                          '💀 连败 ${userProvider.currentLossStreak} 场',
                          const Color(0xFF78909C),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 30),

              // 菜单项
              _buildMenuItem(Icons.style, '我的收藏', '共 ${Provider.of<CardCollection>(context).totalCards} 张卡牌'),
              _buildAchievementMenuItem(context),
              _buildMatchHistoryMenuItem(context),
              _buildMenuItem(Icons.emoji_events, '排行榜', '查看全服排名'),
              _buildMatchHistoryMenuItem(context),
              _buildMenuItem(Icons.settings, '设置', '游戏偏好设置'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementMenuItem(BuildContext context) {
    return Consumer<AchievementManager>(
      builder: (context, manager, _) {
        final done = manager.totalUnlocked;
        final total = manager.allAchievements.length;
        final color = done == total ? Colors.amber : const Color(0xFFD4AF37);

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AchievementScreen(manager: manager),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.emoji_events, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '🏆 成就',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$done/$total',
                              style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '已完成 $done 个成就',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: total > 0 ? done / total : 0,
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: Colors.white30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMatchHistoryMenuItem(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final history = userProvider.matchHistory;
        final wins = history.where((r) => r.isWin).length;
        final total = history.length;

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MatchHistoryScreen(records: history),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.history, color: Colors.blue, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '📜 对局记录',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        total == 0
                            ? '暂无记录'
                            : '$total场 · 胜率${(wins / total * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white30),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  /// 连胜/连败徽章（呼吸发光动画）
  Widget _buildStreakBadge(String text, Color color) {
    return _AnimatedStreakBadge(text: text, color: color);
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                Icon(icon, color: const Color(0xFF6C63FF), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white30),
        ],
      ),
    );
  }
}

/// 连胜/连败呼吸发光动画徽章
class _AnimatedStreakBadge extends StatefulWidget {
  final String text;
  final Color color;
  const _AnimatedStreakBadge({required this.text, required this.color});
  @override
  State<_AnimatedStreakBadge> createState() => _AnimatedStreakBadgeState();
}

class _AnimatedStreakBadgeState extends State<_AnimatedStreakBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glow,
      builder: (_, __) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: widget.color.withOpacity(0.15 * _glow.value),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.color.withOpacity(0.5 + _glow.value * 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.3 * _glow.value),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Text(
            widget.text,
            style: TextStyle(
              color: widget.color,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }
}

/// 月卡开通对话框的利益列表项
class _BenefitRow extends StatelessWidget {
  final String text;
  const _BenefitRow(this.text);
  @override
  Widget build(BuildContext ctx) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 16),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    ),
  );
}

