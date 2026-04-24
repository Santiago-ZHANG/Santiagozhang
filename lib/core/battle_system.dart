import 'dart:math';
import '../models/card.dart';
import 'enemy_ai.dart';

/// 获取卡牌元素
String _getCardElement(GameCard card) {
  final name = card.name;
  if (name.contains('火') || name.contains('焰') || name.contains('凤')) return 'fire';
  if (name.contains('水') || name.contains('龙')) return 'water';
  if (name.contains('木') || name.contains('林') || name.contains('竹')) return 'wood';
  if (name.contains('土') || name.contains('岩') || name.contains('石')) return 'earth';
  if (name.contains('雷') || name.contains('电')) return 'thunder';
  if (name.contains('光') || name.contains('圣') || name.contains('天使')) return 'light';
  if (name.contains('暗') || name.contains('冥') || name.contains('妖') || name.contains('邪')) return 'dark';
  return 'dark';
}

/// 元素克制倍率
double _getElementMultiplier(String attacker, String defender) {
  final adv = {
    'fire': {'wood': 1.5, 'water': 0.67},
    'water': {'fire': 1.5, 'earth': 0.67, 'thunder': 0.67},
    'wood': {'earth': 1.5, 'fire': 0.67},
    'earth': {'thunder': 1.5, 'wood': 0.67},
    'thunder': {'water': 1.5, 'fire': 1.3, 'earth': 0.67},
    'light': {'dark': 1.5},
    'dark': {'light': 1.5},
  };
  return (adv[attacker]?[defender] ?? 1.0);
}

/// 站位位置枚举（前排/中排/后排）
enum CardPosition { front, middle, back }

/// 战场卡牌包装类 - 包含运行时状态+位置
class BattleCard {
  final GameCard card;
  int currentHp;
  bool hasAttacked = false;
  bool canAttack = true;
  int buffAttack = 0;
  int buffDefense = 0;
  int buffHp = 0;
  CardPosition position = CardPosition.middle; // 默认中排

  BattleCard(this.card) : currentHp = card.stats.hp;

  bool hasKeyword(String keyword) =>
      card.keywords.any((k) => k.name == keyword);

  /// 实际攻击力（含站位加成）
  int get actualAttack {
    int base = card.stats.attack + buffAttack;
    if (position == CardPosition.front) {
      base = (base * 1.2).round(); // 前排+20%攻击
    } else if (position == CardPosition.back) {
      base -= 10; // 后排-10攻击
    }
    return base.clamp(0, 9999);
  }

  int get actualDefense => card.stats.defense + buffDefense;
  int get actualHp => currentHp + buffHp;
  bool get isAlive => currentHp > 0;

  /// 前排优先被攻击（由战场逻辑使用）
  bool get isFrontRow => position == CardPosition.front;
  
  /// 后排无法被直接攻击
  bool get isBackRow => position == CardPosition.back;

  void onNewTurn() {
    hasAttacked = false;
    canAttack = true;
  }
}

/// 战斗动画事件
class BattleEvent {
  final String type; // 'attack', 'deploy', 'damage', 'death', 'victory'
  final String? attackerId;
  final String? targetId;
  final int? attackerLane;
  final int? targetLane;
  final int? attackerSlot;
  final int? targetSlot;
  final int damage;
  final bool isPlayerAttacking;
  final Map<String, dynamic> extra;

  BattleEvent({
    required this.type,
    this.attackerId,
    this.targetId,
    this.attackerLane,
    this.targetLane,
    this.attackerSlot,
    this.targetSlot,
    this.damage = 0,
    this.isPlayerAttacking = true,
    this.extra = const {},
  });
}

/// 对战系统核心逻辑
class BattleSystem {
  static const int laneCount = 3;
  static const int maxMana = 10;

  final List<List<BattleCard?>> playerField;
  final List<List<BattleCard?>> enemyField;

  int playerHealth = 30;
  int enemyHealth = 30;
  int playerMana = 1;
  int enemyMana = 1;
  int playerShield = 0;
  int enemyShield = 0;
  int turnCount = 1;

  /// ═══════════════════════════════════════════════════════════════════════
  /// 全力一击机制（SNAP加倍适配）
  /// 触发条件：满法力（10点）+ 手中≥3张牌 + 本回合未使用
  /// 效果：本回合所有单位攻击+50%，获胜奖励×2，失败惩罚×1.5
  /// ═══════════════════════════════════════════════════════════════════════
  bool fullPowerStrikeActive = false;   // 当前回合是否激活
  bool fullPowerStrikeUsed = false;     // 本场战斗是否已使用
  bool fullPowerStrikeTriggeredVictory = false; // 全力一击激活下获胜

