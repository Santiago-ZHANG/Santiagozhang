import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/battle_system.dart';
import '../core/story_manager.dart';
import '../services/user_service.dart';
import '../models/card.dart';
import '../models/story.dart';
import '../providers/card_collection.dart';

/// 对话条目（说话者 + 内容）
class _DialogueEntry {
  final String speaker;
  final String text;
  const _DialogueEntry({required this.speaker, required this.text});
}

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
  String _currentSpeaker = '';
  String _displayedText = ''; // 打字机当前显示的文本
  int _currentDialogueIndex = 0;
  List<String> _dialogueLines = [];
  bool _isTyping = false;
  int _typewriterCharIndex = 0;

  // 打字机速度（ms/字符）
  static const int _typewriterSpeedMs = 50; // 50ms 每字 — 参考游戏王/炉石舒适节奏

  // 战斗日志显示
  bool _showBattleLog = false;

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

    // 解析故事文本为对话框列表（支持说话者解析）
    final entries = _parseDialogue(widget.stage.storyText);
    _battleStarted = true;
    if (entries.isNotEmpty) {
      _startDialogue(entries);
    }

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

  /// 解析对话文本，提取说话者和内容
  /// 格式支持："刘备：今日我们必须出击！" → speaker='刘备', text='今日我们必须出击！'
  List<_DialogueEntry> _parseDialogue(String text) {
    final entries = <_DialogueEntry>[];
    final lines = text.trim().split('\n\n').map((p) => p.trim()).where((p) => p.isNotEmpty);
    for (final line in lines) {
      final colonIdx = line.indexOf('：');
      if (colonIdx > 0 && colonIdx < 10) {
        final speaker = line.substring(0, colonIdx);
        final content = line.substring(colonIdx + 1);
        entries.add(_DialogueEntry(speaker: speaker, text: content));
      } else {
        entries.add(_DialogueEntry(speaker: '旁白', text: line));
      }
    }
    return entries;
  }

  List<_DialogueEntry> _dialogueEntries = [];

  void _startDialogue(List<_DialogueEntry> entries) {
    if (entries.isEmpty) return;
    _dialogueEntries = entries;
    _currentDialogueIndex = 0;
    _showDialogue(0);
  }

  void _showDialogue(int index) {
    if (index >= _dialogueEntries.length) {
      // 所有对话框显示完毕，隐藏对话框
      setState(() {
        _message = '';
        _currentSpeaker = '';
        _displayedText = '';
      });
      return;
    }
    final entry = _dialogueEntries[index];
    setState(() {
      _currentSpeaker = entry.speaker;
      _message = entry.text;
      _displayedText = '';
      _typewriterCharIndex = 0;
      _isTyping = true;
    });
    _runTypewriter();
  }

  void _runTypewriter() async {
    while (_isTyping && _typewriterCharIndex < _message.length) {
      await Future.delayed(const Duration(milliseconds: _typewriterSpeedMs));
      if (!mounted || !_isTyping) return;
      setState(() {
        _typewriterCharIndex++;
        _displayedText = _message.substring(0, _typewriterCharIndex);
      });
    }
    if (mounted) {
      setState(() {
        _isTyping = false;
        _displayedText = _message;
      });
    }
  }

  void _skipTypewriter() {
    if (!_isTyping) return;
    setState(() {
      _isTyping = false;
      _displayedText = _message;
      _typewriterCharIndex = _message.length;
    });
  }

  void _nextDialogue() {
    if (_isTyping) {
      // 打字中：跳过打字，直接显示完整
      _skipTypewriter();
      return;
    }
    if (_currentDialogueIndex < _dialogueEntries.length - 1) {
      _showDialogue(_currentDialogueIndex + 1);
    } else {
      // 所有对话框显示完毕
      _showDialogue(_dialogueEntries.length);
    }
  }

  Color _speakerColor(String speaker) {
    // 根据说话者返回对应颜色
    final colors = {
      '刘备': const Color(0xFF4CAF50),
      '关羽': const Color(0xFF8BC34A),
      '张飞': const Color(0xFFFF5722),
      '曹操': const Color(0xFF9C27B0),
      '周瑜': const Color(0xFFE91E63),
      '诸葛亮': const Color(0xFF03A9F4),
      '貂蝉': const Color(0xFFF48FB1),
      '吕布': const Color(0xFFFF9800),
      '赵云': const Color(0xFF00BCD4),
      '旁白': const Color(0xFF9E9E9E),
    };
    return colors[speaker] ?? const Color(0xFFFFFFFF);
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
        await userService.addCardCredits(rewards.cardCredits);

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
                '敌方 x${_battle.getState().enemyHandCount} 手牌',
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
          const SizedBox(width: 8),
          // 战斗日志按钮
          IconButton(
            onPressed: () => setState(() => _showBattleLog = !_showBattleLog),
            icon: Icon(
              Icons.history,
              color: _showBattleLog ? Colors.amber : Colors.white54,
            ),
            tooltip: '战斗日志',
          ),
        ],
      ),
    );
  }

  Widget _buildHandArea() {
    // 战斗日志面板（可折叠）
    if (_showBattleLog) {
      final logEntries = _battle.getState().battleLog;
      return Column(
        children: [
          // 日志标题栏
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: const Color(0xFF1A1A2E),
            child: Row(
              children: [
                const Icon(Icons.history, color: Colors.amber, size: 16),
                const SizedBox(width: 6),
                const Text('战斗日志', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _showBattleLog = false),
                  child: const Icon(Icons.close, color: Colors.white54, size: 16),
                ),
              ],
            ),
          ),
          // 日志内容
          Container(
            height: 120,
            color: const Color(0xFF0D0D1A),
            child: logEntries.isEmpty
                ? const Center(child: Text('暂无战斗记录', style: TextStyle(color: Colors.white38, fontSize: 11)))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    reverse: true, // 最新在底部
                    itemCount: logEntries.length,
                    itemBuilder: (context, i) {
                      final entry = logEntries[logEntries.length - 1 - i];
                      final isAttack = entry.contains('攻击');
                      final isDeploy = entry.contains('部署');
                      final isDeath = entry.contains('阵亡');
                      final isHeal = entry.contains('恢复') || entry.contains('治疗');
                      Color iconColor = Colors.white70;
                      if (isAttack) iconColor = const Color(0xFFFF5722);
                      if (isDeploy) iconColor = const Color(0xFF6C63FF);
                      if (isDeath) iconColor = Colors.grey;
                      if (isHeal) iconColor = const Color(0xFF4CAF50);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.circle, size: 6, color: iconColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                entry,
                                style: TextStyle(color: iconColor, fontSize: 10, height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          // 下方：手牌或对话框
          Expanded(child: _buildHandContent()),
        ],
      );
    }
    return _buildHandContent();
  }

  Widget _buildHandContent() {
    if (_message.isNotEmpty) {
      // 显示对话框（打字机效果 + 说话者颜色）
      return GestureDetector(
        onTap: _nextDialogue,
        child: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF252545),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.amber.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 说话者名字 + 立绘头像
              if (_currentSpeaker.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      // 角色立绘头像（优先显示PNG，回退为彩色圆圈）
                      _CharacterPortrait(speaker: _currentSpeaker, color: _speakerColor(_currentSpeaker)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _speakerColor(_currentSpeaker).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: _speakerColor(_currentSpeaker).withOpacity(0.5),
                                ),
                              ),
                              child: Text(
                                _currentSpeaker,
                                style: TextStyle(
                                  color: _speakerColor(_currentSpeaker),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (_isTyping)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: _TypingIndicator(),
                              )
                            else if (_currentDialogueIndex < _dialogueEntries.length - 1)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: const Icon(Icons.arrow_forward_ios, color: Colors.amber, size: 14),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              // 对话内容（打字机效果）
              Text(
                _isTyping ? _displayedText : _message,
                style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
              // 点击提示
              if (!_isTyping && _currentDialogueIndex < _dialogueEntries.length - 1)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '点击继续',
                    style: TextStyle(
                      color: Colors.amber.withOpacity(0.5),
                      fontSize: 10,
                    ),
                  ),
                ),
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

/// 打字指示器（闪烁光标）
class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return Container(
          width: 6,
          height: 14,
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(_animation.value),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      },
    );
  }
}

