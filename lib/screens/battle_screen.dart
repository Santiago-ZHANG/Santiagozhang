import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flame/game.dart';
import '../core/battle_system.dart';
import '../models/card.dart';
import '../providers/battle_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/card_widget.dart';
import '../game/battle_game.dart';

/// 对战屏幕
class BattleScreen extends StatelessWidget {
  final List<GameCard> playerDeck;

  const BattleScreen({super.key, required this.playerDeck});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = BattleProvider();
        provider.startBattle(playerDeck);
        return provider;
      },
      child: const _BattleScreenContent(),
    );
  }
}

class _BattleScreenContent extends StatelessWidget {
  const _BattleScreenContent();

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
                  // 顶层: Flutter UI 层
                  Column(
                    children: [
                      _buildTopBar(state),
                      const SizedBox(height: 8),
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

  Widget _buildTopBar(BattleState state) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.black26,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '回合 ${state.turnCount}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          Row(
            children: [
              const Icon(Icons.smart_toy, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Text(
                '❤️ ${state.enemyHealth}',
                style:
                    const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                '❤️ ${state.playerHealth}',
                style: const TextStyle(
                    color: Colors.green, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.person, color: Colors.green, size: 20),
            ],
          ),
        ],
      ),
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
                  return Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          i < state.playerMana ? Colors.blue : Colors.grey[800],
                      border: Border.all(color: Colors.blue.withOpacity(0.5)),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: state.isPlayerTurn ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              state.isPlayerTurn ? '你的回合' : '敌方回合',
              style:
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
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
                  onTap: () => battle.selectLane(isSelected ? null : lane),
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

          return GestureDetector(
            onTap: () => battle.selectCard(isSelected ? null : card),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              child: Opacity(
                opacity: card.stats.cost <= state.playerMana ? 1.0 : 0.5,
                child: CardWidget(
                  card: card,
                  isSelected: isSelected,
                  scale: 0.6,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomBar(BattleState state, BattleProvider battle) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.black26,
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed:
                  state.isPlayerTurn && battle.isBattleActive
                      ? () => battle.endTurn()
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
          Expanded(
            child: ElevatedButton(
              onPressed: battle.canPlayCard ? () => battle.playCard() : null,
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

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: Text(
          result == BattleResult.playerWin ? '🎉 胜利!' : '💀 失败',
          style: TextStyle(
            color: result == BattleResult.playerWin ? Colors.green : Colors.red,
            fontSize: 24,
          ),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              result == BattleResult.playerWin
                  ? '恭喜你获得了胜利!'
                  : '再接再厉!',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Consumer<UserProvider>(
              builder: (ctx, user, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    '胜率 ${user.winRate}%',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${user.totalWins}胜 ${user.totalLosses}负',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('返回', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
