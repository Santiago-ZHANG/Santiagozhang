/// 应用常量
class AppConstants {
  // 游戏配置
  static const int maxDeckSize = 30;
  static const int maxHandSize = 10;
  static const int startingHealth = 30;
  static const int maxMana = 10;
  static const int laneCount = 3;
  static const int maxCardsPerLane = 5;
  static const int lanesToWin = 2;

  // 新手赠送
  static const int initialFreeCredits = 50;

  // 每日任务奖励
  static const int dailyCreditsReward = 8;
  static const int weeklyCreditsReward = 40;

  // 商店定价
  static const int smallPackCredits = 20;
  static const int mediumPackCredits = 120;
  static const int largePackCredits = 300;
  static const int smallPackPrice = 6;
  static const int mediumPackPrice = 30;
  static const int largePackPrice = 68;
  static const int monthlyCardPrice = 25;
  static const int battlePassPrice = 45;

  // 稀有度总属性上限
  static const Map<String, int> rarityMaxPoints = {
    'n': 500,
    'r': 800,
    'sr': 1200,
    'ssr': 2000,
    'ur': 3000,
  };

  // 稀有度颜色
  static const Map<String, int> rarityColors = {
    'n': 0xFF9E9E9E,
    'r': 0xFF4CAF50,
    'sr': 0xFF2196F3,
    'ssr': 0xFF9C27B0,
    'ur': 0xFFFF9800,
  };
}

/// 存储 Key 常量
class StorageKeys {
  static const String user = 'card_realm_user';
  static const String cards = 'card_realm_cards';
  static const String settings = 'card_realm_settings';
  static const String battleHistory = 'card_realm_battle_history';
}
