import 'package:flutter/material.dart';
import '../core/daily_challenge.dart';
import '../core/daily_challenge_manager.dart';

/// 每日挑战屏幕
class DailyChallengeScreen extends StatefulWidget {
  final DailyChallengeService manager;

  const DailyChallengeScreen({super.key, required this.manager});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  late ChallengeDisplayInfo _info;

  @override
  void initState() {
    super.initState();
    _info = widget.manager.getDisplayInfo();
  }

  void _refresh() {
    setState(() {
      _info = widget.manager.getDisplayInfo();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('每日挑战',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_info.streak > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department,
                          color: Colors.orange, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${_info.streak}天连续',
                        style: const TextStyle(
                            color: Colors.orange, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 主题标签
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF00D9FF)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '🏛 ${_info.theme}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
            ),
            const SizedBox(height: 20),

            // 标题
            Text(
              _info.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),

            // 描述
            Text(
              _info.description,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 24),

            // 进度条
            _buildProgressSection(),
            const SizedBox(height: 24),

            // 目标标签
            _buildTargetLabels(),
            const SizedBox(height: 24),

            // 奖励
            _buildRewardsSection(),
            const SizedBox(height: 32),

            // 行动按钮
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    final progress = _info.progress / 100;
    final isDone = _info.isCompleted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isDone ? '✅ 已完成' : '进行中',
              style: TextStyle(
                color: isDone ? Colors.green : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${_info.progress}%',
              style: TextStyle(
                color: isDone ? Colors.green : const Color(0xFF00D9FF),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation(
              isDone ? Colors.green : const Color(0xFF00D9FF),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTargetLabels() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '📍 今日目标',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _info.targetLabels.map((label) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.5)),
              ),
              child: Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Text(
          '扫描识别包含这些标签的文物，可获得稀有度提升！',
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildRewardsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🎁 奖励',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._info.rewards.map((reward) {
          IconData icon;
          Color color;
          switch (reward.type) {
            case RewardType.card:
              icon = Icons.style;
              color = const Color(0xFFFF9800);
              break;
            case RewardType.mana:
              icon = Icons.water_drop;
              color = const Color(0xFF2196F3);
              break;
            case RewardType.chest:
              icon = Icons.card_giftcard;
              color = const Color(0xFF9C27B0);
              break;
            case RewardType.title:
              icon = Icons.emoji_events;
              color = Colors.amber;
              break;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    reward.description,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
                if (_info.isRewardClaimed)
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActionButtons() {
    if (!_info.isCompleted) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () async {
            await widget.manager.addProgress(100);
            _refresh();
          },
          icon: const Icon(Icons.rocket_launch),
          label: const Text('模拟完成挑战（测试用）'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C63FF),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      );
    }

    if (_info.isRewardClaimed) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('奖励已领取 ✓',
                style: TextStyle(
                    color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          final rewards = await widget.manager.claimRewards();
          if (mounted) {
            _refresh();
            _showRewardDialog(rewards);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: const Text('🎁 领取奖励',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  void _showRewardDialog(List<DailyReward> rewards) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Row(
          children: [
            Icon(Icons.celebration, color: Colors.amber),
            SizedBox(width: 8),
            Text('奖励到账！', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: rewards.map((r) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('✓ ${r.description}',
                  style: const TextStyle(color: Colors.white70)),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('收到！', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }
}
