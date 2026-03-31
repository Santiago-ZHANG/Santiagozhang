import 'package:flutter/material.dart';
import '../core/battle_system.dart';

/// 对战记录条目
class MatchRecord {
  final DateTime timestamp;
  final bool isWin;
  final int playerHealth;
  final int enemyHealth;
  final int turns;
  final int cardsPlayed;

  MatchRecord({
    required this.timestamp,
    required this.isWin,
    required this.playerHealth,
    required this.enemyHealth,
    required this.turns,
    required this.cardsPlayed,
  });

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'isWin': isWin,
    'playerHealth': playerHealth,
    'enemyHealth': enemyHealth,
    'turns': turns,
    'cardsPlayed': cardsPlayed,
  };

  factory MatchRecord.fromJson(Map<String, dynamic> json) => MatchRecord(
    timestamp: DateTime.parse(json['timestamp'] as String),
    isWin: json['isWin'] as bool,
    playerHealth: json['playerHealth'] as int,
    enemyHealth: json['enemyHealth'] as int,
    turns: json['turns'] as int,
    cardsPlayed: json['cardsPlayed'] as int,
  );
}

/// 对战记录管理器（轻量，仅存内存+SharedPreferences）
class MatchHistoryManager {
  static const int _maxRecords = 50;
  final List<MatchRecord> _records = [];

  List<MatchRecord> get records => List.unmodifiable(_records);

  void addRecord(MatchRecord record) {
    _records.insert(0, record);
    if (_records.length > _maxRecords) {
      _records.removeLast();
    }
  }

  int get totalWins => _records.where((r) => r.isWin).length;
  int get totalLosses => _records.where((r) => !r.isWin).length;
  double get winRate => _records.isEmpty ? 0 : totalWins / _records.length * 100;

  int get maxWinStreak {
    int best = 0, current = 0;
    for (final r in _records) {
      if (r.isWin) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }

  int get maxLossStreak {
    int best = 0, current = 0;
    for (final r in _records) {
      if (!r.isWin) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }

  /// 最近N场的胜负情况
  List<bool> recentResults(int n) {
    return _records.take(n).map((r) => r.isWin).toList();
  }
}

/// 对战记录界面
class MatchHistoryScreen extends StatelessWidget {
  final List<MatchRecord> records;

  const MatchHistoryScreen({super.key, required this.records});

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
          '📜 对战记录',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: records.isEmpty
          ? _buildEmptyState()
          : _buildRecordList(records),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('📜', style: TextStyle(fontSize: 64)),
          SizedBox(height: 16),
          Text(
            '暂无对战记录',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            '完成一场对战后，这里将显示记录',
            style: TextStyle(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordList(List<MatchRecord> records) {
    return Column(
      children: [
        // 统计面板
        _buildStatsPanel(records),
        // 记录列表
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: records.length,
            itemBuilder: (ctx, i) => _MatchRecordCard(record: records[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsPanel(List<MatchRecord> records) {
    final wins = records.where((r) => r.isWin).length;
    final losses = records.where((r) => !r.isWin).length;
    final winRate = records.isEmpty ? 0.0 : wins / records.length * 100;
    int maxStreak = 0, current = 0;
    for (final r in records) {
      if (r.isWin) { current++; if (current > maxStreak) maxStreak = current; }
      else current = 0;
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF252540), Color(0xFF1A1A2E)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatChip('$wins', '胜场', Colors.green),
          _buildStatChip('$losses', '负场', Colors.red),
          _buildStatChip('${winRate.toStringAsFixed(1)}%', '胜率', Colors.blue),
          _buildStatChip('$maxStreak', '连胜', Colors.amber),
        ],
      ),
    );
  }

  Widget _buildStatChip(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
      ],
    );
  }
}

class _MatchRecordCard extends StatelessWidget {
  final MatchRecord record;

  const _MatchRecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final resultColor = record.isWin ? Colors.green : Colors.red;
    final resultIcon = record.isWin ? '✅' : '❌';
    final resultLabel = record.isWin ? '胜利' : '失败';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: resultColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: resultColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // 结果图标
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: resultColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(resultIcon, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          // 详情
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      resultLabel,
                      style: TextStyle(
                        color: resultColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${record.turns}回合',
                      style: const TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.cardsPlayed}张牌 · '
                  '我方剩余${record.playerHealth} · '
                  '敌方剩余${record.enemyHealth}',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          // 时间
          Text(
            _formatTime(record.timestamp),
            style: const TextStyle(color: Colors.white38, fontSize: 10),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return '${dt.month}/${dt.day}';
  }
}
