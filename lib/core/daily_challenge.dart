import 'dart:math';
import '../models/card.dart';

/// 每日挑战系统
/// 每天生成一个主题挑战，扫描指定类型文物可获得加成
class DailyChallenge {
  final String id;
  final DateTime date;
  final String theme;        // 挑战主题
  final String title;        // 标题
  final String description;  // 描述
  final List<String> targetLabels; // 需要扫描的标签
  final RelicBoost? relicBoost;    // 文物加成（如果主题是扫描文物）
  final List<DailyReward> rewards;
  bool isCompleted;
  int progress;        // 0-100

  DailyChallenge({
    required this.id,
    required this.date,
    required this.theme,
    required this.title,
    required this.description,
    required this.targetLabels,
    this.relicBoost,
    required this.rewards,
    this.isCompleted = false,
    this.progress = 0,
  });

  /// 根据日期生成挑战
  factory DailyChallenge.forDate(DateTime date) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final random = Random(seed);

    final challenges = _CHALLENGE_TEMPLATES;
    final template = challenges[random.nextInt(challenges.length)];

    final themes = <List<String>>[
      ['中华文明', '鼎', '青铜', '龙', '汉', '唐', '秦', '周', '玉', '瓷', '古寺'],
      ['古埃及', '金字塔', '狮身人面', '法老', '象形文字', '木乃伊', '方尖碑'],
      ['古希腊罗马', '帕特农', '斗兽场', '罗马', '希腊', '雕塑', '奥林匹克', '石柱'],
      ['建筑巡礼', '塔', '寺庙', '教堂', '宫殿', '城堡', '佛寺', '神社', '阙楼'],
      ['兵器武备', '剑', '矛', '弓', '甲', '戈', '钺', '戟', '弩'],
      ['珍宝赏玩', '金', '玉', '珠宝', '冠', '玺', '金币', '琉璃'],
      ['壁画造像', '壁画', '石刻', '雕像', '岩画', '造像', '石雕'],
      ['中世纪骑士', '铠甲', '骑士', '盾牌', '纹章', '城堡', '长剑'],
      ['近世雅玩', '瓷', '漆', '书', '画', '卷轴', '砚', '笔'],
      ['神话传说', '龙', '凤', '麒麟', '神', '兽', '妖', '仙'],
    ];

    final themeData = themes[random.nextInt(themes.length)];
    final theme = themeData[0];
    final labels = themeData.sublist(1).take(4 + random.nextInt(3)).toList();

    // 生成奖励
    final rewards = <DailyReward>[
      DailyReward(type: RewardType.card, amount: 1, description: '随机SSR卡牌×1'),
      DailyReward(type: RewardType.mana, amount: 50, description: '法力水晶×50'),
    ];
    if (random.nextBool()) {
      rewards.add(DailyReward(
        type: RewardType.chest,
        amount: 1,
        description: '每日宝箱×1',
      ));
    }

    return DailyChallenge(
      id: 'daily_${date.toIso8601String().substring(0, 10)}',
      date: date,
      theme: theme,
      title: template['title']!.replaceAll('{theme}', theme),
      description: template['desc']!.replaceAll('{theme}', theme),
      targetLabels: labels,
      relicBoost: RelicBoost(
        theme: theme,
        bonusRarity: random.nextInt(2), // 0=sr, 1=ssr
        bonusPoints: 20 + random.nextInt(31), // 20-50
        description: '扫描${theme}相关文物，稀有度+1，属性+${20 + random.nextInt(31)}',
      ),
      rewards: rewards,
      isCompleted: false,
      progress: 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'theme': theme,
    'title': title,
    'description': description,
    'targetLabels': targetLabels,
    'isCompleted': isCompleted,
    'progress': progress,
  };
}

class RelicBoost {
  final String theme;
  final int bonusRarity;   // 稀有度提升档数
  final int bonusPoints;  // 属性额外加成
  final String description;

  RelicBoost({
    required this.theme,
    required this.bonusRarity,
    required this.bonusPoints,
    required this.description,
  });
}

enum RewardType { card, mana, chest, title }

class DailyReward {
  final RewardType type;
  final int amount;
  final String description;

  DailyReward({
    required this.type,
    required this.amount,
    required this.description,
  });
}

/// 每日挑战数据服务（纯数据，非Provider）
class DailyChallengeService {
  static const String _storageKey = 'daily_challenges';

  DailyChallenge? _todayChallenge;

  DailyChallenge get todayChallenge {
    _todayChallenge ??= DailyChallenge.forDate(DateTime.now());
    return _todayChallenge!;
  }

  /// 检查是否需要刷新（跨天）
  void checkRefresh() {
    final today = DateTime.now();
    if (_todayChallenge != null) {
      final challengeDate = _todayChallenge!.date;
      if (challengeDate.year != today.year ||
          challengeDate.month != today.month ||
          challengeDate.day != today.day) {
        _todayChallenge = DailyChallenge.forDate(today);
      }
    }
  }

  /// 是否匹配挑战主题（用于扫描识别时检查加成）
  bool matchesTheme(String label) {
    final challenge = todayChallenge;
    final lower = label.toLowerCase();
    return challenge.targetLabels.any(
      (t) => lower.contains(t.toLowerCase()),
    );
  }

  /// 获取挑战加成
  RelicBoost? getBoost() => todayChallenge.relicBoost;

  /// 更新进度
  void updateProgress(int delta) {
    _todayChallenge!.progress = (_todayChallenge!.progress + delta).clamp(0, 100);
    if (_todayChallenge!.progress >= 100) {
      _todayChallenge!.isCompleted = true;
    }
  }
}

const _CHALLENGE_TEMPLATES = <Map<String, String>>[
  {
    'title': '{theme}探索之旅',
    'desc': '今日主题：探索{theme}的奥秘。扫描任意{theme}相关文物，即可获得稀有度提升！',
  },
  {
    'title': '追寻{theme}',
    'desc': '寻访{theme}的遗迹，收集散落的历史碎片。每天首次完成可获得丰厚奖励。',
  },
  {
    'title': '{theme}主题日',
    'desc': '今天是{theme}主题日！扫描并识别{theme}相关文物，生成特殊文物卡牌。',
  },
  {
    'title': '穿越{theme}',
    'desc': '跨越千年，追寻{theme}的光辉岁月。完成挑战，解锁隐藏奖励。',
  },
  {
    'title': '{theme}收集计划',
    'desc': '启动{theme}收集计划！扫描指定文物类型，收集完整历史记忆。',
  },
];