  /// 全力一击加成倍率
  static const double fullPowerStrikeAttackMultiplier = 1.5; // 攻击+50%
  static const double fullPowerStrikeVictoryMultiplier = 2.0; // 胜利×2
  static const double fullPowerStrikeDefeatMultiplier = 1.5; // 失败×1.5

  /// 激活全力一击
  /// 返回：是否成功激活（失败原因：法力不足/手牌不足/已使用）
  bool activateFullPowerStrike({required int currentMana, required int handSize}) {
    if (fullPowerStrikeUsed) return false;
    if (currentMana < maxMana) return false;
    if (handSize < 3) return false;

    fullPowerStrikeActive = true;
    fullPowerStrikeUsed = true;
    _log('⚡⚡⚡ 全力一击激活！本回合全体攻击+50%！ ⚡⚡⚡');

    // 触发全力一击视觉事件（供 Flame 层渲染金色闪电边框）
    eventQueue.add(BattleEvent(
      type: 'fullPowerStrike',
      isPlayerAttacking: true,
    ));
    return true;
  }

  /// 获取全力一击的攻击加成（用于动画显示）
  double get fullPowerAttackBonus =>
      fullPowerStrikeActive ? fullPowerStrikeAttackMultiplier : 1.0;

  /// 获取胜利奖励倍率
  double getVictoryMultiplier() {
    if (fullPowerStrikeActive && checkWinner() == BattleResult.playerWin) {
      return fullPowerStrikeVictoryMultiplier;
    }
    return 1.0;
  }

  /// 获取失败惩罚倍率
  double getDefeatMultiplier() {
    if (fullPowerStrikeActive && checkWinner() == BattleResult.enemyWin) {
      return fullPowerStrikeDefeatMultiplier;
    }
    return 1.0;
  }

  /// 详细战斗日志
  final List<String> battleLog = [];

  void _log(String entry) {
    battleLog.add('[T$turnCount] $entry');
  }

  final List<GameCard> playerHand = [];
  final List<GameCard> enemyHand = [];
  final List<GameCard> playerDeck = [];
  final List<GameCard> enemyDeck = [];

  bool isPlayerTurn = true;

  final List<bool> playerLanes = [false, false, false];
  final List<bool> enemyLanes = [false, false, false];

  /// 动画事件队列 — Flame 层每帧消费
  final List<BattleEvent> eventQueue = [];

  /// 日志回调 — 由 BattleProvider 注入
  void Function(String)? _logCallback;

  BattleSystem()
      : playerField = [[], [], []],
        enemyField = [[], [], []];

  void initBattle(List<GameCard> playerCards) {
    playerDeck.addAll(playerCards);
    playerDeck.shuffle();
    for (int i = 0; i < 4; i++) drawCard(isPlayer: true);
    _initEnemyDeck();
  }

  /// 初始化战斗（自定义敌方）
  void initBattleWithEnemy(List<GameCard> playerCards, List<GameCard> enemyCards, {int enemyHealth = 30}) {
    playerDeck.addAll(playerCards);
    playerDeck.shuffle();
    for (int i = 0; i < 4; i++) drawCard(isPlayer: true);
    
    enemyDeck.addAll(enemyCards);
    enemyDeck.shuffle();
    for (int i = 0; i < 4; i++) drawCard(isPlayer: false);
    this.enemyHealth = enemyHealth;
  }

  void _initEnemyDeck() {
    final templates = [
      _enemyTemplate('敌方士兵', 2, 30, 15, 5, 5, 5, CardRarity.n),
      _enemyTemplate('敌方弓箭手', 3, 25, 20, 3, 8, 5, CardRarity.r),
      _enemyTemplate('敌方骑士', 4, 45, 18, 8, 6, 5, CardRarity.r),
      _enemyTemplate('敌方法师', 3, 20, 25, 2, 10, 8, CardRarity.sr),
      _enemyTemplate('敌方巨兽', 6, 60, 30, 10, 4, 10, CardRarity.sr),
      _enemyTemplate('敌方刺客', 2, 15, 22, 1, 12, 3, CardRarity.r),
      _enemyTemplate('敌方坦克', 5, 55, 12, 15, 3, 5, CardRarity.r),
    ];
    enemyDeck.addAll(templates);
    enemyDeck.shuffle();
    for (int i = 0; i < 4; i++) drawCard(isPlayer: false);
  }

