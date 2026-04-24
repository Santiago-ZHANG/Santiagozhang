import 'dart:convert';
import 'package:flutter/foundation.dart';

/// 成就系统
/// 追踪玩家里程碑，完成奖励
enum AchievementCategory {
  battle,     // 战斗成就
  collection, // 收集成就
  story,      // 故事成就
  special,    // 特殊成就
}

/// 单个成就定义
class AchievementDef {
  final String id;
  final String name;
  final String description;
  final AchievementCategory category;
  final int target;       // 目标值
  final String reward;     // 奖励描述
  final int rewardCoins;  // 奖励金币

  const AchievementDef({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.target,
    required this.reward,
    this.rewardCoins = 100,
  });
}

/// 玩家成就进度
class AchievementProgress {
  final String id;
  final int target;
  int current;
  bool unlocked;
  DateTime? unlockedAt;

  AchievementProgress({
    required this.id,
    required this.target,
    this.current = 0,
    this.unlocked = false,
    this.unlockedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'current': current,
    'unlocked': unlocked,
    'unlockedAt': unlockedAt?.toIso8601String(),
  };

  factory AchievementProgress.fromJson(Map<String, dynamic> json) {
    return AchievementProgress(
      id: json['id'] as String,
      target: 0,
      current: json['current'] as int? ?? 0,
      unlocked: json['unlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
    );
  }
}

/// 成就管理器
class AchievementManager extends ChangeNotifier {
  /// 全部成就定义
  static const List<AchievementDef> _achievements = [
    // ── 战斗成就 ──────────────────────────────────────────────────────────────
    AchievementDef(
      id: 'first_battle',
      name: '初出茅庐',
      description: '完成第一场对战',
      category: AchievementCategory.battle,
      target: 1,
      reward: '称号「初学者」',
      rewardCoins: 50,
    ),
    AchievementDef(
      id: 'win_10',
      name: '连胜新星',
      description: '累计获胜10场',
      category: AchievementCategory.battle,
      target: 10,
      reward: '称号「连胜新星」',
      rewardCoins: 200,
    ),
    AchievementDef(
      id: 'win_50',
      name: '沙场老将',
      description: '累计获胜50场',
      category: AchievementCategory.battle,
      target: 50,
      reward: '称号「沙场老将」+ 限定头像框',
      rewardCoins: 500,
    ),
    AchievementDef(
      id: 'win_100',
      name: '常胜将军',
      description: '累计获胜100场',
      category: AchievementCategory.battle,
      target: 100,
      reward: '称号「常胜将军」+ 典藏卡「战神的荣耀」',
      rewardCoins: 1000,
    ),
    AchievementDef(
      id: 'first_win',
      name: '首胜达成',
      description: '获得第一场胜利',
      category: AchievementCategory.battle,
      target: 1,
      reward: '称号「首胜」+ 100金币',
      rewardCoins: 100,
    ),
    AchievementDef(
      id: 'crit_master',
      name: '暴击达人',
      description: '累计触发暴击50次',
      category: AchievementCategory.battle,
      target: 50,
      reward: '称号「暴击达人」',
      rewardCoins: 200,
    ),
    AchievementDef(
      id: 'lane_conqueror',
      name: '线路霸主',
      description: '单场战斗占领全部3条线路',
      category: AchievementCategory.battle,
      target: 1,
      reward: '称号「线路霸主」',
      rewardCoins: 150,
    ),
    AchievementDef(
      id: 'perfect_victory',
      name: '完美胜利',
      description: '以满血状态获胜',
      category: AchievementCategory.battle,
      target: 1,
      reward: '称号「完美胜利」',
      rewardCoins: 100,
    ),

    // ── 收集成就 ──────────────────────────────────────────────────────────────
    AchievementDef(
      id: 'collect_10',
      name: '初入收藏',
      description: '收集10张卡牌',
      category: AchievementCategory.collection,
      target: 10,
      reward: '100金币',
      rewardCoins: 100,
    ),
    AchievementDef(
      id: 'collect_50',
      name: '收藏家',
      description: '收集50张卡牌',
      category: AchievementCategory.collection,
      target: 50,
      reward: '称号「收藏家」+ 200金币',
      rewardCoins: 200,
    ),
    AchievementDef(
      id: 'collect_100',
      name: '大收藏家',
      description: '收集100张卡牌',
      category: AchievementCategory.collection,
      target: 100,
      reward: '称号「大收藏家」+ 保底卡池更新',
      rewardCoins: 500,
    ),
    AchievementDef(
      id: 'first_ssr',
      name: '典藏初现',
      description: '首次获得典藏级(SSR)卡牌',
      category: AchievementCategory.collection,
      target: 1,
      reward: '称号「典藏初现」',
      rewardCoins: 100,
    ),
    AchievementDef(
      id: 'first_ur',
      name: '限定降临',
      description: '首次获得限定级(UR)卡牌',
      category: AchievementCategory.collection,
      target: 1,
      reward: '称号「限定降临」+ 500金币',
      rewardCoins: 500,
    ),
    AchievementDef(
      id: 'full_rarity_n',
      name: '齐全普通',
      description: '集齐所有普通(N)卡牌',
      category: AchievementCategory.collection,
      target: 1,
      reward: '称号「齐全普通」',
      rewardCoins: 100,
    ),
    AchievementDef(
      id: 'scan_50',
      name: '扫描达人',
      description: '使用扫描仪50次',
      category: AchievementCategory.collection,
      target: 50,
      reward: '称号「扫描达人」+ 制作次数×10',
      rewardCoins: 300,
    ),

    // ── 故事成就 ──────────────────────────────────────────────────────────────
    AchievementDef(
      id: 'story_chapter1',
      name: '故事开篇',
      description: '完成第一章故事',
      category: AchievementCategory.story,
      target: 1,
      reward: '称号「故事探索者」',
      rewardCoins: 100,
    ),
    AchievementDef(
      id: 'story_chapter3',
      name: '桃园结义',
      description: '完成第三章故事',
      category: AchievementCategory.story,
      target: 1,
      reward: '称号「桃园结义」+ 限定卡牌',
      rewardCoins: 200,
    ),
    AchievementDef(
      id: 'story_all',
      name: '天下大势',
      description: '完成全部6章故事',
      category: AchievementCategory.story,
      target: 1,
      reward: '称号「天下大势」+ 典藏卡「故事完整通关」',
      rewardCoins: 1000,
    ),
    AchievementDef(
      id: 'daily_7',
      name: '坚持不懈',
      description: '连续7天完成每日挑战',
      category: AchievementCategory.story,
      target: 7,
      reward: '称号「坚持不懈」',
      rewardCoins: 300,
    ),

    // ── 特殊成就 ──────────────────────────────────────────────────────────────
    AchievementDef(
      id: 'daily_first',
      name: '每日必做',
      description: '完成第一个每日挑战',
      category: AchievementCategory.special,
      target: 1,
      reward: '称号「勤勉」',
      rewardCoins: 50,
    ),
    AchievementDef(
      id: 'all_types',
      name: '全能选手',
      description: '同时拥有所有类型的卡牌(单位/法术/装备)',
      category: AchievementCategory.special,
      target: 1,
      reward: '称号「全能选手」',
      rewardCoins: 200,
    ),
    AchievementDef(
      id: 'all_elements',
      name: '五行大师',
      description: '拥有所有元素属性的卡牌',
      category: AchievementCategory.special,
      target: 1,
      reward: '称号「五行大师」',
      rewardCoins: 200,
    ),
  ];

  /// 当前进度
  final Map<String, AchievementProgress> _progress = {};

  AchievementManager() {
    _initProgress();
  }

  void _initProgress() {
    for (final def in _achievements) {
      _progress[def.id] = AchievementProgress(id: def.id, target: def.target);
    }
  }

  List<AchievementDef> get allAchievements => _achievements;

  AchievementDef? getDef(String id) {
    try {
      return _achievements.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  AchievementProgress? getProgress(String id) => _progress[id];

  List<AchievementProgress> get unlockedAchievements =>
      _progress.values.where((p) => p.unlocked).toList();

  List<AchievementProgress> get lockedAchievements =>
      _progress.values.where((p) => !p.unlocked).toList();

  int get totalUnlocked => _progress.values.where((p) => p.unlocked).length;

  double get completionRate =>
      totalUnlocked / _achievements.length;

  /// 更新成就进度
  /// 返回解锁的成就列表（用于发放奖励）
  List<AchievementDef> increment(String id, {int amount = 1}) {
    final prog = _progress[id];
    if (prog == null || prog.unlocked) return [];

    prog.current += amount;

    final def = getDef(id);
    if (def == null) return [];

    if (prog.current >= def.target && !prog.unlocked) {
      prog.unlocked = true;
      prog.unlockedAt = DateTime.now();
      notifyListeners();
      return [def];
    }

    notifyListeners();
    return [];
  }

  /// 设置成就进度（直接设置，例如：收集了N张卡）
  void setProgress(String id, int value) {
    final prog = _progress[id];
    if (prog == null || prog.unlocked) return;

    prog.current = value;

    final def = getDef(id);
    if (def != null && prog.current >= def.target) {
      prog.unlocked = true;
      prog.unlockedAt = DateTime.now();
    }
    notifyListeners();
  }

  /// 批量更新多个成就进度
  List<AchievementDef> incrementMany(Map<String, int> increments) {
    final newlyUnlocked = <AchievementDef>[];
    for (final entry in increments.entries) {
      newlyUnlocked.addAll(increment(entry.key, amount: entry.value));
    }
    return newlyUnlocked;
  }

  /// 获取某类别的成就列表
  List<AchievementDef> getByCategory(AchievementCategory cat) {
    return _achievements.where((a) => a.category == cat).toList();
  }

  /// 加载存档
  Future<void> load(Map<String, dynamic>? saved) async {
    if (saved == null) return;
    for (final entry in saved.entries) {
      if (_progress.containsKey(entry.key)) {
        _progress[entry.key!] = AchievementProgress.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }
    notifyListeners();
  }

  /// 导出存档
  Map<String, dynamic> export() {
    return _progress.map((id, prog) => MapEntry(id, prog.toJson()));
  }

  /// 获取待领取奖励的成就
  List<AchievementDef> get pendingRewards {
    return _achievements.where((def) {
      final prog = _progress[def.id];
      return prog?.unlocked == true;
    }).toList();
  }
}
