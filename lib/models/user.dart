/// User data model
class User {
  final String id;
  final String name;
  int level;
  int exp;
  int coins;
  int freeCardCredits;
  int totalWins;
  int totalLosses;
  String rank;        // 段位名称: 青铜/白银/黄金/钻石/大师
  int ladderStars;   // 当前段位星星(0-5)，大师无星星
  List<String> ownedSkins;
  List<String> ownedCardFrames;
  DateTime createdAt;

  // 月卡
  DateTime? monthlyCardExpiry;      // 月卡到期时间
  DateTime? monthlyCardLastClaim;   // 上次领取每日奖励日期

  User({
    required this.id,
    required this.name,
    this.level = 1,
    this.exp = 0,
    this.coins = 0,
    this.freeCardCredits = 50, // 初始50次免费制作
    this.totalWins = 0,
    this.totalLosses = 0,
    this.rank = '青铜',
    this.ladderStars = 0,
    this.ownedSkins = const [],
    this.ownedCardFrames = const ['default'],
    DateTime? createdAt,
    this.monthlyCardExpiry,
    this.monthlyCardLastClaim,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Win rate calculation
  int get winRate {
    final total = totalWins + totalLosses;
    if (total == 0) return 0;
    return ((totalWins / total) * 100).round();
  }

  // ─── 月卡 ─────────────────────────────────────────────────────────────────
  bool get hasMonthlyCard =>
      monthlyCardExpiry != null && monthlyCardExpiry!.isAfter(DateTime.now());

  bool get canClaimMonthlyReward {
    if (!hasMonthlyCard) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (monthlyCardLastClaim == null) return true;
    final last = DateTime(
      monthlyCardLastClaim!.year,
      monthlyCardLastClaim!.month,
      monthlyCardLastClaim!.day,
    );
    return today.isAfter(last);
  }

  int get monthlyCardDaysLeft {
    if (monthlyCardExpiry == null) return 0;
    return monthlyCardExpiry!.difference(DateTime.now()).inDays;
  }

  /// 领取月卡每日奖励（返回领取的制作次数，null表示不可领）
  int? claimMonthlyReward() {
    if (!canClaimMonthlyReward) return null;
    monthlyCardLastClaim = DateTime.now();
    freeCardCredits += 10; // 每日+10次
    return 10;
  }

  /// 激活月卡（给指定天数）
  void activateMonthlyCard({int days = 30}) {
    final now = DateTime.now();
    if (monthlyCardExpiry == null || monthlyCardExpiry!.isBefore(now)) {
      monthlyCardExpiry = now.add(Duration(days: days));
    } else {
      monthlyCardExpiry = monthlyCardExpiry!.add(Duration(days: days));
    }
    // 月卡激活时补满制作次数
    freeCardCredits += 50;
  }

  /// 升级所需经验值（每级递增）
  static int expForLevel(int lvl) => (lvl * 50) + 50;

  /// 当前等级可用的卡组编号列表（1-based）
  List<int> get unlockedDecks {
    if (level < 50) return [1];
    if (level < 100) return [1, 2];
    if (level < 150) return [1, 2, 3];
    if (level < 200) return [1, 2, 3, 4];
    return [1, 2, 3, 4, 5];
  }

  /// 当前等级最多可持有的卡牌数量
  int get maxCards {
    // 每50级解锁一个卡组，每个卡组30张卡
    // Level 1-49: 30张, Level 50-99: 60张, Level 100-149: 90张...
    int decks = (level ~/ 50) + 1;
    return decks * 30;
  }

  /// 添加经验值，可能触发升级
  void addExp(int amount) {
    exp += amount;
    while (exp >= expForLevel(level)) {
      exp -= expForLevel(level);
      level++;
      // 升级时增加免费制作次数
      freeCardCredits += 5;
    }
  }

  /// Add win
  void addWin() {
    totalWins++;
    _checkRankUp();
  }

  /// Add loss
  void addLoss() {
    totalLosses++;
  }

  /// 段位索引: 0=青铜, 1=白银, 2=黄金, 3=钻石, 4=大师
  static const _tierNames = ['青铜', '白银', '黄金', '钻石', '大师'];

  /// 当前段位索引(0-4)
  int get tierIndex => _tierNames.indexOf(rank).clamp(0, 4);

  /// 星星是否已满(可晋升)
  bool get starsMaxed => ladderStars >= 5 || rank == '大师';

  /// 星星显示字符串
  String get starsDisplay {
    if (rank == '大师') return '★★★';
    return List.generate(5, (i) => i < ladderStars ? '★' : '☆').join();
  }

  /// 天梯对战后来调用，自动处理星级增删
  void onLadderResult({required bool isWin, int starDelta = 1}) {
    if (rank == '大师') return; // 大师最高段位，不降
    if (isWin) {
      ladderStars += starDelta;
      // 5星晋升
      if (ladderStars >= 5 && tierIndex < 4) {
        ladderStars = 0;
        rank = _tierNames[tierIndex + 1];
      }
    } else {
      // 保护机制: 青铜白银首颗星不掉，0星时输不扣星
      if (ladderStars > 0) {
        ladderStars -= 1;
      }
    }
    // 大师不允许降回钻石
    if (rank == '大师') ladderStars = 0;
  }

  /// Check and update rank (legacy, superseded by onLadderResult)
  void _checkRankUp() {
    // now handled by onLadderResult
  }

  /// Use card credit
  bool useCredit() {
    if (freeCardCredits <= 0) return false;
    freeCardCredits--;
    return true;
  }

  /// Add credits (from purchase or reward)
  void addCredits(int amount) {
    freeCardCredits += amount;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'level': level,
    'exp': exp,
    'coins': coins,
    'freeCardCredits': freeCardCredits,
    'totalWins': totalWins,
    'totalLosses': totalLosses,
    'rank': rank,
    'ladderStars': ladderStars,
    'ownedSkins': ownedSkins,
    'ownedCardFrames': ownedCardFrames,
    'createdAt': createdAt.toIso8601String(),
    'monthlyCardExpiry': monthlyCardExpiry?.toIso8601String(),
    'monthlyCardLastClaim': monthlyCardLastClaim?.toIso8601String(),
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'],
    level: json['level'] ?? 1,
    exp: json['exp'] ?? 0,
    coins: json['coins'] ?? 0,
    freeCardCredits: json['freeCardCredits'] ?? 50,
    totalWins: json['totalWins'] ?? 0,
    totalLosses: json['totalLosses'] ?? 0,
    rank: json['rank'] ?? '青铜',
    ladderStars: json['ladderStars'] ?? 0,
    ownedSkins: List<String>.from(json['ownedSkins'] ?? []),
    ownedCardFrames: List<String>.from(json['ownedCardFrames'] ?? ['default']),
    createdAt: DateTime.parse(json['createdAt']),
    monthlyCardExpiry: json['monthlyCardExpiry'] != null
        ? DateTime.parse(json['monthlyCardExpiry'])
        : null,
    monthlyCardLastClaim: json['monthlyCardLastClaim'] != null
        ? DateTime.parse(json['monthlyCardLastClaim'])
        : null,
  );
}