  GameCard _enemyTemplate(String name, int cost, int hp, int atk, int def,
      int spd, int eff, CardRarity rar) {
    return GameCard(
      id: 'enemy_${name.hashCode}_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      type: CardType.unit,
      rarity: rar,
      stats: CardStats(
        cost: cost,
        hp: hp,
        attack: atk,
        defense: def,
        speed: spd,
        effect: eff,
      ),
      keywords: const [],
      skills: const [],
      imageUrl: '',
      createdAt: DateTime.now(),
      isCustom: false,
    );
  }

  void drawCard({required bool isPlayer}) {
    final deck = isPlayer ? playerDeck : enemyDeck;
    final hand = isPlayer ? playerHand : enemyHand;
    if (deck.isNotEmpty && hand.length < 10) {
      hand.add(deck.removeLast());
    }
  }

  bool playCard(GameCard card, int lane, {required bool isPlayer}) {
    final hand = isPlayer ? playerHand : enemyHand;
    final field = isPlayer ? playerField : enemyField;
    final mana = isPlayer ? playerMana : enemyMana;

    if (card.type == CardType.spell) {
      return _playSpell(card, isPlayer: isPlayer);
    }

    if (card.stats.cost > mana) return false;
    if (lane < 0 || lane >= laneCount) return false;
    if (field[lane].length >= 5) return false;

    hand.remove(card);
    if (isPlayer) {
      playerMana -= card.stats.cost;
    } else {
      enemyMana -= card.stats.cost;
    }

    final bc = BattleCard(card);
    // 自动分配站位：第1张前排，第2张中排，第3张及以后后排
    final slotIndex = field[lane].length;
    if (slotIndex == 0) {
      bc.position = CardPosition.front;
    } else if (slotIndex == 1) {
      bc.position = CardPosition.middle;
    } else {
      bc.position = CardPosition.back;
    }
    field[lane].add(bc);

    // 部署动画事件
    eventQueue.add(BattleEvent(
      type: 'deploy',
      attackerId: card.id,
      attackerLane: lane,
      attackerSlot: field[lane].length - 1,
      isPlayerAttacking: isPlayer,
      extra: {'rarity': card.rarity.index},
    ));

    // 部署日志
    final posName = bc.position == CardPosition.front
        ? '前排'
        : bc.position == CardPosition.middle ? '中排' : '后排';
    _log('${isPlayer ? '我方' : '敌方'} ${card.name} 部署于 ${lane + 1}路 $posName');

    // UR/SSR角色专属被动技能（部署时触发）
    for (final skill in card.skills) {
      _applyPassiveSkill(skill, bc, isPlayer);
    }

    return true;
  }

  bool _playSpell(GameCard card, {required bool isPlayer}) {
    for (var skill in card.skills) {
      _applySpellEffect(skill.effect, isPlayer: isPlayer);
    }
    return true;
  }

