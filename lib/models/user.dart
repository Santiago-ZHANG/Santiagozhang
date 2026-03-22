/// User data model
class User {
  final String id;
  final String name;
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
