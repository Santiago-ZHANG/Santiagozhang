import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/battle_system.dart';
import '../core/story_manager.dart';
import '../core/user_service.dart';
import '../models/card.dart';
import '../models/story.dart';
import '../providers/card_collection.dart';

/// 关卡战斗界面
class StageBattleScreen extends StatefulWidget {
  final StoryStage stage;

  const StageBattleScreen({super.key, required this.stage});

  @override
  State<StageBattleScreen> createState() => _StageBattleScreenState();
}

class _StageBattleScreenState extends State<StageBattleScreen> {
  late BattleSystem _battle;
  bool _battleStarted = false;
  bool _battleEnded = false;
  bool _playerWon = false;
  String _message = '';
  int _currentDialogueIndex = 0;
  List<String> _dialogueLines = [];

  // 玩家手牌显示相关
  final List<GameCard> _playerHand = [];
  int? _selectedCardIndex;

  @override
  void initState() {
    super.initState();
    _initBattle();
  }

  void _initBattle() {
    final collection = context.read<CardCollection>();
    final userService = context.read<UserService>();

    // 构建玩家牌组（根据玩家等级和已解锁卡组）
    final playerCards = collection.getPlayerDeck(
      maxCards: userService.maxCards,
      unlockedDecks: userService.unlockedDecks,
    );

    if (playerCards.isEmpty) {
      setState(() => _message = '没有足够的卡牌组成牌组！');
      return;
    }

    // 将关卡敌人转换为GameCard
    final enemyCards = widget.stage.enemies.map((enemy) => _createEnemyCard(enemy)).toList();

    _battle = BattleSystem();
    _battle.initBattleWithEnemy(playerCards, enemyCards, enemyHealth: 30);

    // 解析故事文本为对话框列表
    _dialogueLines = _parseDialogue(widget.stage.storyText);
    _message = _dialogueLines.first;
    _battleStarted = true;

    setState(() {});
  }

  /// 将StageEnemy转换为GameCard
  GameCard _createEnemyCard(StageEnemy enemy) {
    return GameCard(
      id: 'enemy_${enemy.name.hashCode}_${DateTime.now().millisecondsSinceEpoch}',
      name: enemy.name,
      type: enemy.cardType,
      rarity: enemy.rarity,
      stats: CardStats(
        cost: enemy.cost,
        hp: enemy.hp,
        attack: enemy.attack,
        defense: enemy.defense,
        speed: enemy.speed,
        effect: 0,
      ),
      keywords: enemy.keywords.map((k) => CardKeyword(
        name: k,
        description: k,
        points: 10,
      )).toList(),
      skills: enemy.bossSkill.isNotEmpty ? [
        CardSkill(
          id: 'boss_${enemy.name.hashCode}',
          name: enemy.bossSkill.split('：').first,
          description: enemy.bossSkill,
          cost: 40,
          effect: _getSkillEffect(enemy.bossSkill),
        ),
      ] : [],
      imageUrl: '',
      createdAt: DateTime.now(),
      isCustom: false,
    );
  }

  String _getSkillEffect(String skillDesc) {
    final desc = skillDesc.toLowerCase();
    if (desc.contains('攻击') || desc.contains('伤害') || desc.contains('打击')) return 'damage';
    if (desc.contains('治疗') || desc.contains('恢复')) return 'heal';
    if (desc.contains('护盾')) return 'shield';
    if (desc.contains('全体')) return 'aoe_damage';
    if (desc.contains('跳过')) return 'skip_turn';
    if (desc.contains('无视')) return 'true_damage';
    if (desc.contains('抽卡')) return 'draw';
    if (desc.contains('复活') || desc.contains('复苏')) return 'revive';
    if (desc.contains('破坏')) return 'destroy';
    if (desc.contains('除外')) return 'banish';
    if (desc.contains('无效')) return 'negate';
    if (desc.contains('封印')) return 'seal';
    if (desc.contains('强化') || desc.contains('攻击+')) return 'buff_atk';
    if (desc.contains('防御+')) return 'buff_def';
    return 'damage';
  }

  List<String> _parseDialogue(String text) {
    // 按段落分割，每段作为一个对话框
    return text.trim().split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
  }

  void _nextDialogue() {
    if (_currentDialogueIndex < _dialogueLines.length - 1) {
      setState(() {
        _currentDialogueIndex++;
        _message = _dialogueLines[_currentDialogueIndex];
      });
    } else {
      // 所有对话框显示完毕，隐藏对话框
      setState(() {
        _message = '';
      });
    }
  }

  void _playCard(GameCard card, int lane) {
    if (_battleEnded) return;

    // 检查是否是咒术卡（直接生效）
    if (card.type == CardType.spell) {
      _battle.playCard(card, lane, isPlayer: true);
      _playerHand.remove(card);
      _checkBattleEnd();
      setState(() {});
      return;
    }

    // 单位卡
    final success = _battle.playCard(card, lane, isPlayer: true);
    if (success) {
      _playerHand.remove(card);
      _checkBattleEnd();
    }
    setState(() {});
  }