  /// 应用角色被动技能（部署时触发）
  void _applyPassiveSkill(CardSkill skill, BattleCard bc, bool isPlayer) {
    final effect = skill.effect;
    switch (effect) {
      case 'liubei_passive':
        // 桃园之誓：部署时为所有友军恢复15HP+己方玩家10HP
        final allyField = isPlayer ? playerField : enemyField;
        int totalHeal = 0;
        for (var lane in allyField) {
          for (var card in lane) {
            if (card != null && card.isAlive) {
              card.currentHp = (card.currentHp + 15).clamp(0, card.card.stats.hp);
              totalHeal += 15;
            }
          }
        }
        if (isPlayer) {
          playerHealth = (playerHealth + 10).clamp(0, 30);
        } else {
          enemyHealth = (enemyHealth + 10).clamp(0, 30);
        }
        eventQueue.add(BattleEvent(
          type: 'heal',
          isPlayerAttacking: isPlayer,
          damage: totalHeal + 10,
        ));
        break;
      case 'guanyu_passive':
        // 武圣：己方全体攻击力+50%
        final atkField = isPlayer ? playerField : enemyField;
        for (var lane in atkField) {
          for (var card in lane) {
            if (card != null && card.isAlive) {
              card.buffAttack += (card.card.stats.attack * 0.5).round();
            }
          }
        }
        break;
      case 'caocao_passive':
        // 枭雄：敌方全体攻击力-20%
        final defField = isPlayer ? enemyField : playerField;
        for (var lane in defField) {
          for (var card in lane) {
            if (card != null && card.isAlive) {
              card.buffAttack -= (card.card.stats.attack * 0.2).round();
            }
          }
        }
        break;
      case 'zhugeliang_passive':
        // 隆中策：抽2张并获得+3法力
        drawCard(isPlayer: isPlayer);
        drawCard(isPlayer: isPlayer);
        if (isPlayer) {
          playerMana = (playerMana + 3).clamp(0, 10);
        } else {
          enemyMana = (enemyMana + 3).clamp(0, 10);
        }
        break;
      case 'qinshihuang_passive':
        // 横扫六合：直接对敌方玩家造成200伤害
        if (isPlayer) {
          enemyHealth = (enemyHealth - 200).clamp(0, 999);
        } else {
          playerHealth = (playerHealth - 200).clamp(0, 999);
        }
        eventQueue.add(BattleEvent(
          type: 'directHit',
          damage: 200,
          isPlayerAttacking: isPlayer,
        ));
        break;
      case 'lishimin_passive':
        // 天可汗：己方全体攻击力+30%并恢复15HP
        final liField = isPlayer ? playerField : enemyField;
        int totalLHeal = 0;
        for (var lane in liField) {
          for (var card in lane) {
            if (card != null && card.isAlive) {
              card.buffAttack += (card.card.stats.attack * 0.3).round();
              card.currentHp = (card.currentHp + 15).clamp(0, card.card.stats.hp);
              totalLHeal += 15;
            }
          }
        }
        eventQueue.add(BattleEvent(
          type: 'heal',
          isPlayerAttacking: isPlayer,
          damage: totalLHeal,
        ));
        break;
      case 'wuzetian_passive':
        // 一代女皇：敌方全体封印1回合（无法攻击）
        final sealField = isPlayer ? enemyField : playerField;
        for (var lane in sealField) {
          for (var card in lane) {
            if (card != null && card.isAlive) {
              card.canAttack = false;
            }
          }
        }
        break;
    }
  }

