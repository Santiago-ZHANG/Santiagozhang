import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/card.dart';
import 'daily_challenge.dart';

/// 每日挑战持久化管理器
/// 处理进度保存、奖励领取、连续打卡追踪
class DailyChallengeManager extends ChangeNotifier {
  static const String _storageKey = 'daily_challenges_v2';

  DailyChallenge? _todayChallenge;
  int _streak = 0;
  DateTime? _lastCompletionDate;
  final Set<String> _claimedRewardIds = {};

  DailyChallenge get todayChallenge {
    _todayChallenge ??= DailyChallenge.forDate(DateTime.now());
    return _todayChallenge!;
  }

  int get streak => _streak;
  bool get isCompleted => todayChallenge.isCompleted;
  bool get canClaimReward => todayChallenge.isCompleted && !_isRewardClaimed(todayChallenge.id);

  /// 从存储加载
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_storageKey);
      if (data != null) {
        final json = jsonDecode(data) as Map<String, dynamic>;
        _streak = json['streak'] ?? 0;
        final lastDateStr = json['lastCompletionDate'] as String?;
        if (lastDateStr != null) {
          _lastCompletionDate = DateTime.parse(lastDateStr);
        }
        _claimedRewardIds.clear();
        (json['claimedIds'] as List?)?.forEach((id) {
          _claimedRewardIds.add(id as String);
        });

        // 检查日期，决定是否需要刷新挑战
        _refreshIfNeeded();

        // 跨天结算：完成过则打卡天数+1
        _checkStreakOnLoad();
      }
    } catch (e) {
      debugPrint('Error loading daily challenge: $e');
    }
  }

  /// 保存到存储
  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = {
        'streak': _streak,
        'lastCompletionDate': _lastCompletionDate?.toIso8601String(),
        'claimedIds': _claimedRewardIds.toList(),
      };
      await prefs.setString(_storageKey, jsonEncode(json));
    } catch (e) {
      debugPrint('Error saving daily challenge: $e');
    }
  }

  /// 检查日期是否需要刷新挑战
  void _refreshIfNeeded() {
    final today = DateTime.now();
    final challengeDate = todayChallenge.date;
    if (challengeDate.year != today.year ||
        challengeDate.month != today.month ||
        challengeDate.day != today.day) {
      _todayChallenge = DailyChallenge.forDate(today);
    }
  }

  /// 启动时检查连续打卡
  void _checkStreakOnLoad() {
    if (_lastCompletionDate == null) return;
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(_lastCompletionDate!.year,
            _lastCompletionDate!.month, _lastCompletionDate!.day))
        .inDays;
    if (diff > 1) {
      // 打卡断了
      _streak = 0;
    }
  }

  /// 增加进度
  Future<void> addProgress(int delta) async {
    final challenge = _getMutableChallenge();
    challenge.progress = (challenge.progress + delta).clamp(0, 100);

    if (challenge.progress >= 100 && !challenge.isCompleted) {
      challenge.isCompleted = true;
      _onChallengeCompleted();
    }

    await _save();
    notifyListeners();
  }

  /// 领取奖励
  Future<List<DailyReward>> claimRewards() async {
    if (!canClaimReward) return [];

    final challenge = todayChallenge;
    _claimedRewardIds.add(challenge.id);
    await _save();
    notifyListeners();
    return challenge.rewards;
  }

  bool _isRewardClaimed(String challengeId) {
    return _claimedRewardIds.contains(challengeId);
  }

  void _onChallengeCompleted() {
    final now = DateTime.now();
    if (_lastCompletionDate != null) {
      final diff = DateTime(now.year, now.month, now.day)
          .difference(DateTime(_lastCompletionDate!.year,
              _lastCompletionDate!.month, _lastCompletionDate!.day))
          .inDays;
      if (diff == 1) {
        // 连续第二天
        _streak++;
      } else if (diff > 1) {
        // 断了
        _streak = 1;
      }
      // diff == 0 同一天完成，不重复+1
    } else {
      _streak = 1;
    }
    _lastCompletionDate = now;
  }

  /// 获取今日加成（用于扫描时）
  RelicBoost? getBoost() => todayChallenge.relicBoost;

  /// 检查标签是否匹配主题
  bool matchesTheme(String label) {
    final challenge = todayChallenge;
    final lower = label.toLowerCase();
    return challenge.targetLabels
        .any((t) => lower.contains(t.toLowerCase()));
  }

  /// 获取当前挑战的 Mutable 引用（内部用）
  DailyChallenge _getMutableChallenge() {
    return _todayChallenge ??= todayChallenge;
  }

  /// 获取挑战展示信息
  ChallengeDisplayInfo getDisplayInfo() {
    final challenge = todayChallenge;
    return ChallengeDisplayInfo(
      title: challenge.title,
      description: challenge.description,
      theme: challenge.theme,
      targetLabels: challenge.targetLabels,
      rewards: challenge.rewards,
      progress: challenge.progress,
      isCompleted: challenge.isCompleted,
      isRewardClaimed: _isRewardClaimed(challenge.id),
      streak: _streak,
    );
  }
}

/// 挑战展示信息（用于UI）
class ChallengeDisplayInfo {
  final String title;
  final String description;
  final String theme;
  final List<String> targetLabels;
  final List<DailyReward> rewards;
  final int progress;
  final bool isCompleted;
  final bool isRewardClaimed;
  final int streak;

  ChallengeDisplayInfo({
    required this.title,
    required this.description,
    required this.theme,
    required this.targetLabels,
    required this.rewards,
    required this.progress,
    required this.isCompleted,
    required this.isRewardClaimed,
    required this.streak,
  });

  /// 获取每日挑战显示信息
  Map<String, dynamic> getDisplayInfo() {
    if (_challenge != null) {
      return {
        'title': _challenge!['title'] ?? '今日挑战',
        'desc': _challenge!['desc'] ?? '',
        'progress': _challenge!['progress'] ?? 0.0,
        'target': _challenge!['target'] ?? 1,
      };
    }
    return {
      'title': '今日挑战',
      'desc': '完成挑战获得奖励',
      'progress': 0.0,
      'target': 1,
    };
  }
}