/// 角色立绘头像组件
/// 优先显示PNG立绘，不存在时显示彩色圆圈+名字首字
class _CharacterPortrait extends StatelessWidget {
  final String speaker;
  final Color color;

  const _CharacterPortrait({required this.speaker, required this.color});

  /// 从说话者名字映射到角色ID（用于加载PNG立绘）
  String get _characterId {
    final idMap = {
      '刘备': 'liubei', '关羽': 'guanyu', '张飞': 'zhangfei',
      '曹操': 'caocao', '周瑜': 'zhouyu', '诸葛亮': 'zhugeliang',
      '貂蝉': 'diaochan', '吕布': 'lvbu', '赵云': 'zhaoyun',
      '小乔': 'xiaoqiao', '黄忠': 'huangzhong', '马超': 'machao',
      '魏延': 'weiyan', '甘宁': 'ganning', '太史慈': 'taishici',
      '宋江': 'songjiang', '李逵': 'likui', '吴用': 'wuyong',
      '林冲': 'linchong', '武松': 'wusong',
      '秦始皇': 'qinshihuang', '武则天': 'wuzetian', '李世民': 'lishimin',
      '旁白': 'narrator', '系统': 'system',
    };
    return idMap[speaker] ?? speaker.toLowerCase().replaceAll(' ', '_');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80, // 48→80 游戏王DL立绘比例
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, spreadRadius: 2),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.asset(
          'assets/story/characters/$_characterId.png',
          fit: BoxFit.cover,
          // PNG不存在时显示彩色首字
          errorBuilder: (_, __, ___) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withOpacity(0.3),
                    color.withOpacity(0.15),
                  ],
                ),
              ),
              child: Center(
                child: Text(
                  speaker.isNotEmpty ? speaker[0] : '?',
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 战斗结果弹窗（支持胜利/失败视觉特效）
class _ResultDialog extends StatefulWidget {
  final bool isVictory;
  final dynamic stage;
  final VoidCallback onCollect;
  const _ResultDialog({required this.isVictory, required this.stage, required this.onCollect});
  @override
  State<_ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends State<_ResultDialog>
    with TickerProviderStateMixin {
  late AnimationController _scaleCtrl;
  late AnimationController _particleCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _particleCtrl = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat();
    _scaleAnim = CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut);
    _glowAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeInOut),
    );
    _scaleCtrl.forward();
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVic = widget.isVictory;
    final bgColor = isVic ? const Color(0xFF1A1500) : const Color(0xFF1A0A0A);
    final accentColor = isVic ? const Color(0xFFFFD700) : const Color(0xFF78909C);
    final titleColor = isVic ? Colors.amber : Colors.grey;
    final icon = isVic ? Icons.emoji_events : Icons.sentiment_dissatisfied;

    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnim, _glowAnim, _particleCtrl]),
      builder: (_, __) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () {},
                child: Container(color: Colors.black.withOpacity(0.7 * _glowAnim.value)),
              ),
            ),
            if (isVic)
              ...List.generate(12, (i) {
                final angle = (i / 12) * 3.14159 * 2 + _particleCtrl.value * 3.14159 * 2;
                final radius = 120 + sin(_particleCtrl.value * 3.14159 * 4 + i) * 30;
                return Positioned(
                  left: MediaQuery.of(context).size.width / 2 + cos(angle) * radius - 6,
                  top: MediaQuery.of(context).size.height / 2 - 60 + sin(angle) * radius - 6,
                  child: Opacity(
                    opacity: (1 - _particleCtrl.value).clamp(0.0, 1.0),
                    child: const Icon(Icons.star, color: Colors.amber, size: 12),
                  ),
                );
              }),
            Center(
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.85,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: accentColor.withOpacity(_glowAnim.value), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.3 * _glowAnim.value),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: titleColor, size: 72),
                      const SizedBox(height: 12),
                      Text(
                        isVic ? '胜利！' : '失败',
                        style: TextStyle(
                          color: titleColor, fontSize: 32,
                          fontWeight: FontWeight.bold, letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isVic ? '恭喜通关！' : '下次一定',
                        style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
                      ),
                      const SizedBox(height: 20),
                      if (isVic) ...[
                        const Text('获得奖励', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        const SizedBox(height: 10),
                        _RewardRow2(icon: Icons.monetization_on, text: '${widget.stage.rewards.coins} 金币', color: Colors.amber),
                        _RewardRow2(icon: Icons.star, text: '${widget.stage.rewards.exp} 经验', color: Colors.blue),
                        if (widget.stage.rewards.cardCredits > 0)
                          _RewardRow2(icon: Icons.style, text: '${widget.stage.rewards.cardCredits} 制作次数', color: Colors.green),
                        if (widget.stage.rewards.guaranteedRarity != null)
                          _RewardRow2(icon: Icons.auto_awesome, text: '保底 ${widget.stage.rewards.guaranteedRarity!.first.name.toUpperCase()}', color: Colors.purple),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: widget.onCollect,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor.withOpacity(0.2),
                            side: BorderSide(color: accentColor.withOpacity(0.5)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            isVic ? '领取奖励' : '返回',
                            style: TextStyle(color: titleColor, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RewardRow2 extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _RewardRow2({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: color, fontSize: 14)),
        ],
      ),
    );
  }
}