  void _applySpellEffect(String effect, {required bool isPlayer}) {
    switch (effect) {
      case 'heal':
        final healAmount = 15;
        if (isPlayer) {
          playerHealth = (playerHealth + healAmount).clamp(0, 30);
        } else {
          enemyHealth = (enemyHealth + healAmount).clamp(0, 30);
        }
        eventQueue.add(BattleEvent(
          type: 'heal',
          isPlayerAttacking: isPlayer,
          damage: healAmount,
        ));
        break;
      case 'shield':
        if (isPlayer) {
          playerShield += 10;
        } else {
          enemyShield += 10;
        }
        eventQueue.add(BattleEvent(
          type: 'shield',
          isPlayerAttacking: isPlayer,
          damage: 10,
        ));
        break;
      case 'damage':
        final targetField = isPlayer ? enemyField : playerField;
        for (var lane in targetField) {
          for (var card in lane) {
            if (card != null) card.currentHp -= 10;
          }
        }
        break;
      case 'draw':
        drawCard(isPlayer: isPlayer);
        drawCard(isPlayer: isPlayer);
        break;
      case 'destroy':
        // 破坏：消灭场上1张卡
        final targetField = isPlayer ? enemyField : playerField;
        for (var lane in targetField) {
          if (lane.isNotEmpty) {
            lane.removeLast(); // 破坏最后一张
            eventQueue.add(BattleEvent(
              type: 'death',
              targetLane: targetField.indexOf(lane),
            ));
            break;
          }
        }
        break;
      case 'absorb':
        // 吸收：吸取目标30%属性值
        final targetField = isPlayer ? enemyField : playerField;
        for (var lane in targetField) {
          if (lane.isNotEmpty) {
            final card = lane.first;
            if (card != null) {
              int absorbHp = (card.actualHp * 0.3).round();
              int absorbAtk = (card.actualAttack * 0.3).round();
              card.currentHp -= absorbHp;
              if (isPlayer) {
                playerHealth = (playerHealth + absorbHp).clamp(0, 30);
              } else {
                enemyHealth = (enemyHealth + absorbHp).clamp(0, 30);
              }
              eventQueue.add(BattleEvent(
                type: 'damage',
                targetId: card.card.id,
                damage: absorbHp,
                isPlayerAttacking: isPlayer,
              ));
            }
            break;
          }
        }
        break;
      case 'seal':
        // 封印：目标1回合无法攻击
        final targetField = isPlayer ? enemyField : playerField;
        for (var lane in targetField) {
          if (lane.isNotEmpty) {
            final card = lane.first;
            if (card != null) {
              card.canAttack = false;
            }
            break;
          }
        }
        break;
      case 'banish':
        // 除外：直接从游戏中移除（不触发死亡效果）
        final targetField = isPlayer ? enemyField : playerField;
        for (var lane in targetField) {
          if (lane.isNotEmpty) {
            lane.removeLast();
            break;
          }
        }
        break;
      case 'negate':
        // 无效：使所有场上卡牌效果暂时失效（降低50%效果）
        for (var lane in playerField) {
          for (var card in lane) {
            if (card != null) {
              card.buffAttack -= (card.buffAttack * 0.5).round();
              card.buffDefense -= (card.buffDefense * 0.5).round();
            }
          }
        }
        for (var lane in enemyField) {
          for (var card in lane) {
            if (card != null) {
              card.buffAttack -= (card.buffAttack * 0.5).round();
              card.buffDefense -= (card.buffDefense * 0.5).round();
            }
          }
        }
        break;
      case 'revive':
        // 复苏：从弃牌堆/墓地拉回1张卡（这里简单处理：抽2张）
        drawCard(isPlayer: isPlayer);
        drawCard(isPlayer: isPlayer);
        break;
      case 'buff_atk':
        // 强化：攻击力+40%直到回合结束
        final buffField = isPlayer ? playerField : enemyField;
        for (var lane in buffField) {
          for (var card in lane) {
            if (card != null) {
              card.buffAttack += (card.card.stats.attack * 0.4).round();
            }
          }
        }
        break;
      case 'buff_def':
        // 固守：防御力+50%直到回合结束
        final buffField2 = isPlayer ? playerField : enemyField;
        for (var lane in buffField2) {
          for (var card in lane) {
            if (card != null) {
              card.buffDefense += (card.card.stats.defense * 0.5).round();
            }
          }
        }
        break;
      case 'aoe_damage':
        // 范围破坏：对所有敌方卡牌造成30点伤害
        final aoeField = isPlayer ? enemyField : playerField;
        for (var lane in aoeField) {
          for (var card in lane) {
            if (card != null) {
              card.currentHp -= 30;
              eventQueue.add(BattleEvent(
                type: 'damage',
                targetId: card.card.id,
                damage: 30,
                isPlayerAttacking: isPlayer,
              ));
            }
          }
        }
        break;
      case 'skip_turn':
        // 时空扭曲：对方下回合跳过（用减少1点法力值模拟）
        if (isPlayer) {
          enemyMana = (enemyMana - 1).clamp(0, 10);
        } else {
          playerMana = (playerMana - 1).clamp(0, 10);
        }
        break;
      case 'true_damage':
        // 灵魂收割：造成300点固定伤害，无视护盾和防御
        if (isPlayer) {
          enemyHealth = (enemyHealth - 300).clamp(0, 999);
        } else {
          playerHealth = (playerHealth - 300).clamp(0, 999);
        }
        eventQueue.add(BattleEvent(
          type: 'directHit',
          damage: 300,
          isPlayerAttacking: isPlayer,
        ));
        break;
      case 'draw_heal':
        // 万灵之力：抽2张卡并恢复20生命值
        drawCard(isPlayer: isPlayer);
        drawCard(isPlayer: isPlayer);
        if (isPlayer) {
          playerHealth = (playerHealth + 20).clamp(0, 30);
        } else {
          enemyHealth = (enemyHealth + 20).clamp(0, 30);
        }
        break;
    }
  }

  void combatPhase() {
    // 玩家先攻（按速度排序）
    for (int lane = 0; lane < laneCount; lane++) {
      _laneCombat(
          playerField[lane], enemyField[lane], lane, isPlayerAttacking: true);
    }
    // 敌方回合
    for (int lane = 0; lane < laneCount; lane++) {
      _laneCombat(
          enemyField[lane], playerField[lane], lane, isPlayerAttacking: false);
    }
    _cleanupField();
    _updateLaneControl();
  }

