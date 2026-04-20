import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flame/game.dart';
import '../core/battle_system.dart';
import '../core/achievement_system.dart';
import '../models/card.dart';
import '../providers/battle_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/card_widget.dart';
import '../game/battle_game.dart';
import '../game/effects.dart' show battleSounds;

/// 对战屏幕
class BattleScreen extends StatefulWidget {
  final List<GameCard> playerDeck;

  const BattleScreen({super.key, required this.playerDeck});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  late BattleProvider _battleProvider;

  @override
  void initState() {
    super.initState();
    _battleProvider = BattleProvider();
    _battleProvider.startBattle(widget.playerDeck);
  }

  void restartBattle() {
    setState(() {
      _battleProvider = BattleProvider();
      _battleProvider.startBattle(widget.playerDeck);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _battleProvider,
      child: _BattleScreenContent(
        onRestart: () {
          Navigator.pop(context); // 关闭结算弹窗
          restartBattle(); // 重启战斗
        },
      ),
    );
  }
}

class _BattleScreenContent extends StatelessWidget {
  final VoidCallback? onRestart;

  const _BattleScreenContent({this.onRestart});

  @override
  Widget build(BuildContext context) {
    return Consumer<BattleProvider>(
      builder: (context, battle, child) {
        final state = battle.state;

        if (state == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 显示胜负结果
        if (battle.battleResult != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showBattleResult(context, battle.battleResult!);
          });
        }

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A1A2E), Color(0xFF0F0F1A)],
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  // 底层: Flame 战场动画层
                  Positioned.fill(
                    child: GameWidget(
                      game: FlameBattleGame(
                        battleSystem: battle.battleSystem!,
                      ),
                      backgroundBuilder: (context) => Container(
                        color: const Color(0xFF1C1C2E),
                      ),
                    ),
                  ),
                  // 战斗日志（右上角悬浮）
                  Positioned(
                    top: 120,
                    right: 8,
                    child: _CombatLogPanel(logs: battle.combatLog),
                  ),
                  // 顶层: Flutter UI 层
                  Column(
                    children: [
                      _buildTopBar(state, battle),
                      const SizedBox(height: 8),
                      // 敌方手牌（卡背图标）
                      _buildEnemyHandIndicator(state),
                      // 敌方线路指示
                      _buildEnemyFieldIndicator(state),
                      // 法力值与回合指示
                      _buildCenter(state),
                      // 玩家线路选择
                      _buildPlayerField(state),
                      const Spacer(),
                      // 玩家手牌
                      _buildPlayerHand(state, battle),
                      _buildBottomBar(state, battle),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BattleState state, BattleProvider battle) {
    // 全力一击激活时顶部金色脉冲条
    final isFullPower = battle.isFullPowerStrikeActive;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 全力一击顶部指示条
        if (isFullPower)
          Container(
            width: double.infinity,
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF8C00), Color(0xFFFFD700), Color(0xFFFF8C00)],
              ),
              boxShadow: [
                BoxShadow(color: Color(0xFFFFD700), blurRadius: 8, spreadRadius: 2),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          color: isFullPower
              ? const Color(0xFF1A1000) // 全力一击时背景变暗金色
              : Colors.black26,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 回合数 + 全力一击状态
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        '回合 ${state.turnCount}',
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      if (isFullPower) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF8C00), Color(0xFFFFD700)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFD700).withOpacity(0.6),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: const Text(
                            '⚡全力一击⚡',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (!state.isPlayerTurn)
                    const Text(
                      '敌方回合...',
                      style: TextStyle(color: Colors.red, fontSize: 11),
                    ),
                ],
              ),
              // 敌方：生命 + 意图
              Row(
                children: [
                  _EnemyIntentBadge(
                    icon: battle.enemyIntentIcon,
                    description: battle.getEnemyIntentDescription(),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.smart_toy, color: Colors.red, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '${state.enemyHealth}',
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Icon(Icons.favorite, color: Colors.red, size: 14),
                ],
              ),
              // 玩家生命
              Row(
                children: [
                  Text(
                    '${state.playerHealth}',
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Icon(Icons.favorite, color: Colors.green, size: 14),
                  const SizedBox(width: 4),
                  const Icon(Icons.person, color: Colors.green, size: 20),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnemyFieldIndicator(BattleState state) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: List.generate(3, (lane) {
          final cards = state.enemyField[lane];
          final isOwned = state.enemyLanes[lane];

          return Expanded(
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: isOwned ? Colors.red.withOpacity(0.3) : Colors.black38,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isOwned ? Colors.red : Colors.white24,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isOwned)
                    const Icon(Icons.flag, color: Colors.red, size: 16),
                  Text(
                    '线路 ${lane + 1}',
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                  if (cards.isNotEmpty)
                    Text(
                      '${cards.length}张',
                      style: const TextStyle(color: Colors.white38, fontSize: 9),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCenter(BattleState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              const Text('法力',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
              Row(
                children: List.generate(10, (i) {
                  final filled = i < state.playerMana;
                  // 新充能的水晶有脉冲动画
                  final isNew = i == state.playerMana - 1;
                  return AnimatedContainer(
                    duration: Duration(milliseconds: isNew ? 400 : 200),
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled
                          ? (isNew
                              ? const Color(0xFF64B5F6)
                              : Colors.blue)
                          : Colors.grey[800],
                      border: Border.all(
                          color: filled
                              ? Colors.blue.withOpacity(0.7)
                              : Colors.white12),
                      boxShadow: filled && isNew
                          ? [
                              BoxShadow(
                                  color: Colors.blue.withOpacity(0.6),
                                  blurRadius: 6,
                                  spreadRadius: 1)
                            ]
                          : null,
                    ),
                  );
                }),
              ),
              Text(
                '${state.playerMana}/10',
                style: const TextStyle(color: Colors.blue, fontSize: 12),
              ),
            ],
          ),
          // 回合指示器（带呼吸动画）
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.95, end: 1.05),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: state.isPlayerTurn ? scale : 1.0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: state.isPlayerTurn
                        ? Colors.green.withOpacity(0.9)
                        : Colors.red.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (state.isPlayerTurn ? Colors.green : Colors.red)
                            .withOpacity(0.4),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Text(
                    state.isPlayerTurn ? 'BATTLE' : 'ENEMY TURN',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                ),
              );
            },
          ),
          Column(
            children: [
              const Text('敌方',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
              Row(
                children: List.generate(10, (i) {
                  return Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          i < state.enemyMana ? Colors.orange : Colors.grey[800],
                    ),
                  );
                }),
              ),
              Text(
                '${state.enemyMana}/10',
                style: const TextStyle(color: Colors.orange, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerField(BattleState state) {
    return Consumer<BattleProvider>(
      builder: (context, battle, _) {
        return Container(
          height: 100,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: List.generate(3, (lane) {
              final cards = state.playerField[lane];
              final isOwned = state.playerLanes[lane];
              final isSelected = battle.selectedLane == lane;

              return Expanded(
                child: GestureDetector(
                  onTap: () { HapticFeedback.selectionClick(); if (battle.selectedCard != null && battle.selectedLane == lane) { HapticFeedback.mediumImpact(); battle.playCard(); } else { battle.selectLane(isSelected ? null : lane); } },
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.green.withOpacity(0.3)
                          : isOwned
                              ? Colors.green.withOpacity(0.3)
                              : Colors.black38,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? Colors.green
                            : isOwned
                                ? Colors.green
                                : Colors.white24,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isOwned)
                          const Icon(Icons.flag, color: Colors.green, size: 16),
                        Text(
                          '线路 ${lane + 1}',
                          style:
                              const TextStyle(color: Colors.white54, fontSize: 10),
                        ),
                        Text(
                          isSelected ? '已选择' : '点击选择',
                          style: TextStyle(
                            color:
                                isSelected ? Colors.green : Colors.white30,
                            fontSize: 9,
                          ),
                        ),
                        if (cards.isNotEmpty)
                          Text(
                            '${cards.length}张',
                            style:
                                const TextStyle(color: Colors.white38, fontSize: 9),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildPlayerHand(BattleState state, BattleProvider battle) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: state.playerHand.length,
        itemBuilder: (context, index) {
          final card = state.playerHand[index];
          final isSelected = battle.selectedCard?.id == card.id;
          final canPlay = card.stats.cost <= state.playerMana;

          return GestureDetector(
            onTap: () { HapticFeedback.selectionClick(); battle.selectCard(isSelected ? null : card); }
            onLongPress: () => _showCardPreview(context, card),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              child: Opacity(
                opacity: canPlay ? 1.0 : 0.5,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  transform: Matrix4.identity()
                    ..translate(0.0, isSelected ? -6.0 : 0.0),
                  child: CardWidget(
                    card: card,
                    isSelected: isSelected,
                    scale: 0.6,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomBar(BattleState state, BattleProvider battle) {
    final canFullPower = state.isPlayerTurn && battle.isBattleActive &&
        !battle.isFullPowerStrikeUsed &&
        state.playerMana >= 10 && state.playerHandCount >= 3;
    final isFullPowerActive = battle.isFullPowerStrikeActive;

    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.black26,
      child: Row(
        children: [
          // 全力一击按钮（SNAP加倍）
          if (!battle.isFullPowerStrikeUsed)
            Expanded(
              child: GestureDetector(
                onTap: canFullPower ? () { HapticFeedback.heavyImpact(); battle.activateFullPowerStrike(); } : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: canFullPower
                        ? const LinearGradient(
                            colors: [Color(0xFFFF8C00), Color(0xFFFFD700)],
                          )
                        : null,
                    color: canFullPower ? null : Colors.grey.withOpacity(0.3),
                    boxShadow: canFullPower
                        ? [
                            BoxShadow(
                              color: const Color(0xFFFFD700).withOpacity(0.5),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                    border: Border.all(
                      color: canFullPower
                          ? const Color(0xFFFFD700)
                          : Colors.grey.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isFullPowerActive ? '⚡全力一击⚡' : '⚡全力一击',
                        style: TextStyle(
                          color: canFullPower ? Colors.black : Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          shadows: canFullPower
                              ? [const Shadow(color: Color(0xFFFFD700), blurRadius: 8)]
                              : null,
                        ),
                      ),
                      if (canFullPower && !isFullPowerActive) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.bolt, color: Colors.black, size: 16),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          if (!battle.isFullPowerStrikeUsed) const SizedBox(width: 12),
          // 结束回合
          Expanded(
            child: ElevatedButton(
              onPressed:
                  state.isPlayerTurn && battle.isBattleActive
                      ? () { HapticFeedback.mediumImpact(); battle.endTurn(); }
                      : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('结束回合',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 12),
          // 打出手牌
          Expanded(
            child: ElevatedButton(
              onPressed: battle.canPlayCard ? () { HapticFeedback.mediumImpact(); battle.playCard(); } : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('打出手牌',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _showBattleResult(BuildContext context, BattleResult result) {
    if (context == null) return;

    // 记录胜负
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (result == BattleResult.playerWin) {
      userProvider.recordWin();
    } else {
      userProvider.recordLoss();
    }

    final isWin = result == BattleResult.playerWin;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _BattleResultDialog(result: result, onRestart: onRestart),
    );

    // 触发成就检查
    _checkBattleAchievements(result, context);

    // 记录到历史
    _recordMatch(result, context);
  }

  void _checkBattleAchievements(BattleResult result, BuildContext context) {
    try {
      final achievementManager =
          Provider.of<AchievementManager>(context, listen: false);
      final battleProvider =
          Provider.of<BattleProvider>(context, listen: false);

      // 首胜
      achievementManager.increment('first_win');
      // 第一场对战
      achievementManager.increment('first_battle');

      if (result == BattleResult.playerWin) {
        // 胜利次数
        achievementManager.increment('win_10');
        achievementManager.increment('win_50');
        achievementManager.increment('win_100');
        // 完美胜利（满血获胜）
        final state = battleProvider.state;
        if (state != null && state.playerHealth == 30) {
          achievementManager.increment('perfect_victory');
        }
      }
    } catch (_) {
      // AchievementManager not available - ignore
    }
  }

  void _recordMatch(BattleResult result, BuildContext context) {
    try {
      final userProvider =
          Provider.of<UserProvider>(context, listen: false);
      final battleProvider =
          Provider.of<BattleProvider>(context, listen: false);

      final state = battleProvider.state;
      userProvider.recordMatch(
        isWin: result == BattleResult.playerWin,
        playerHealth: state?.playerHealth ?? 0,
        enemyHealth: state?.enemyHealth ?? 0,
        turns: state?.turnCount ?? 0,
        cardsPlayed: state?.playerHand.length ?? 0,
      );
    } catch (_) {
      // Not available - ignore
    }
  }
}

class _BattleResultDialog extends StatefulWidget {
  final BattleResult result;
  final VoidCallback? onRestart;

  const _BattleResultDialog({required this.result, this.onRestart});

  @override
  State<_BattleResultDialog> createState() => _BattleResultDialogState();
}

class _BattleResultDialogState extends State<_BattleResultDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWin = widget.result == BattleResult.playerWin;
    final winColor = isWin ? Colors.green : Colors.red;
    final winEmoji = isWin ? '🏆' : '💀';

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  // 全屏渐变背景（胜利金色光芒/失败暗红阴沉）
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isWin
                        ? [
                            const Color(0xFF2D1B00),
                            const Color(0xFF1A1A2E),
                            const Color(0xFF0F0F1A),
                          ]
                        : [
                            const Color(0xFF1A0000),
                            const Color(0xFF1A1A2E),
                            const Color(0xFF0F0F1A),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: winColor.withOpacity(0.5), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: winColor.withOpacity(isWin ? 0.5 : 0.3),
                      blurRadius: 40,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    // 胜利：顶部金色内发光 | 失败：顶部暗红内发光
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.15, 1.0],
                      colors: isWin
                          ? [
                              const Color(0xFFFFD700).withAlpha(80),
                              Colors.transparent,
                              Colors.transparent,
                            ]
                          : [
                              const Color(0xFF8B0000).withAlpha(60),
                              Colors.transparent,
                              Colors.transparent,
                            ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 大表情
                    Text(
                      winEmoji,
                      style: const TextStyle(fontSize: 56),
                    ),
                    const SizedBox(height: 12),
                    // 标题
                    Text(
                      isWin ? '🎉 胜利!' : '💀 失败',
                      style: TextStyle(
                        color: winColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isWin ? '恭喜你获得了胜利!' : '再接再厉，下次一定!',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Consumer<UserProvider>(
                      builder: (ctx, user, _) => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _StatChip(
                            icon: Icons.emoji_events,
                            iconColor: Colors.amber,
                            label: '胜率',
                            value: '${user.winRate}%',
                          ),
                          const SizedBox(width: 16),
                          _StatChip(
                            icon: Icons.check_circle,
                            iconColor: Colors.green,
                            label: '胜场',
                            value: '${user.totalWins}',
                          ),
                          const SizedBox(width: 16),
                          _StatChip(
                            icon: Icons.cancel,
                            iconColor: Colors.red,
                            label: '负场',
                            value: '${user.totalLosses}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              // 关闭结算弹窗，返回主页
                              Navigator.pop(context); // 结算弹窗
                              Navigator.pop(context); // 对战界面
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white54,
                              side: const BorderSide(color: Colors.white24),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('返回'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              onRestart?.call();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: winColor.withOpacity(0.8),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('再战一局',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _StatChip({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// 敌方意图徽章
// ════════════════════════════════════════════════════════════════════════════

class _EnemyIntentBadge extends StatelessWidget {
  final IconData icon;
  final String description;

  const _EnemyIntentBadge({required this.icon, required this.description});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '敌方意图: $description',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.red, size: 14),
            const SizedBox(width: 3),
            Text(
              description,
              style: const TextStyle(color: Colors.red, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// 战斗日志面板
// ════════════════════════════════════════════════════════════════════════════

class _CombatLogPanel extends StatelessWidget {
  final List<String> logs;

  const _CombatLogPanel({required this.logs});

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 80,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: ListView.builder(
        reverse: true,
        itemCount: logs.length,
        itemBuilder: (context, i) {
          final reversedIndex = logs.length - 1 - i;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Text(
              logs[reversedIndex],
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 10,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// 卡牌长按预览弹窗
// ════════════════════════════════════════════════════════════════════════════

void _showCardPreview(BuildContext context, GameCard card) {
  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (ctx) => GestureDetector(
      onTap: () => Navigator.pop(ctx),
      child: Center(
        child: CardWidget(
          card: card,
          scale: 1.0,
        ),
      ),
    ),
  );
}
