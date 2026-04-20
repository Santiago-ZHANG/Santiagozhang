import 'dart:math';
import '../models/card.dart';

/// AI卡牌生成器
/// 提供50+预定义模板，支持按稀有度和主题生成卡牌
class AICardGenerator {
  static final Random _random = Random();

  // ═══════════════════════════════════════════════════════════════════════
  // 预定义卡牌模板库（50+张）
  // ═══════════════════════════════════════════════════════════════════════

  static const List<Map<String, dynamic>> CARD_TEMPLATES = [
    // ─── UR 历史人物 ────────────────────────────────────────────────
    {
      'name': '刘备', 'type': CardType.unit, 'rarity': CardRarity.ur,
      'element': 'wood', 'cost': 5,
      'stats': {'hp': 200, 'atk': 80, 'def': 40, 'spd': 30, 'effect': 0},
      'skill': {'name': '桃园之誓', 'desc': '部署时全体友军+15HP，己方+10HP', 'cost': 0, 'effect': 'liubei_passive'},
      'keywords': ['领导', '恢复'],
    },
    {
      'name': '关羽', 'type': CardType.unit, 'rarity': CardRarity.ur,
      'element': 'fire', 'cost': 6,
      'stats': {'hp': 150, 'atk': 200, 'def': 50, 'spd': 40, 'effect': 0},
      'skill': {'name': '武圣', 'desc': '攻击后使目标防御-50%，持续1回合', 'cost': 0, 'effect': 'guanyu_passive'},
      'keywords': ['暴击', '贯穿'],
    },
    {
      'name': '曹操', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'thunder', 'cost': 5,
      'stats': {'hp': 120, 'atk': 120, 'def': 30, 'spd': 50, 'effect': 0},
      'skill': {'name': '枭雄', 'desc': '敌方全体攻击力-20%，持续2回合', 'cost': 0, 'effect': 'caocao_passive'},
      'keywords': ['领导', '弱化'],
    },
    {
      'name': '诸葛亮', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 80, 'atk': 60, 'def': 20, 'spd': 60, 'effect': 0},
      'skill': {'name': '隆中策', 'desc': '抽2张并获得+3法力', 'cost': 0, 'effect': 'zhugeliang_passive'},
      'keywords': ['抽卡', '迅捷'],
    },
    {
      'name': '秦始皇', 'type': CardType.unit, 'rarity': CardRarity.ur,
      'element': 'earth', 'cost': 7,
      'stats': {'hp': 100, 'atk': 300, 'def': 80, 'spd': 20, 'effect': 0},
      'skill': {'name': '横扫六合', 'desc': '直接对敌方玩家造成200伤害', 'cost': 0, 'effect': 'qinshihuang_passive'},
      'keywords': ['必杀', '贯穿'],
    },
    {
      'name': '武则天', 'type': CardType.unit, 'rarity': CardRarity.ur,
      'element': 'dark', 'cost': 6,
      'stats': {'hp': 110, 'atk': 150, 'def': 40, 'spd': 55, 'effect': 0},
      'skill': {'name': '一代女皇', 'desc': '敌方全体封印1回合（无法攻击）', 'cost': 0, 'effect': 'wuzetian_passive'},
      'keywords': ['封印', '冻结'],
    },
    {
      'name': '李世民', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'light', 'cost': 6,
      'stats': {'hp': 180, 'atk': 130, 'def': 60, 'spd': 45, 'effect': 0},
      'skill': {'name': '天可汗', 'desc': '全体友军攻击力+30%并恢复15HP', 'cost': 0, 'effect': 'lishimin_passive'},
      'keywords': ['领导', '恢复', '增益'],
    },

    // ─── SSR 神话生物 ────────────────────────────────────────────────
    {
      'name': '白虎战神', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'thunder', 'cost': 5,
      'stats': {'hp': 130, 'atk': 160, 'def': 35, 'spd': 55, 'effect': 0},
      'skill': {'name': '雷霆一击', 'desc': '攻击附带80雷属性伤害', 'cost': 0, 'effect': 'thunder_atk'},
      'keywords': ['暴击', '追击'],
    },
    {
      'name': '玄武灵龟', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'water', 'cost': 6,
      'stats': {'hp': 280, 'atk': 60, 'def': 100, 'spd': 15, 'effect': 0},
      'skill': {'name': '固若金汤', 'desc': '受到伤害-30%', 'cost': 0, 'effect': 'shield_passive'},
      'keywords': ['护盾', '耐久'],
    },
    {
      'name': '青龙神君', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'wood', 'cost': 7,
      'stats': {'hp': 200, 'atk': 180, 'def': 50, 'spd': 50, 'effect': 0},
      'skill': {'name': '龙卷风', 'desc': '对所有敌方造成100伤害', 'cost': 0, 'effect': 'aoe_damage'},
      'keywords': ['贯穿', '强化'],
    },
    {
      'name': '朱雀火凤', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'fire', 'cost': 6,
      'stats': {'hp': 140, 'atk': 190, 'def': 25, 'spd': 60, 'effect': 0},
      'skill': {'name': '烈焰焚天', 'desc': '攻击附带灼烧，每回合30伤害持续2回合', 'cost': 0, 'effect': 'burn_atk'},
      'keywords': ['暴击', '剧毒'],
    },
    {
      'name': '哪吒', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'fire', 'cost': 6,
      'stats': {'hp': 160, 'atk': 200, 'def': 40, 'spd': 60, 'effect': 0},
      'skill': {'name': '三头六臂', 'desc': '攻击2次，每次75%伤害', 'cost': 0, 'effect': 'double_atk'},
      'keywords': ['暴击', '追击'],
    },
    {
      'name': '杨戬', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'thunder', 'cost': 6,
      'stats': {'hp': 170, 'atk': 180, 'def': 50, 'spd': 55, 'effect': 0},
      'skill': {'name': '天眼', 'desc': '必定命中，攻击+30%', 'cost': 0, 'effect': 'pierce'},
      'keywords': ['必杀', '迅捷'],
    },
    {
      'name': '姜子牙', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'thunder', 'cost': 5,
      'stats': {'hp': 90, 'atk': 100, 'def': 30, 'spd': 35, 'effect': 0},
      'skill': {'name': '封神榜', 'desc': '抽3张并获得+2法力', 'cost': 0, 'effect': 'draw_3'},
      'keywords': ['抽卡', '增益'],
    },
    {
      'name': '黑暗领主', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'dark', 'cost': 7,
      'stats': {'hp': 200, 'atk': 220, 'def': 60, 'spd': 40, 'effect': 0},
      'skill': {'name': '暗影领域', 'desc': '敌方全体攻击-30%，持续2回合', 'cost': 0, 'effect': 'debuff_atk_aoe'},
      'keywords': ['弱化', '领导'],
    },
    {
      'name': '天使长', 'type': CardType.unit, 'rarity': CardRarity.ssr,
      'element': 'light', 'cost': 6,
      'stats': {'hp': 150, 'atk': 160, 'def': 50, 'spd': 50, 'effect': 0},
      'skill': {'name': '神圣审判', 'desc': '对敌方造成150光属性伤害', 'cost': 0, 'effect': 'light_damage'},
      'keywords': ['暴击', '必杀'],
    },