  /// 计算是否暴击（高速单位或具有暴击词条）
  bool _isCrit(BattleCard attacker) {
    if (attacker.hasKeyword('暴击')) return true;
    // 速度超过30的单位有30%概率暴击（用攻击序列模拟，实际暴击由动画层判断）
    return attacker.card.stats.speed >= 30;
  }

  /// 根据站位规则获取可被攻击的目标
  /// 规则：前排优先 > 中排其次 > 后排无法被直接攻击（除非前排和中排都空）
  BattleCard? _getValidDefender(List<BattleCard?> defenders) {
    if (defenders.isEmpty) return null;
    
    // 筛选存活的卡
    final alive = defenders.where((c) => c != null && c.isAlive).toList();
    if (alive.isEmpty) return null;
    
    // 前排优先
    final frontCards = alive.where((c) => c!.position == CardPosition.front).toList();
    if (frontCards.isNotEmpty) {
      // 取前排最前面的
      return frontCards.first;
    }
    
    // 中排其次
    final middleCards = alive.where((c) => c!.position == CardPosition.middle).toList();
    if (middleCards.isNotEmpty) {
      return middleCards.first;
    }
    
    // 后排（无法被直接攻击，但如果有冲锋词条可以攻击）
    // 正常情况下后排不可被攻击
    return null;
  }

  void _laneCombat(List<BattleCard?> attackers, List<BattleCard?> defenders,
      int lane, {required bool isPlayerAttacking}) {
    // 按速度降序排序：高速单位先攻击
    final sorted = <BattleCard?>[];
    for (var c in attackers) {
      if (c != null && c.isAlive) sorted.add(c);
    }
    sorted.sort((a, b) => b!.card.stats.speed.compareTo(a!.card.stats.speed));

    for (int slot = 0; slot < sorted.length; slot++) {
      final attacker = sorted[slot];
      if (attacker == null || !attacker.isAlive) continue;
      if (attacker.hasAttacked || !attacker.canAttack) continue;

      // 根据站位规则获取有效目标
      final defender = _getValidDefender(defenders);

      // 暴击计算（暴击时伤害×1.5）
      final isCrit = _isCrit(attacker);

      if (defender != null && defender.isAlive) {
        // --- 攻防战 ---
        String atkElem = _getCardElement(attacker.card);
        String defElem = _getCardElement(defender.card);
        double elemMult = _getElementMultiplier(atkElem, defElem);

        int baseDamage = (attacker.actualAttack - defender.actualDefense)
            .clamp(0, 999);
        int damageToDefender =
            (baseDamage * elemMult).round().clamp(0, 999);
        if (isCrit) damageToDefender = (damageToDefender * 1.5).round();
        // 全力一击：全体攻击+50%
        if (fullPowerStrikeActive && isPlayerAttacking) {
          damageToDefender = (damageToDefender * fullPowerStrikeAttackMultiplier).round();
        }

        // 攻击动画事件
        eventQueue.add(BattleEvent(
          type: 'attack',
          attackerId: attacker.card.id,
          targetId: defender.card.id,
          attackerLane: lane,
          targetLane: lane,
          attackerSlot: slot,
          targetSlot: 0,
          damage: damageToDefender,
          isPlayerAttacking: isPlayerAttacking,
          extra: {
            'elementMultiplier': elemMult,
            'attackerElement': atkElem,
            'defenderElement': defElem,
            'isCrit': isCrit,
            'isFullPowerStrike': fullPowerStrikeActive && isPlayerAttacking,
          },
        ));

        defender.currentHp -= damageToDefender;

        // 详细战斗日志
        String logEntry = '${attacker.card.name} 攻击 ${defender.card.name}\n';
        logEntry += '  攻击:${attacker.actualAttack} 防御:${defender.actualDefense}';
        if (elemMult != 1.0) {
          logEntry += '  元素克制:${elemMult > 1 ? '▲' : '▼'}${elemMult}x';
        }
        if (isCrit) logEntry += '  暴击! ${(damageToDefender / 1.5).round()}×1.5=';
        logEntry += '=$damageToDefender 伤害';
        logEntry += '\n  ${defender.card.name} 剩余HP: ${defender.currentHp}/${defender.card.stats.hp}';
        _log(logEntry);

        // 反击
        if (defender.hasKeyword('反击') && defender.isAlive) {
          int counterDamage =
              (defender.actualAttack * 0.5).round() - attacker.actualDefense;
          if (counterDamage > 0) {
            attacker.currentHp -= counterDamage;
            eventQueue.add(BattleEvent(
              type: 'damage',
              attackerId: defender.card.id,
              targetId: attacker.card.id,
              attackerLane: lane,
              targetLane: lane,
              attackerSlot: 0,
              targetSlot: slot,
              damage: counterDamage,
              isPlayerAttacking: !isPlayerAttacking,
            ));
          }
        }

        // 荆棘反伤
        if (defender.hasKeyword('荆棘') && defender.isAlive) {
          int thornDamage = (damageToDefender * 0.25).round();
          attacker.currentHp -= thornDamage;
        }
      } else {
        // --- 直击玩家 ---
        // 后排无法直接攻击玩家（除非有冲锋词条）
        if (attacker.position == CardPosition.back && !attacker.hasKeyword('冲锋')) {
          attacker.hasAttacked = true; // 跳过攻击
          continue;
        }
        
        int directDamage = attacker.actualAttack;
        if (isCrit) directDamage = (directDamage * 1.5).round();
        // 全力一击：全体攻击+50%（直接攻击玩家也生效）
        if (fullPowerStrikeActive && isPlayerAttacking) {
          directDamage = (directDamage * fullPowerStrikeAttackMultiplier).round();
        }

        if (isPlayerAttacking) {
          int remainingShield = (enemyShield - directDamage).clamp(0, 999);
          enemyShield = remainingShield;
          if (directDamage > enemyShield) {
            enemyHealth -= (directDamage - enemyShield);
            enemyShield = 0;
          }
        } else {
          int remainingShield = (playerShield - directDamage).clamp(0, 999);
          playerShield = remainingShield;
          if (directDamage > playerShield) {
            playerHealth -= (directDamage - playerShield);
            playerShield = 0;
          }
        }

        // 直击玩家事件
        eventQueue.add(BattleEvent(
          type: 'directHit',
          attackerId: attacker.card.id,
          attackerLane: lane,
          attackerSlot: slot,
          damage: directDamage,
          isPlayerAttacking: isPlayerAttacking,
          extra: {
            'isCrit': isCrit,
            'isFullPowerStrike': fullPowerStrikeActive && isPlayerAttacking,
          },
        ));
        _log('${attacker.card.name} 直击${isPlayerAttacking ? '敌方' : '我方'}玩家 ${isCrit ? "(暴击!) " : ""}造成 $directDamage 伤害');
      }

      attacker.hasAttacked = true;

      // 死亡检查
      if (defender != null && !defender.isAlive) {
        eventQueue.add(BattleEvent(
          type: 'death',
          targetId: defender.card.id,
          targetLane: lane,
          targetSlot: 0,
          isPlayerAttacking: isPlayerAttacking,
        ));
        _log('⚔️ ${defender.card.name} 阵亡！');
      }
    }
  }

