import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/daily_challenge_manager.dart';
import 'core/story_manager.dart';
import 'providers/card_collection.dart';
import 'providers/user_provider.dart';
import 'providers/battle_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 设置状态栏样式
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // 设置屏幕方向
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 提前加载每日挑战管理器
  final dailyManager = DailyChallengeManager();
  await dailyManager.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: dailyManager),
        ChangeNotifierProvider(create: (_) => CardCollection()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => BattleProvider()),
        ChangeNotifierProvider(create: (_) => StoryManager()),
      ],
      child: const CardRealmApp(),
    ),
  );
}