  void _endTurn() {
    if (_battleEnded) return;

    _battle.endTurn();
    _checkBattleEnd();
    setState(() {});
  }

  void _checkBattleEnd() {
    final result = _battle.checkWinner();
    if (result != null) {
      setState(() {
        _battleEnded = true;
        _playerWon = result == BattleResult.playerWin;
      });

      if (_playerWon) {
        _onVictory();
      }
    }
  }

  Future<void> _onVictory() async {
    // 延迟一下显示胜利界面
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    // 显示胜利对话框
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.amber, size: 32),
            SizedBox(width: 12),
            Text('胜利！', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '恭喜通关！',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 16),
            Text(
              '获得奖励：',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
            const SizedBox(height: 8),
            _buildRewardRow(Icons.monetization_on, '${widget.stage.rewards.coins} 金币', Colors.amber),
            _buildRewardRow(Icons.star, '${widget.stage.rewards.exp} 经验', Colors.blue),
            if (widget.stage.rewards.cardCredits > 0)
              _buildRewardRow(Icons.style, '${widget.stage.rewards.cardCredits} 制作次数', Colors.green),
            if (widget.stage.rewards.guaranteedRarity != null)
              _buildRewardRow(Icons.auto_awesome, '保底 ${widget.stage.rewards.guaranteedRarity!.first.name.toUpperCase()}', Colors.purple),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _saveProgress();
              if (mounted) Navigator.pop(context);
            },
            child: const Text('领取奖励', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardRow(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  Future<void> _saveProgress() async {
    if (_playerWon) {
      final storyManager = context.read<StoryManager>();
      final rewards = await storyManager.clearStage(widget.stage.id);

      if (rewards != null && mounted) {
        final userService = context.read<UserService>();
        userService.addExp(rewards.exp);
        userService.addCoins(rewards.coins);

        final collection = context.read<CardCollection>();
        await collection.addCardCredits(rewards.cardCredits);

        // 如果有保底稀有度，生成对应卡牌
        if (rewards.guaranteedRarity != null && rewards.guaranteedRarity!.isNotEmpty) {
          // 简单处理：弹窗提示可去商店购买
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('获得保底卡牌权限：可在商店购买${rewards.guaranteedRarity!.first.name.toUpperCase()}稀有度卡牌'),
                backgroundColor: Colors.purple,
              ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Column(
          children: [
            // 顶部状态栏
            _buildTopBar(),

            // 敌方区域
            _buildEnemyArea(),

            // 战场区域
            Expanded(child: _buildBattlefield()),

            // 玩家信息
            _buildPlayerInfo(),

            // 手牌区域
            _buildHandArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF1A1A2E),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  widget.stage.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '第${widget.stage.stageNumber}关',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // 回合数
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '回合 ${_battle.turnCount}',
              style: const TextStyle(color: Colors.amber, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnemyArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1A0A0A),
      child: Column(
        children: [
          // 敌方BOSS信息（关卡敌人）
          if (widget.stage.enemies.isNotEmpty) ...[
            _buildEnemyInfo(widget.stage.enemies.first),
            const SizedBox(height: 8),
          ],
          // 敌方生命值
          Row(
            children: [
              const Icon(Icons.favorite, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _battle.enemyHealth / 30,
                    backgroundColor: Colors.grey.shade800,
                    valueColor: const AlwaysStoppedAnimation(Colors.red),
                    minHeight: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_battle.enemyHealth}/30',
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // 敌方信息
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '敌方 x${_battle.enemyHandCount} 手牌',
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
              ),
              if (widget.stage.enemies.length > 1)
                Text(
                  '+${widget.stage.enemies.length - 1} 精英',
                  style: TextStyle(color: Colors.amber.withOpacity(0.7), fontSize: 11),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnemyInfo(StageEnemy enemy) {
    final rarityColor = _getRarityColor(enemy.rarity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [rarityColor.withOpacity(0.3), Colors.transparent],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: rarityColor.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: rarityColor.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getEnemyIcon(enemy.difficulty),
              color: rarityColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enemy.name,
                  style: TextStyle(
                    color: rarityColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  enemy.title,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (enemy.bossSkill.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.3),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome, color: Colors.purple, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    'BOSS技',
                    style: const TextStyle(color: Colors.purple, fontSize: 10),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Color _getRarityColor(CardRarity rarity) {
    switch (rarity) {
      case CardRarity.ur: return Colors.purple;
      case CardRarity.ssr: return Colors.orange;
      case CardRarity.sr: return Colors.blue;
      case CardRarity.r: return Colors.green;
      case CardRarity.n: return Colors.grey;
    }
  }

  IconData _getEnemyIcon(String difficulty) {
    switch (difficulty) {
      case 'boss': return Icons.whatshot;
      case 'hard': return Icons.warning;
      case 'normal': return Icons.person;
      default: return Icons.pest_control;
    }
  }

  Widget _buildBattlefield() {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          // 敌方场地
          Expanded(
            child: Row(
              children: List.generate(3, (lane) {
                final cards = _battle.enemyField[lane];
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: _battle.enemyLanes[lane]
                          ? Colors.red.withOpacity(0.2)
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _battle.enemyLanes[lane]
                            ? Colors.red.withOpacity(0.5)
                            : Colors.white.withOpacity(0.1),
                      ),
                    ),
                    child: Center(
                      child: cards.isEmpty
                          ? Text(
                              'L${lane + 1}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: cards.map((c) {
                                if (c == null) return const SizedBox();
                                return Text(
                                  '${c.card.name}\nHP:${c.currentHp}',
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 10,
                                  ),
                                  textAlign: TextAlign.center,
                                );
                              }).toList(),
                            ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // 中间分隔
          Container(
            height: 2,
            color: Colors.white.withOpacity(0.2),
            margin: const EdgeInsets.symmetric(vertical: 8),
          ),

          // 玩家场地
          Expanded(
            child: Row(
              children: List.generate(3, (lane) {
                final cards = _battle.playerField[lane];
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (_selectedCardIndex != null && _playerHand.isNotEmpty) {
                        _playCard(_playerHand[_selectedCardIndex!], lane);
                        setState(() => _selectedCardIndex = null);
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: _battle.playerLanes[lane]
                            ? Colors.blue.withOpacity(0.2)
                            : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _battle.playerLanes[lane]
                              ? Colors.blue.withOpacity(0.5)
                              : Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: Center(
                        child: cards.isEmpty
                            ? Text(
                                'L${lane + 1}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.2),
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: cards.map((c) {
                                  if (c == null) return const SizedBox();
                                  return Text(
                                    '${c.card.name}\nHP:${c.currentHp}',
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      fontSize: 10,
                                    ),
                                    textAlign: TextAlign.center,
                                  );
                                }).toList(),
                              ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF1A1A2E),
      child: Row(
        children: [
          // 玩家生命值
          const Icon(Icons.favorite, color: Colors.blue, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _battle.playerHealth / 30,
                backgroundColor: Colors.grey.shade800,
                valueColor: const AlwaysStoppedAnimation(Colors.blue),
                minHeight: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_battle.playerHealth}/30',
            style: const TextStyle(color: Colors.blue, fontSize: 12),
          ),

          const SizedBox(width: 16),

          // 法力值
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.cyan, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${_battle.playerMana}',
                  style: const TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          const Spacer(),

          // 结束回合按钮
          ElevatedButton(
            onPressed: _battle.isPlayerTurn && !_battleEnded ? _endTurn : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              disabledBackgroundColor: Colors.grey,
            ),
            child: const Text('结束回合', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _buildHandArea() {
    if (_message.isNotEmpty) {
      // 显示对话框
      return GestureDetector(
        onTap: _nextDialogue,
        child: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF252545),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _message,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_currentDialogueIndex < _dialogueLines.length - 1)
                const Icon(Icons.arrow_forward_ios, color: Colors.amber, size: 16),
            ],
          ),
        ),
      );
    }

    // 显示手牌
    return Container(
      height: 100,
      color: const Color(0xFF151525),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        itemCount: _battle.playerHand.length,
        itemBuilder: (context, index) {
          final card = _battle.playerHand[index];
          final canPlay = card.stats.cost <= _battle.playerMana;
          final isSelected = _selectedCardIndex == index;

          return GestureDetector(
            onTap: canPlay && !_battleEnded
                ? () => setState(() {
                      _selectedCardIndex = isSelected ? null : index;
                    })
                : null,
            child: Container(
              width: 70,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.amber.withOpacity(0.3)
                    : canPlay
                        ? const Color(0xFF252545)
                        : Colors.grey.shade900,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? Colors.amber
                      : canPlay
                          ? _getCardTypeColor(card.type)
                          : Colors.grey,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${card.stats.cost}',
                    style: TextStyle(
                      color: canPlay ? Colors.amber : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    card.name,
                    style: TextStyle(
                      color: canPlay ? Colors.white : Colors.grey,
                      fontSize: 10,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getCardTypeColor(CardType type) {
    switch (type) {
      case CardType.unit: return Colors.blue;
      case CardType.spell: return Colors.purple;
      case CardType.equip: return Colors.orange;
      case CardType.env: return Colors.green;
      case CardType.ritual: return Colors.cyan;
      case CardType.counter: return Colors.red;
      case CardType.continuous: return Colors.teal;
    }
  }
}