  void _cleanupField() {
    for (int lane = 0; lane < laneCount; lane++) {
      for (int slot = 0; slot < playerField[lane].length; slot++) {
        final card = playerField[lane][slot];
        if (card != null && !card.isAlive) {
          eventQueue.add(BattleEvent(
            type: 'death',
            targetId: card.card.id,
            targetLane: lane,
            targetSlot: slot,
            isPlayerAttacking: false, // 死于敌方攻击
          ));
        }
      }
      playerField[lane].removeWhere((card) => card != null && !card.isAlive);

      for (int slot = 0; slot < enemyField[lane].length; slot++) {
        final card = enemyField[lane][slot];
        if (card != null && !card.isAlive) {
          eventQueue.add(BattleEvent(
            type: 'death',
            targetId: card.card.id,
            targetLane: lane,
            targetSlot: slot,
            isPlayerAttacking: true, // 死于我方攻击
          ));
        }
      }
      enemyField[lane].removeWhere((card) => card != null && !card.isAlive);
    }
  }

  void _updateLaneControl() {
    for (int lane = 0; lane < laneCount; lane++) {
      int playerPower = _lanePower(playerField[lane]);
      int enemyPower = _lanePower(enemyField[lane]);

      if (playerPower > enemyPower) {
        playerLanes[lane] = true;
        enemyLanes[lane] = false;
      } else if (enemyPower > playerPower) {
        enemyLanes[lane] = true;
        playerLanes[lane] = false;
      }
    }
  }

