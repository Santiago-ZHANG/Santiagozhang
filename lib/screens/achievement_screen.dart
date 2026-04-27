import 'package:flutter/material.dart';
import '../core/achievement_system.dart';

/// 成就界面
class AchievementScreen extends StatefulWidget {
  final AchievementManager? manager;

  const AchievementScreen({super.key, this.manager});

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  AchievementManager get _mgr => widget.manager ?? AchievementManager();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '🏆 成就',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          _buildOverallProgress(),
          const SizedBox(width: 16),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.amber,
          labelColor: Colors.amber,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: '⚔️ 战斗'),
            Tab(text: '📦 收集'),
            Tab(text: '📖 故事'),
            Tab(text: '⭐ 特殊'),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.manager ?? AchievementManager(),
        builder: (context, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildCategoryList(AchievementCategory.battle),
              _buildCategoryList(AchievementCategory.collection),
              _buildCategoryList(AchievementCategory.story),
              _buildCategoryList(AchievementCategory.special),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverallProgress() {
    final total = _mgr.allAchievements.length;
    final done = _mgr.totalUnlocked;
    final pct = total > 0 ? done / total : 0.0;

    return GestureDetector(
      onTap: () => _showAllAchievements(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                value: pct,
                strokeWidth: 2,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation(Colors.amber),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$done/$total',
              style: const TextStyle(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(AchievementCategory category) {
    final achievements = _mgr.getByCategory(category);
    final unlocked = achievements.where((a) {
      final prog = _mgr.getProgress(a.id);
      return prog?.unlocked == true;
    }).length;

    return Column(
      children: [
        // 类别进度头
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.white.withOpacity(0.03),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _categoryLabel(category),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                '$unlocked/${achievements.length}',
                style: TextStyle(
                  color: unlocked == achievements.length
                      ? Colors.green
                      : Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: achievements.length,
            itemBuilder: (ctx, i) {
              final def = achievements[i];
              final prog = _mgr.getProgress(def.id);
              return _AchievementCard(
                def: def,
                progress: prog,
                onTap: () => _showAchievementDetail(def, prog),
              );
            },
          ),
        ),
      ],
    );
  }

  String _categoryLabel(AchievementCategory cat) {
    switch (cat) {
      case AchievementCategory.battle:
        return '⚔️ 战斗成就';
      case AchievementCategory.collection:
        return '📦 收集成就';
      case AchievementCategory.story:
        return '📖 故事成就';
      case AchievementCategory.special:
        return '⭐ 特殊成就';
    }
  }

  void _showAchievementDetail(AchievementDef def, AchievementProgress? prog) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              prog?.unlocked == true ? Icons.emoji_events : Icons.lock_outline,
              color: prog?.unlocked == true ? Colors.amber : Colors.grey,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                def.name,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              def.description,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            if (prog != null && !prog.unlocked) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (prog.current / def.target).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation(Color(0xFFD4AF37)),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${prog.current} / ${def.target}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
            if (prog?.unlocked == true) ...[
              const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 18),
                  SizedBox(width: 6),
                  Text('已完成', style: TextStyle(color: Colors.green)),
                ],
              ),
              if (prog?.unlockedAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  '解锁时间: ${_formatDate(prog!.unlockedAt!)}',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.card_giftcard, color: Colors.amber, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      def.reward,
                      style: const TextStyle(color: Colors.amber, fontSize: 13),
                    ),
                  ),
                  Text(
                    '+${def.rewardCoins}🪙',
                    style: const TextStyle(
                        color: Colors.amber, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭', style: TextStyle(color: Colors.white54)),
          ),
        ],
      ),
    );
  }

  void _showAllAchievements() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '🏆 成就总览',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildOverallGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallGrid() {
    final total = _mgr.allAchievements.length;
    final done = _mgr.totalUnlocked;

    return Column(
      children: [
        Text(
          '$done / $total',
          style: const TextStyle(
            color: Colors.amber,
            fontSize: 36,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          '成就已解锁',
          style: TextStyle(color: Colors.white54),
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: total > 0 ? done / total : 0,
            minHeight: 12,
            backgroundColor: Colors.white12,
            valueColor: const AlwaysStoppedAnimation(Color(0xFFD4AF37)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${((done / total) * 100).toStringAsFixed(1)}% 完成',
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }
}

class _AchievementCard extends StatelessWidget {
  final AchievementDef def;
  final AchievementProgress? progress;
  final VoidCallback? onTap;

  const _AchievementCard({
    required this.def,
    this.progress,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = progress?.unlocked == true;
    final current = progress?.current ?? 0;
    final pct = (current / def.target).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unlocked
              ? Colors.amber.withOpacity(0.1)
              : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: unlocked
                ? Colors.amber.withOpacity(0.5)
                : Colors.white.withOpacity(0.08),
          ),
        ),
        child: Row(
          children: [
            // 图标
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: unlocked
                    ? Colors.amber.withOpacity(0.2)
                    : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                unlocked ? Icons.emoji_events : Icons.lock_outline,
                color: unlocked ? Colors.amber : Colors.white30,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            // 信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    def.name,
                    style: TextStyle(
                      color: unlocked ? Colors.amber : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    def.description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(unlocked ? 0.8 : 0.5),
                      fontSize: 11,
                    ),
                  ),
                  if (!unlocked) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 4,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation(Color(0xFFD4AF37)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // 奖励
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  unlocked ? '✓' : '+${def.rewardCoins}🪙',
                  style: TextStyle(
                    color: unlocked ? Colors.green : Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                if (!unlocked)
                  Text(
                    '$current/${def.target}',
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 10),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
