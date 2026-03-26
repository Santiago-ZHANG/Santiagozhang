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
  String rank;
  List<String> ownedSkins;
  List<String> ownedCardFrames;
  DateTime createdAt;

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
    this.ownedSkins = const [],
    this.ownedCardFrames = const ['default'],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Win rate calculation
  int get winRate {
    final total = totalWins + totalLosses;
    if (total == 0) return 0;
    return ((totalWins / total) * 100).round();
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

  /// Check and update rank
  void _checkRankUp() {
    final wins = totalWins;
    if (wins >= 100) {
      rank = '王者';
    } else if (wins >= 50) {
      rank = '钻石';
    } else if (wins >= 25) {
      rank = '铂金';
    } else if (wins >= 10) {
      rank = '黄金';
    } else if (wins >= 5) {
      rank = '白银';
    } else {
      rank = '青铜';
    }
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
    'ownedSkins': ownedSkins,
    'ownedCardFrames': ownedCardFrames,
    'createdAt': createdAt.toIso8601String(),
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
    ownedSkins: List<String>.from(json['ownedSkins'] ?? []),
    ownedCardFrames: List<String>.from(json['ownedCardFrames'] ?? ['default']),
    createdAt: DateTime.parse(json['createdAt']),
  );
}