  int _lanePower(List<BattleCard?> cards) {
    int power = 0;
    for (var card in cards) {
      if (card != null && card.isAlive) {
        power += card.actualAttack + card.currentHp ~/ 2;
      }
    }
    return power;
  }

  BattleResult? checkWinner() {
    if (playerHealth <= 0) return BattleResult.enemyWin;
    if (enemyHealth <= 0) return BattleResult.playerWin;

    int playerWins = playerLanes.where((w) => w).length;
    int enemyWins = enemyLanes.where((w) => w).length;

    if (playerWins >= 2) return BattleResult.playerWin;
    if (enemyWins >= 2) return BattleResult.enemyWin;

    if (playerDeck.isEmpty && playerHand.isEmpty) return BattleResult.enemyWin;
    if (enemyDeck.isEmpty && enemyHand.isEmpty) return BattleResult.playerWin;

    return null;
  }

  /// 消费并清空事件队列 — Flame 层调用
  List<BattleEvent> drainEvents() {
    final events = List<BattleEvent>.from(eventQueue);
    eventQueue.clear();
    return events;
  }

  /// 设置日志回调（由 BattleProvider 调用）
  void setLogCallback(void Function(String)? fn) {
    _logCallback = fn;
  }

  void endTurn() {
    // 全力一击效果在玩家回合结束时消退
    if (isPlayerTurn) {
      fullPowerStrikeActive = false;
    }

    isPlayerTurn = !isPlayerTurn;

    if (isPlayerTurn) {
      turnCount++;
      if (playerMana < maxMana) playerMana++;
      drawCard(isPlayer: true);
      _resetFieldAttack(playerField);
      playerShield = (playerShield * 0.5).round();
    } else {
      if (enemyMana < maxMana) enemyMana++;
      drawCard(isPlayer: false);
      _resetFieldAttack(enemyField);
      enemyShield = (enemyShield * 0.5).round();
      _enemyAI();
    }
  }

  void _resetFieldAttack(List<List<BattleCard?>> field) {
    for (var lane in field) {
      for (var card in lane) {
        if (card != null) card.onNewTurn();
      }
    }
  }

  void _enemyAI() {
    final ai = EnemyAI(this, onLog: _logCallback);
    ai.takeTurn();
  }

  BattleState getState() {
    return BattleState(
      playerHealth: playerHealth,
      enemyHealth: enemyHealth,
      playerMana: playerMana,
      enemyMana: enemyMana,
      playerShield: playerShield,
      enemyShield: enemyShield,
      turnCount: turnCount,
      isPlayerTurn: isPlayerTurn,
      playerLanes: List.from(playerLanes),
      enemyLanes: List.from(enemyLanes),
      playerHandCount: playerHand.length,
      enemyHandCount: enemyHand.length,
      playerField: playerField,
      enemyField: enemyField,
      playerHand: playerHand,
      enemyHand: enemyHand,
      battleLog: List.from(battleLog),
      // 全力一击状态
      fullPowerStrikeActive: fullPowerStrikeActive,
      fullPowerStrikeUsed: fullPowerStrikeUsed,
    );
  }
}

/// 战斗结果
enum BattleResult { playerWin, enemyWin, draw }

/// 战斗状态快照
class BattleState {
  final int playerHealth;
  final int enemyHealth;
  final int playerMana;
  final int enemyMana;
  final int playerShield;
  final int enemyShield;
  final int turnCount;
  final bool isPlayerTurn;
  final List<bool> playerLanes;
  final List<bool> enemyLanes;
  final int playerHandCount;
  final int enemyHandCount;
  final List<List<BattleCard?>> playerField;
  final List<List<BattleCard?>> enemyField;
  final List<GameCard> playerHand;
  final List<GameCard> enemyHand;
  final List<String> battleLog; // 详细战斗日志
  // 全力一击状态
  final bool fullPowerStrikeActive;
  final bool fullPowerStrikeUsed;

  BattleState({
    required this.playerHealth,
    required this.enemyHealth,
    required this.playerMana,
    required this.enemyMana,
    required this.playerShield,
    required this.enemyShield,
    required this.turnCount,
    required this.isPlayerTurn,
    required this.playerLanes,
    required this.enemyLanes,
    required this.playerHandCount,
    required this.enemyHandCount,
    required this.playerField,
    required this.enemyField,
    required this.playerHand,
    required this.enemyHand,
    required this.battleLog,
    this.fullPowerStrikeActive = false,
    this.fullPowerStrikeUsed = false,
  });
}