    // ─── SR ────────────────────────────────────────────────────────
    {
      'name': '暗影刺客', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'dark', 'cost': 3,
      'stats': {'hp': 40, 'atk': 150, 'def': 5, 'spd': 70, 'effect': 0},
      'skill': {'name': '背刺', 'desc': '暴击率+40%', 'cost': 0, 'effect': 'crit_up'},
      'keywords': ['暴击', '闪避'],
    },
    {
      'name': '妲己', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'dark', 'cost': 4,
      'stats': {'hp': 70, 'atk': 110, 'def': 20, 'spd': 60, 'effect': 0},
      'skill': {'name': '魅惑', 'desc': '使一个敌人攻击自己1回合', 'cost': 0, 'effect': 'charm'},
      'keywords': ['封印', '抽卡'],
    },
    {
      'name': '雷震子', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 80, 'atk': 140, 'def': 15, 'spd': 65, 'effect': 0},
      'skill': {'name': '雷击', 'desc': '攻击附带60雷属性伤害', 'cost': 0, 'effect': 'thunder_atk'},
      'keywords': ['追击', '暴击'],
    },
    {
      'name': '申公豹', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'dark', 'cost': 5,
      'stats': {'hp': 100, 'atk': 150, 'def': 25, 'spd': 45, 'effect': 0},
      'skill': {'name': '咒术', 'desc': '使敌人下次伤害-50%', 'cost': 0, 'effect': 'weaken'},
      'keywords': ['弱化', '封印'],
    },
    {
      'name': '火山龙', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'fire', 'cost': 6,
      'stats': {'hp': 160, 'atk': 170, 'def': 40, 'spd': 35, 'effect': 0},
      'skill': {'name': '龙息', 'desc': '攻击附带100火属性伤害', 'cost': 0, 'effect': 'fire_atk'},
      'keywords': ['贯穿', '暴击'],
    },
    {
      'name': '冰霜巨龙', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'water', 'cost': 6,
      'stats': {'hp': 180, 'atk': 140, 'def': 50, 'spd': 30, 'effect': 0},
      'skill': {'name': '冰封', 'desc': '攻击使敌人减速1回合', 'cost': 0, 'effect': 'slow_atk'},
      'keywords': ['冻结', '护盾'],
    },
    {
      'name': '九尾狐', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'dark', 'cost': 5,
      'stats': {'hp': 110, 'atk': 130, 'def': 30, 'spd': 55, 'effect': 0},
      'skill': {'name': '妖狐媚', 'desc': '攻击回复30HP', 'cost': 0, 'effect': 'lifesteal'},
      'keywords': ['吸血', '迅捷'],
    },
    {
      'name': '青龙偃月', 'type': CardType.unit, 'rarity': CardRarity.sr,
      'element': 'wood', 'cost': 5,
      'stats': {'hp': 100, 'atk': 150, 'def': 35, 'spd': 45, 'effect': 0},
      'skill': {'name': '拖刀', 'desc': '血量低于50%时攻击+50%', 'cost': 0, 'effect': 'rage'},
      'keywords': ['暴击', '反击'],
    },
    {
      'name': '烈焰风暴', 'type': CardType.spell, 'rarity': CardRarity.sr,
      'element': 'fire', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 80},
      'skill': {'name': '火海', 'desc': '对所有敌方造成80火属性伤害', 'cost': 0, 'effect': 'aoe_fire'},
      'keywords': ['破坏'],
    },
    {
      'name': '洪水术', 'type': CardType.spell, 'rarity': CardRarity.sr,
      'element': 'water', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 40},
      'skill': {'name': '洪流', 'desc': '敌方全体速度-40%持续2回合', 'cost': 0, 'effect': 'slow'},
      'keywords': ['弱化', '冻结'],
    },
    {
      'name': '暗影束缚', 'type': CardType.spell, 'rarity': CardRarity.sr,
      'element': 'dark', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '封印', 'desc': '目标2回合无法攻击', 'cost': 0, 'effect': 'seal'},
      'keywords': ['封印', '冻结'],
    },
    {
      'name': '雷霆一击', 'type': CardType.spell, 'rarity': CardRarity.ssr,
      'element': 'thunder', 'cost': 5,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 200},
      'skill': {'name': '天雷', 'desc': '直接对敌人造成200雷属性伤害', 'cost': 0, 'effect': 'thunder_damage'},
      'keywords': ['必杀', '贯穿'],
    },

    // ─── R ─────────────────────────────────────────────────────────
    {
      'name': '火焰精灵', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 3,
      'stats': {'hp': 50, 'atk': 60, 'def': 10, 'spd': 40, 'effect': 0},
      'skill': {'name': '燃烧', 'desc': '攻击附带20火属性伤害', 'cost': 0, 'effect': 'fire_atk'},
      'keywords': ['追击'],
    },
    {
      'name': '水元素', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 3,
      'stats': {'hp': 70, 'atk': 45, 'def': 20, 'spd': 35, 'effect': 0},
      'skill': {'name': '水流冲击', 'desc': '攻击附带15水属性伤害', 'cost': 0, 'effect': 'water_atk'},
      'keywords': ['闪避'],
    },
    {
      'name': '岩石傀儡', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 5,
      'stats': {'hp': 150, 'atk': 40, 'def': 80, 'spd': 15, 'effect': 0},
      'skill': {'name': '固守', 'desc': '防御力+50%', 'cost': 0, 'effect': 'buff_def'},
      'keywords': ['护盾', '耐久'],
    },
    {
      'name': '雷电鹰', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 60, 'atk': 100, 'def': 10, 'spd': 65, 'effect': 0},
      'skill': {'name': '先手', 'desc': '必定先攻', 'cost': 0, 'effect': 'first_strike'},
      'keywords': ['突进', '迅捷'],
    },
    {
      'name': '光明祭司', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 4,
      'stats': {'hp': 90, 'atk': 30, 'def': 30, 'spd': 25, 'effect': 0},
      'skill': {'name': '治疗', 'desc': '恢复40HP', 'cost': 0, 'effect': 'heal_40'},
      'keywords': ['恢复', '增益'],
    },
    {
      'name': '钢铁骑士', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 4,
      'stats': {'hp': 120, 'atk': 70, 'def': 60, 'spd': 20, 'effect': 0},
      'skill': {'name': '铁壁', 'desc': '嘲讽：敌人优先攻击', 'cost': 0, 'effect': 'taunt'},
      'keywords': ['嘲讽', '护盾'],
    },
    {
      'name': '风语者', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 2,
      'stats': {'hp': 40, 'atk': 55, 'def': 5, 'spd': 55, 'effect': 0},
      'skill': {'name': '疾风', 'desc': '速度+30%', 'cost': 0, 'effect': 'speed_up'},
      'keywords': ['迅捷', '闪避'],
    },
    {
      'name': '毒藤蔓', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 60, 'atk': 50, 'def': 15, 'spd': 30, 'effect': 0},
      'skill': {'name': '剧毒', 'desc': '攻击附带持续毒伤', 'cost': 0, 'effect': 'poison'},
      'keywords': ['剧毒', '追击'],
    },
    {
      'name': '魔导师', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 60, 'atk': 90, 'def': 15, 'spd': 40, 'effect': 0},
      'skill': {'name': '魔炮', 'desc': '攻击附带40雷属性伤害', 'cost': 0, 'effect': 'thunder_atk'},
      'keywords': ['暴击'],
    },
    {
      'name': '铁甲兵', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 4,
      'stats': {'hp': 100, 'atk': 50, 'def': 70, 'spd': 15, 'effect': 0},
      'skill': {'name': '铁壁', 'desc': '受伤-20%', 'cost': 0, 'effect': 'shield_passive'},
      'keywords': ['护盾', '耐久'],
    },
    {
      'name': '精灵弓手', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 45, 'atk': 80, 'def': 8, 'spd': 45, 'effect': 0},
      'skill': {'name': '狙击', 'desc': '暴击率+25%', 'cost': 0, 'effect': 'crit_up'},
      'keywords': ['暴击', '迅捷'],
    },
    {
      'name': '金刚猿', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 4,
      'stats': {'hp': 130, 'atk': 80, 'def': 50, 'spd': 25, 'effect': 0},
      'skill': {'name': '怒吼', 'desc': '周围友军防御+20%', 'cost': 0, 'effect': 'buff_def'},
      'keywords': ['领导', '协作'],
    },
    {
      'name': '治疗圣光', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 60},
      'skill': {'name': '治疗', 'desc': '己方全体恢复60HP', 'cost': 0, 'effect': 'heal_aoe'},
      'keywords': ['恢复', '增益'],
    },
    {
      'name': '护盾结界', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 50},
      'skill': {'name': '护盾', 'desc': '己方全体获得50护盾值', 'cost': 0, 'effect': 'shield_all'},
      'keywords': ['护盾', '增益'],
    },

    // ─── N ─────────────────────────────────────────────────────────
    {
      'name': '小石像', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 2,
      'stats': {'hp': 60, 'atk': 25, 'def': 30, 'spd': 10, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '水珠灵', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 1,
      'stats': {'hp': 30, 'atk': 20, 'def': 10, 'spd': 20, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '火苗妖', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 1,
      'stats': {'hp': 25, 'atk': 30, 'def': 5, 'spd': 25, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '电光兔', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 2,
      'stats': {'hp': 35, 'atk': 35, 'def': 8, 'spd': 40, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '暗雾魂', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 2,
      'stats': {'hp': 40, 'atk': 30, 'def': 10, 'spd': 30, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '木人桩', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 80, 'atk': 20, 'def': 25, 'spd': 12, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '圣光球', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 2,
      'stats': {'hp': 35, 'atk': 25, 'def': 15, 'spd': 22, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '水晶龟', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 2,
      'stats': {'hp': 80, 'atk': 20, 'def': 20, 'spd': 8, 'effect': 0},
      'skill': {'name': '护盾', 'desc': '受到伤害-15%', 'cost': 0, 'effect': 'shield_passive'},
      'keywords': ['护盾'],
    },
// N cards count: 77
    {
      'name': '火火元素', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 1,
      'stats': {'hp': 25, 'atk': 15, 'def': 7, 'spd': 71, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '火烈焰妖', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 2,
      'stats': {'hp': 30, 'atk': 23, 'def': 16, 'spd': 70, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '火火精灵', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 3,
      'stats': {'hp': 31, 'atk': 34, 'def': 23, 'spd': 51, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '火火狼', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 4,
      'stats': {'hp': 55, 'atk': 41, 'def': 26, 'spd': 68, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '水水元素', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 1,
      'stats': {'hp': 23, 'atk': 15, 'def': 11, 'spd': 63, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '水水精灵', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 2,
      'stats': {'hp': 24, 'atk': 20, 'def': 10, 'spd': 74, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '水水妖', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 3,
      'stats': {'hp': 33, 'atk': 26, 'def': 22, 'spd': 68, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '水水狼', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 4,
      'stats': {'hp': 48, 'atk': 42, 'def': 26, 'spd': 60, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': ['荆棘'],
    },
    {
      'name': '木木元素', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 1,
      'stats': {'hp': 22, 'atk': 16, 'def': 9, 'spd': 52, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '木木精灵', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 2,
      'stats': {'hp': 26, 'atk': 16, 'def': 15, 'spd': 51, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '木木妖', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 39, 'atk': 26, 'def': 23, 'spd': 69, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': ['迅捷'],
    },
    {
      'name': '木木狼', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 4,
      'stats': {'hp': 43, 'atk': 40, 'def': 23, 'spd': 62, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '雷雷元素', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 1,
      'stats': {'hp': 10, 'atk': 9, 'def': 7, 'spd': 66, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '雷雷精灵', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 2,
      'stats': {'hp': 35, 'atk': 25, 'def': 15, 'spd': 65, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '雷雷鸟', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 3,
      'stats': {'hp': 42, 'atk': 29, 'def': 23, 'spd': 67, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '雷电狼', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 52, 'atk': 42, 'def': 20, 'spd': 62, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '光光元素', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 1,
      'stats': {'hp': 10, 'atk': 8, 'def': 7, 'spd': 75, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '光光精灵', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 2,
      'stats': {'hp': 30, 'atk': 22, 'def': 16, 'spd': 74, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '光圣光兽', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 3,
      'stats': {'hp': 37, 'atk': 29, 'def': 15, 'spd': 51, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': ['迅捷'],
    },
    {
      'name': '光圣狼', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 4,
      'stats': {'hp': 51, 'atk': 37, 'def': 25, 'spd': 58, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '暗暗元素', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 1,
      'stats': {'hp': 10, 'atk': 9, 'def': 13, 'spd': 64, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '暗暗精灵', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 2,
      'stats': {'hp': 33, 'atk': 16, 'def': 11, 'spd': 51, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '暗暗狼', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 3,
      'stats': {'hp': 34, 'atk': 34, 'def': 21, 'spd': 65, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': ['迅捷'],
    },
    {
      'name': '暗暗蛇', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 4,
      'stats': {'hp': 45, 'atk': 37, 'def': 20, 'spd': 54, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '土土元素', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 1,
      'stats': {'hp': 25, 'atk': 16, 'def': 12, 'spd': 71, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '土岩精灵', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 2,
      'stats': {'hp': 24, 'atk': 21, 'def': 11, 'spd': 78, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '土土狼', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 3,
      'stats': {'hp': 34, 'atk': 29, 'def': 18, 'spd': 63, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '土石蛇', 'type': CardType.unit, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 4,
      'stats': {'hp': 45, 'atk': 39, 'def': 27, 'spd': 63, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '火防御1阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得18护盾', 'cost': 0, 'effect': 'shield_18'},
      'keywords': [],
    },
    {
      'name': '火防御2阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得35护盾', 'cost': 0, 'effect': 'shield_35'},
      'keywords': [],
    },
    {
      'name': '火防御3阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得55护盾', 'cost': 0, 'effect': 'shield_55'},
      'keywords': [],
    },
    {
      'name': '火攻击4阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成64伤害', 'cost': 0, 'effect': 'damage_64'},
      'keywords': [],
    },
    {
      'name': '水防御1阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得20护盾', 'cost': 0, 'effect': 'shield_20'},
      'keywords': [],
    },
    {
      'name': '水攻击2阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成35伤害', 'cost': 0, 'effect': 'damage_35'},
      'keywords': [],
    },
    {
      'name': '水防御3阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得45护盾', 'cost': 0, 'effect': 'shield_45'},
      'keywords': [],
    },
    {
      'name': '水防御4阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得66护盾', 'cost': 0, 'effect': 'shield_66'},
      'keywords': [],
    },
    {
      'name': '木防御1阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得15护盾', 'cost': 0, 'effect': 'shield_15'},
      'keywords': [],
    },
    {
      'name': '木治疗2阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复36HP', 'cost': 0, 'effect': 'heal_36'},
      'keywords': [],
    },
    {
      'name': '木攻击3阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成45伤害', 'cost': 0, 'effect': 'damage_45'},
      'keywords': [],
    },
    {
      'name': '木防御4阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得61护盾', 'cost': 0, 'effect': 'shield_61'},
      'keywords': [],
    },
    {
      'name': '雷攻击1阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成18伤害', 'cost': 0, 'effect': 'damage_18'},
      'keywords': [],
    },
    {
      'name': '雷防御2阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得31护盾', 'cost': 0, 'effect': 'shield_31'},
      'keywords': [],
    },
    {
      'name': '雷治疗3阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复55HP', 'cost': 0, 'effect': 'heal_55'},
      'keywords': [],
    },
    {
      'name': '雷防御4阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得62护盾', 'cost': 0, 'effect': 'shield_62'},
      'keywords': [],
    },
    {
      'name': '光防御1阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得16护盾', 'cost': 0, 'effect': 'shield_16'},
      'keywords': [],
    },
    {
      'name': '光攻击2阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成38伤害', 'cost': 0, 'effect': 'damage_38'},
      'keywords': [],
    },
    {
      'name': '光攻击3阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成48伤害', 'cost': 0, 'effect': 'damage_48'},
      'keywords': [],
    },
    {
      'name': '光治疗4阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复64HP', 'cost': 0, 'effect': 'heal_64'},
      'keywords': [],
    },
    {
      'name': '暗治疗1阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复16HP', 'cost': 0, 'effect': 'heal_16'},
      'keywords': [],
    },
    {
      'name': '暗攻击2阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成32伤害', 'cost': 0, 'effect': 'damage_32'},
      'keywords': [],
    },
    {
      'name': '暗攻击3阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成47伤害', 'cost': 0, 'effect': 'damage_47'},
      'keywords': [],
    },
    {
      'name': '暗攻击4阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成63伤害', 'cost': 0, 'effect': 'damage_63'},
      'keywords': [],
    },
    {
      'name': '土攻击1阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成22伤害', 'cost': 0, 'effect': 'damage_22'},
      'keywords': [],
    },
    {
      'name': '土治疗2阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复35HP', 'cost': 0, 'effect': 'heal_35'},
      'keywords': [],
    },
    {
      'name': '土防御3阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得47护盾', 'cost': 0, 'effect': 'shield_47'},
      'keywords': [],
    },
    {
      'name': '土治疗4阶', 'type': CardType.spell, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复66HP', 'cost': 0, 'effect': 'heal_66'},
      'keywords': [],
    },
    {
      'name': '火武器', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+3属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '火盾牌', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+6属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '火护符', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'fire', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+9属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '水武器', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+3属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '水盾牌', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+6属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '水护符', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'water', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+9属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '木武器', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+3属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '木盾牌', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+6属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '木护符', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+9属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '雷武器', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+3属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '雷盾牌', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+6属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '雷护符', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'thunder', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+9属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '光武器', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+3属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '光盾牌', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+6属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '光护符', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'light', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+9属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '暗武器', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+3属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '暗盾牌', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+6属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '暗护符', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'dark', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+9属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '土武器', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 1,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+3属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '土盾牌', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+6属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },
    {
      'name': '土护符', 'type': CardType.equip, 'rarity': CardRarity.n,
      'element': 'earth', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '装备', 'desc': '装备时+9属性', 'cost': 0, 'effect': 'equip_buff'},
      'keywords': [],
    },

// R cards count: 77
    {
      'name': '炎狼王', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 2,
      'stats': {'hp': 48, 'atk': 33, 'def': 21, 'spd': 49, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '烈焰虎', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 3,
      'stats': {'hp': 45, 'atk': 50, 'def': 34, 'spd': 45, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '火焰鹰', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 4,
      'stats': {'hp': 70, 'atk': 51, 'def': 33, 'spd': 54, 'effect': 0},
      'skill': {'name': '荆棘', 'desc': '荆棘效果', 'cost': 0, 'effect': '荆棘_passive'},
      'keywords': ['荆棘'],
    },
    {
      'name': '火山龙', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 5,
      'stats': {'hp': 84, 'atk': 64, 'def': 41, 'spd': 46, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '深海巨兽', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 2,
      'stats': {'hp': 38, 'atk': 33, 'def': 21, 'spd': 50, 'effect': 0},
      'skill': {'name': '荆棘', 'desc': '荆棘效果', 'cost': 0, 'effect': '荆棘_passive'},
      'keywords': ['荆棘'],
    },
    {
      'name': '水龙', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 3,
      'stats': {'hp': 46, 'atk': 47, 'def': 32, 'spd': 74, 'effect': 0},
      'skill': {'name': '贯穿', 'desc': '贯穿效果', 'cost': 0, 'effect': '贯穿_passive'},
      'keywords': ['贯穿'],
    },
    {
      'name': '寒冰虎', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 4,
      'stats': {'hp': 68, 'atk': 53, 'def': 43, 'spd': 46, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '海浪妖', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 5,
      'stats': {'hp': 71, 'atk': 67, 'def': 41, 'spd': 59, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '森林之王', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 2,
      'stats': {'hp': 31, 'atk': 25, 'def': 25, 'spd': 74, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '巨木妖', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 60, 'atk': 37, 'def': 26, 'spd': 49, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '翠绿龙', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 4,
      'stats': {'hp': 65, 'atk': 55, 'def': 34, 'spd': 60, 'effect': 0},
      'skill': {'name': '荆棘', 'desc': '荆棘效果', 'cost': 0, 'effect': '荆棘_passive'},
      'keywords': ['荆棘'],
    },
    {
      'name': '树精长老', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 5,
      'stats': {'hp': 88, 'atk': 75, 'def': 51, 'spd': 74, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '雷龙', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 2,
      'stats': {'hp': 44, 'atk': 34, 'def': 20, 'spd': 66, 'effect': 0},
      'skill': {'name': '迅捷', 'desc': '迅捷效果', 'cost': 0, 'effect': '迅捷_passive'},
      'keywords': ['迅捷'],
    },
    {
      'name': '闪电虎', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 3,
      'stats': {'hp': 49, 'atk': 46, 'def': 33, 'spd': 57, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '雷鹰王', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 58, 'atk': 58, 'def': 33, 'spd': 52, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '雷霆巨兽', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 5,
      'stats': {'hp': 82, 'atk': 63, 'def': 45, 'spd': 50, 'effect': 0},
      'skill': {'name': '贯穿', 'desc': '贯穿效果', 'cost': 0, 'effect': '贯穿_passive'},
      'keywords': ['贯穿'],
    },
    {
      'name': '圣光龙', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 2,
      'stats': {'hp': 36, 'atk': 33, 'def': 20, 'spd': 65, 'effect': 0},
      'skill': {'name': '荆棘', 'desc': '荆棘效果', 'cost': 0, 'effect': '荆棘_passive'},
      'keywords': ['荆棘'],
    },
    {
      'name': '炽天使', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 3,
      'stats': {'hp': 59, 'atk': 51, 'def': 24, 'spd': 74, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '圣殿骑士', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 4,
      'stats': {'hp': 62, 'atk': 56, 'def': 44, 'spd': 54, 'effect': 0},
      'skill': {'name': '暴击', 'desc': '暴击效果', 'cost': 0, 'effect': '暴击_passive'},
      'keywords': ['暴击'],
    },
    {
      'name': '光辉虎', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 5,
      'stats': {'hp': 89, 'atk': 69, 'def': 50, 'spd': 63, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '暗黑龙', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 2,
      'stats': {'hp': 33, 'atk': 37, 'def': 17, 'spd': 66, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '夜魔将', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 3,
      'stats': {'hp': 46, 'atk': 37, 'def': 36, 'spd': 47, 'effect': 0},
      'skill': {'name': '荆棘', 'desc': '荆棘效果', 'cost': 0, 'effect': '荆棘_passive'},
      'keywords': ['荆棘'],
    },
    {
      'name': '冥渊虎', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 4,
      'stats': {'hp': 69, 'atk': 63, 'def': 43, 'spd': 48, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '暗影巨兽', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 5,
      'stats': {'hp': 83, 'atk': 61, 'def': 46, 'spd': 52, 'effect': 0},
      'skill': {'name': '贯穿', 'desc': '贯穿效果', 'cost': 0, 'effect': '贯穿_passive'},
      'keywords': ['贯穿'],
    },
    {
      'name': '山岭巨兽', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 2,
      'stats': {'hp': 42, 'atk': 25, 'def': 17, 'spd': 77, 'effect': 0},
      'skill': {'name': '暴击', 'desc': '暴击效果', 'cost': 0, 'effect': '暴击_passive'},
      'keywords': ['暴击'],
    },
    {
      'name': '岩龙王', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 3,
      'stats': {'hp': 43, 'atk': 51, 'def': 33, 'spd': 68, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '大地虎', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 4,
      'stats': {'hp': 72, 'atk': 48, 'def': 44, 'spd': 54, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '石魔将', 'type': CardType.unit, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 5,
      'stats': {'hp': 88, 'atk': 63, 'def': 49, 'spd': 78, 'effect': 0},
      'skill': {'name': '', 'desc': '', 'cost': 0, 'effect': ''},
      'keywords': [],
    },
    {
      'name': '火烈焰弹2阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成55伤害', 'cost': 0, 'effect': 'fireball_55'},
      'keywords': [],
    },
    {
      'name': '火烈焰弹3阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成75伤害', 'cost': 0, 'effect': 'fireball_75'},
      'keywords': [],
    },
    {
      'name': '火护盾术4阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得95护盾', 'cost': 0, 'effect': 'shield_r_95'},
      'keywords': [],
    },
    {
      'name': '火治疗术5阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 5,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复101HP', 'cost': 0, 'effect': 'heal_r_101'},
      'keywords': [],
    },
    {
      'name': '水治疗术2阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复47HP', 'cost': 0, 'effect': 'heal_r_47'},
      'keywords': [],
    },
    {
      'name': '水护盾术3阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得71护盾', 'cost': 0, 'effect': 'shield_r_71'},
      'keywords': [],
    },
    {
      'name': '水反击咒4阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '反伤83', 'cost': 0, 'effect': 'counter_r_83'},
      'keywords': [],
    },
    {
      'name': '水反击咒5阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 5,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '反伤108', 'cost': 0, 'effect': 'counter_r_108'},
      'keywords': [],
    },
    {
      'name': '木护盾术2阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得46护盾', 'cost': 0, 'effect': 'shield_r_46'},
      'keywords': [],
    },
    {
      'name': '木治疗术3阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复69HP', 'cost': 0, 'effect': 'heal_r_69'},
      'keywords': [],
    },
    {
      'name': '木护盾术4阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得80护盾', 'cost': 0, 'effect': 'shield_r_80'},
      'keywords': [],
    },
    {
      'name': '木治疗术5阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 5,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复106HP', 'cost': 0, 'effect': 'heal_r_106'},
      'keywords': [],
    },
    {
      'name': '雷烈焰弹2阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成42伤害', 'cost': 0, 'effect': 'fireball_42'},
      'keywords': [],
    },
    {
      'name': '雷反击咒3阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '反伤68', 'cost': 0, 'effect': 'counter_r_68'},
      'keywords': [],
    },
    {
      'name': '雷护盾术4阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得82护盾', 'cost': 0, 'effect': 'shield_r_82'},
      'keywords': [],
    },
    {
      'name': '雷治疗术5阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 5,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复110HP', 'cost': 0, 'effect': 'heal_r_110'},
      'keywords': [],
    },
    {
      'name': '光护盾术2阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得44护盾', 'cost': 0, 'effect': 'shield_r_44'},
      'keywords': [],
    },
    {
      'name': '光反击咒3阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '反伤66', 'cost': 0, 'effect': 'counter_r_66'},
      'keywords': [],
    },
    {
      'name': '光护盾术4阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得95护盾', 'cost': 0, 'effect': 'shield_r_95'},
      'keywords': [],
    },
    {
      'name': '光反击咒5阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 5,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '反伤101', 'cost': 0, 'effect': 'counter_r_101'},
      'keywords': [],
    },
    {
      'name': '暗反击咒2阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '反伤44', 'cost': 0, 'effect': 'counter_r_44'},
      'keywords': [],
    },
    {
      'name': '暗反击咒3阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '反伤60', 'cost': 0, 'effect': 'counter_r_60'},
      'keywords': [],
    },
    {
      'name': '暗治疗术4阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '恢复93HP', 'cost': 0, 'effect': 'heal_r_93'},
      'keywords': [],
    },
    {
      'name': '暗护盾术5阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 5,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得107护盾', 'cost': 0, 'effect': 'shield_r_107'},
      'keywords': [],
    },
    {
      'name': '土护盾术2阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得43护盾', 'cost': 0, 'effect': 'shield_r_43'},
      'keywords': [],
    },
    {
      'name': '土护盾术3阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得65护盾', 'cost': 0, 'effect': 'shield_r_65'},
      'keywords': [],
    },
    {
      'name': '土烈焰弹4阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '造成91伤害', 'cost': 0, 'effect': 'fireball_91'},
      'keywords': [],
    },
    {
      'name': '土护盾术5阶', 'type': CardType.spell, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 5,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '效果', 'desc': '获得115护盾', 'cost': 0, 'effect': 'shield_r_115'},
      'keywords': [],
    },
    {
      'name': '火精品装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+10属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '火上等装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+15属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '火精良装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'fire', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+20属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '水精品装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+10属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '水上等装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+15属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '水精良装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'water', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+20属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '木精品装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+10属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '木上等装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+15属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '木精良装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'wood', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+20属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '雷精品装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+10属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '雷上等装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+15属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '雷精良装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'thunder', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+20属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '光精品装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+10属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '光上等装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+15属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '光精良装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'light', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+20属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '暗精品装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+10属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '暗上等装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+15属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '暗精良装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'dark', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+20属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '土精品装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 2,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+10属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '土上等装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 3,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+15属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
    {
      'name': '土精良装备', 'type': CardType.equip, 'rarity': CardRarity.r,
      'element': 'earth', 'cost': 4,
      'stats': {'hp': 0, 'atk': 0, 'def': 0, 'spd': 0, 'effect': 0},
      'skill': {'name': '强化', 'desc': '装备时全体+20属性', 'cost': 0, 'effect': 'equip_aura'},
      'keywords': [],
    },
  ];

  // ═══════════════════════════════════════════════════════════════════════
  // 稀有度属性上限
  // ═══════════════════════════════════════════════════════════════════════
  static int getMaxHp(CardRarity r) {
    switch (r) {
      case CardRarity.n: return 300;
      case CardRarity.r: return 500;
      case CardRarity.sr: return 800;
      case CardRarity.ssr: return 1200;
      case CardRarity.ur: return 1800;
    }
  }

  static int getMaxAtk(CardRarity r) {
    switch (r) {
      case CardRarity.n: return 100;
      case CardRarity.r: return 180;
      case CardRarity.sr: return 280;
      case CardRarity.ssr: return 450;
      case CardRarity.ur: return 650;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // 卡组生成
  // ═══════════════════════════════════════════════════════════════════════

  /// 生成一套卡组
  /// [count] 卡牌数量，默认30张
  /// [rarityDist] 稀有度分布，如 {n:0.60, r:0.25, sr:0.10, ssr:0.04, ur:0.01}
  static List<GameCard> generateDeck({
    int count = 30,
    Map<CardRarity, double>? rarityDist,
  }) {
    rarityDist ??= {
      CardRarity.n: 0.60,
      CardRarity.r: 0.25,
      CardRarity.sr: 0.10,
      CardRarity.ssr: 0.04,
      CardRarity.ur: 0.01,
    };

    final cards = <GameCard>[];
    final usedNames = <String>{};

    for (int i = 0; i < count; i++) {
      final rarity = _rollRarity(rarityDist);
      final template = _pickTemplate(rarity, usedNames);
      if (template != null) {
        usedNames.add(template['name']);
        cards.add(_buildCard(template));
      }
    }

    cards.shuffle(_random);
    return cards;
  }

  /// 生成单张卡牌
  static GameCard? generateCard({
    CardRarity? rarity,
    CardType? type,
    String? element,
  }) {
    rarity ??= _rollRarity();
    final templates = CARD_TEMPLATES.where((t) {
      if (rarity != null && t['rarity'] != rarity) return false;
      if (type != null && t['type'] != type) return false;
      if (element != null && t['element'] != element) return false;
      return true;
    }).toList();

    if (templates.isEmpty) return null;
    templates.shuffle(_random);
    return _buildCard(templates.first);
  }

  /// 按主题生成卡组
  /// [theme] 'historical'(历史人物) | 'mythic'(神话生物) | 'elemental'(元素生物)
  static List<GameCard> generateDeckByTheme({
    required String theme,
    int count = 30,
  }) {
    final keywords = {
      'historical': ['刘备', '关羽', '曹操', '诸葛亮', '秦始皇', '武则天', '李世民', '哪吒', '杨戬', '姜子牙'],
      'mythic': ['白虎', '玄武', '青龙', '朱雀', '哪吒', '龙', '九尾', '金刚'],
      'elemental': ['火焰', '水元素', '岩石', '雷电', '光明', '暗影', '风语', '毒藤'],
    };

    final names = keywords[theme] ?? [];
    final templates = CARD_TEMPLATES.where((t) {
      return names.any((n) => (t['name'] as String).contains(n));
    }).toList();

    if (templates.isEmpty) return generateDeck(count: count);

    final cards = <GameCard>[];
    final allCopy = List<Map<String, dynamic>>.from(CARD_TEMPLATES);

    // 60% from theme
    final themeCount = (count * 0.6).round();
    templates.shuffle(_random);
    for (int i = 0; i < themeCount && i < templates.length; i++) {
      cards.add(_buildCard(templates[i]));
    }

    // 40% random
    while (cards.length < count) {
      allCopy.shuffle(_random);
      cards.add(_buildCard(allCopy.first));
    }

    cards.shuffle(_random);
    return cards;
  }

  // ═══════════════════════════════════════════════════════════════════════
  // 内部方法
  // ═══════════════════════════════════════════════════════════════════════

  static CardRarity _rollRarity([Map<CardRarity, double>? dist]) {
    dist ??= {
      CardRarity.n: 0.60,
      CardRarity.r: 0.25,
      CardRarity.sr: 0.10,
      CardRarity.ssr: 0.04,
      CardRarity.ur: 0.01,
    };

    double roll = _random.nextDouble();
    double cumulative = 0;
    for (final entry in dist.entries) {
      cumulative += entry.value;
      if (roll < cumulative) return entry.key;
    }
    return CardRarity.n;
  }

  static Map<String, dynamic>? _pickTemplate(CardRarity rarity, Set<String> usedNames) {
    final candidates = CARD_TEMPLATES
        .where((t) => t['rarity'] == rarity && !usedNames.contains(t['name']))
        .toList();

    if (candidates.isNotEmpty) {
      candidates.shuffle(_random);
      return candidates.first;
    }

    // 允许重复稀有度
    final all = CARD_TEMPLATES.where((t) => t['rarity'] == rarity).toList();
    if (all.isNotEmpty) {
      all.shuffle(_random);
      return all.first;
    }
    return null;
  }

  static GameCard _buildCard(Map<String, dynamic> t) {
    final stats = t['stats'] as Map<String, dynamic>;
    final skill = t['skill'] as Map<String, dynamic>;
    final keywords = (t['keywords'] as List<dynamic>)
        .map((k) => CardKeyword(
              name: k as String,
              description: '',
              points: 0,
            ))
        .toList();

    final cardSkills = skill['name'] != '' && skill['name'] != null
        ? [
            CardSkill(
              id: 'skill_${t['name']}',
              name: skill['name'] as String,
              description: skill['desc'] as String,
              cost: skill['cost'] as int,
              effect: skill['effect'] as String,
            ),
          ]
        : <CardSkill>[];

    return GameCard(
      id: 'gen_${t['name']}_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(9999)}',
      name: t['name'] as String,
      type: t['type'] as CardType,
      rarity: t['rarity'] as CardRarity,
      stats: CardStats(
        cost: t['cost'] as int,
        hp: stats['hp'] as int,
        attack: stats['atk'] as int,
        defense: stats['def'] as int,
        speed: stats['spd'] as int,
        effect: stats['effect'] as int,
      ),
      skills: cardSkills,
      keywords: keywords,
      imageUrl: '',
      createdAt: DateTime.now(),
      isCustom: true,
    );
  }

  /// 获取所有模板（用于调试/展示）
  static List<Map<String, dynamic>> getAllTemplates() => CARD_TEMPLATES;

  /// 获取指定稀有度的模板
  static List<Map<String, dynamic>> getTemplatesByRarity(CardRarity rarity) {
    return CARD_TEMPLATES.where((t) => t['rarity'] == rarity).toList();
  }

  /// 统计各稀有度数量
  static Map<CardRarity, int> countByRarity() {
    final counts = <CardRarity, int>{};
    for (final r in CardRarity.values) {
      counts[r] = CARD_TEMPLATES.where((t) => t['rarity'] == r).length;
    }
    return counts;
  }

  /// 验证卡牌平衡性
  static String? validateCard(GameCard card) {
    final maxHp = getMaxHp(card.rarity);
    final maxAtk = getMaxAtk(card.rarity);
    if (card.stats.hp > maxHp) return '${card.name}: HP超过上限';
    if (card.stats.attack > maxAtk) return '${card.name}: 攻击超过上限';
    return null;
  }
}