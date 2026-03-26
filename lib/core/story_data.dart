import '../models/card.dart';
import '../models/story.dart';

/// 故事章节数据
/// 所有数值经过平衡调整
class StoryData {
  static const String _imgBase = 'assets/story/';

  /// 获取所有章节
  static List<StoryChapter> getAllChapters() {
    return [
      _chapter1_Taoyuan(),
      _chapter2_Zhiqu(),
      _chapter3_Huoyan(),
      _chapter4_Liangshan(),
      _chapter5_Baiwei(),
      _chapter6_Mingzhu(),
    ];
  }

  /// 第一章：桃园结义（教程章）
  /// 刘备、关羽、张飞相遇，一同对抗黄巾贼
  static StoryChapter _chapter1_Taoyuan() {
    return StoryChapter(
      id: 'ch1_taoyuan',
      title: '桃园豪义',
      subtitle: '第一章 · 相遇',
      description: '东汉末年，黄巾起义。三位英雄在幽州相遇，志同道合，结为异姓兄弟，共同对抗黄巾贼乱。',
      backgroundImage: '${_imgBase}taoyuan.jpg',
      storySource: '三国',
      requiredLevel: 1,
      clearRewards: {
        CardRarity.r: 2,
        CardRarity.n: 5,
      },
      stages: [
        // 关卡1：教程战斗
        StoryStage(
          id: 'ch1_s1',
          chapterId: 'ch1_taoyuan',
          stageNumber: 1,
          title: '初遇猛虎',
          description: '三位英雄初次相遇，正遇猛虎伤人',
          storyText: '''幽州城外，雾气弥漫。

刘备挑着草鞋叫卖，关羽推着小车卖枣，张飞在肉铺前豪饮。

忽然，山林中传来一声虎啸！

一头吊睛白额猛虎窜出，伤及无辜百姓。三位英雄挺身而出，决定联手除害！

「我三人萍水相逢，今日共除此虎，乃是天意！」刘备说道。''',
          enemies: [
            StageEnemy(
              name: '猛虎',
              title: '吊睛白额',
              cardType: CardType.unit,
              rarity: CardRarity.n,
              hp: 80,
              attack: 15,
              defense: 5,
              speed: 12,
              cost: 3,
              keywords: ['突进', '猛扑'],
              deckSize: 5,
              difficulty: 'easy',
              bossSkill: '猛虎扑击：造成150%伤害',
            ),
          ],
          rewards: StageRewards(
            coins: 50,
            exp: 15,
            cardCredits: 3,
          ),
          rules: const StageRules(),
          recommendedPower: 50,
          status: StageStatus.available, // 第一关直接可用
        ),

        // 关卡2：对抗黄巾小兵
        StoryStage(
          id: 'ch1_s2',
          chapterId: 'ch1_taoyuan',
          stageNumber: 2,
          title: '黄巾来袭',
          description: '黄巾起义军进攻村庄，三人组织村民抵抗',
          storyText: '''黄巾军如蝗虫般涌来，烧杀抢掠。

村庄中火光冲天，百姓四散奔逃。刘备振臂高呼：「乡亲们不要怕！我们来保护你们！」

关羽抡起青龙偃月刀，刀光如虹。张飞丈八蛇矛所到之处，敌军纷纷倒下。

然而，黄巾军源源不断涌来……''',
          enemies: [
            StageEnemy(
              name: '黄巾士兵',
              title: '黄巾军先锋',
              cardType: CardType.unit,
              rarity: CardRarity.n,
              hp: 60,
              attack: 12,
              defense: 8,
              speed: 10,
              cost: 2,
              keywords: ['人海'],
              deckSize: 10,
              difficulty: 'easy',
            ),
            StageEnemy(
              name: '黄巾术士',
              title: '黄巾祭司',
              cardType: CardType.spell,
              rarity: CardRarity.r,
              hp: 45,
              attack: 18,
              defense: 5,
              speed: 14,
              cost: 3,
              keywords: ['治疗', '增益'],
              deckSize: 8,
              difficulty: 'normal',
              bossSkill: '符咒治疗：恢复30生命值',
            ),
          ],
          rewards: StageRewards(
            coins: 80,
            exp: 20,
            cardCredits: 5,
          ),
          rules: const StageRules(noShield: true),
          recommendedPower: 120,
        ),

        // 关卡3：对抗程志远
        StoryStage(
          id: 'ch1_s3',
          chapterId: 'ch1_taoyuan',
          stageNumber: 3,
          title: '义激张飞',
          description: '黄巾将领程志远率军来犯，张飞暴怒出击',
          storyText: '''程志远骑在马上，傲然大笑：「一群草莽匹夫，也敢与天公将军作对？」

张飞怒目圆睁，丈八蛇矛一顿：「你这狗贼，看爷爷不把你捅成筛子！」

关羽轻抚长髯，淡然道：「三弟莫急，看我二人如何破敌。」

刘备拔出双股剑，剑指苍穹：「众将士，随我杀敌！」

三人终于正式结为兄弟，誓要荡平黄巾！''',
          enemies: [
            StageEnemy(
              name: '程志远',
              title: '黄巾渠帅',
              cardType: CardType.unit,
              rarity: CardRarity.sr,
              hp: 150,
              attack: 22,
              defense: 15,
              speed: 10,
              cost: 5,
              keywords: ['战吼', '反击'],
              deckSize: 15,
              difficulty: 'boss',
              bossSkill: '战吼：出场时全体友军攻击力+20%',
            ),
            StageEnemy(
              name: '黄巾精锐',
              title: '黄巾卫队',
              cardType: CardType.unit,
              rarity: CardRarity.r,
              hp: 80,
              attack: 15,
              defense: 10,
              speed: 8,
              cost: 3,
              keywords: ['守护'],
              deckSize: 8,
              difficulty: 'normal',
            ),
          ],
          rewards: StageRewards(
            coins: 150,
            exp: 50,
            cardCredits: 8,
            guaranteedRarity: [CardRarity.r],
          ),
          rules: const StageRules(limitedDeck: true, maxDeckSize: 20),
          recommendedPower: 250,
        ),
      ],
    );
  }

  /// 第二章：智取生辰纲（智谋章）
  /// 杨志押送生辰纲，智取七星聚义
  static StoryChapter _chapter2_Zhiqu() {
    return StoryChapter(
      id: 'ch2_zhiqv',
      title: '七星聚义',
      subtitle: '第二章 · 智取',
      description: '北京大名府，杨志奉命押送生辰纲。晁盖、吴用等人设下妙计，智取这笔不义之财。',
      backgroundImage: '${_imgBase}shengchen.jpg',
      storySource: '水浒',
      requiredLevel: 10,
      clearRewards: {
        CardRarity.sr: 1,
        CardRarity.r: 3,
      },
      stages: [
        StoryStage(
          id: 'ch2_s1',
          chapterId: 'ch2_zhiqv',
          stageNumber: 1,
          title: '七星聚会',
          description: '晁盖邀约，刘唐、公孙胜来访',
          storyText: '''东溪村晁盖庄上，七条好汉秘密聚会。

晁盖道：「今有北京大名府梁中书，收刮民脂民膏十万贯金银珠宝，送给蔡京太师。这是不义之财，我们何不取之？」

吴用轻摇羽扇：「我已打探清楚，杨志押送生辰纲，必经黄泥冈。冈上白日鼠白胜可扮卖酒汉，我们用药酒迷倒他们。」

刘唐拍案：「好计！待我前去探路！」''',
          enemies: [
            StageEnemy(
              name: '刘唐',
              title: '赤发鬼',
              cardType: CardType.unit,
              rarity: CardRarity.r,
              hp: 100,
              attack: 20,
              defense: 10,
              speed: 15,
              cost: 4,
              keywords: ['突进', '暴击'],
              deckSize: 12,
              difficulty: 'normal',
            ),
            StageEnemy(
              name: '公孙胜',
              title: '入云龙',
              cardType: CardType.spell,
              rarity: CardRarity.sr,
              hp: 70,
              attack: 28,
              defense: 6,
              speed: 16,
              cost: 5,
              keywords: ['咒术', '连锁'],
              deckSize: 10,
              difficulty: 'hard',
              bossSkill: '天雷：全体敌方受到50点伤害',
            ),
          ],
          rewards: StageRewards(
            coins: 120,
            exp: 35,
            cardCredits: 6,
          ),
          rules: const StageRules(noHealing: true),
          recommendedPower: 280,
        ),

        StoryStage(
          id: 'ch2_s2',
          chapterId: 'ch2_zhiqv',
          stageNumber: 2,
          title: '黄泥冈上',
          description: '杨志押送生辰纲，众人扮作商贩',
          storyText: '''黄泥冈上，烈日当空。

杨志手执朴刀，警惕地注视着四周。十余个军汉挑着担子，汗流浃背。

「前面有人！」杨志警觉道。

只见七人扮作卖枣商人走来，为首正是晁盖：「各位大哥，这大热天，不如来碗酒解解渴？」

白胜挑着酒桶紧随其后：「好酒！好酒！解暑良方！」

杨志喝道：「这酒里莫不是下了药？」''',
          enemies: [
            StageEnemy(
              name: '杨志',
              title: '青面兽',
              cardType: CardType.unit,
              rarity: CardRarity.sr,
              hp: 180,
              attack: 25,
              defense: 18,
              speed: 12,
              cost: 5,
              keywords: ['战斗', '守护', '荆棘'],
              deckSize: 18,
              difficulty: 'hard',
              bossSkill: '刀锋护体：受到伤害-30%',
            ),
            StageEnemy(
              name: '军汉头目',
              title: '杨志部下',
              cardType: CardType.unit,
              rarity: CardRarity.n,
              hp: 70,
              attack: 14,
              defense: 12,
              speed: 8,
              cost: 3,
              keywords: ['协作'],
              deckSize: 10,
              difficulty: 'normal',
            ),
          ],
          rewards: StageRewards(
            coins: 180,
            exp: 45,
            cardCredits: 10,
          ),
          rules: const StageRules(doubleDamage: true),
          recommendedPower: 380,
        ),

        StoryStage(
          id: 'ch2_s3',
          chapterId: 'ch2_zhiqv',
          stageNumber: 3,
          title: '智取成功',
          description: '蒙汗药生效，七雄夺取生辰纲',
          storyText: '''杨志和军汉们喝下酒水，片刻后纷纷倒地。

晁盖一声令下：「动手！」

刘唐、吴用等人一拥而上，将生辰纲装上小车。

杨志在朦胧中醒来，捶胸顿足：「我杨家世代将门，竟中了你们这群贼人的计策！」

晁盖拱手道：「杨制使，这等不义之财，取之无愧。你武艺高强，不如随我们上梁山，共谋大业！」

杨志仰天长叹……''',
          enemies: [
            StageEnemy(
              name: '杨志',
              title: '青面兽（全力）',
              cardType: CardType.unit,
              rarity: CardRarity.sr,
              hp: 250,
              attack: 30,
              defense: 20,
              speed: 14,
              cost: 6,
              keywords: ['战斗', '守护', '荆棘', '必杀'],
              deckSize: 20,
              difficulty: 'boss',
              bossSkill: '杨家刀法：连续攻击2次',
            ),
          ],
          rewards: StageRewards(
            coins: 300,
            exp: 80,
            cardCredits: 15,
            guaranteedRarity: [CardRarity.sr],
          ),
          rules: const StageRules(limitedDeck: true, maxDeckSize: 25),
          recommendedPower: 500,
        ),
      ],
    );
  }

  /// 第三章：火烧赤壁（史诗章）
  static StoryChapter _chapter3_Huoyan() {
    return StoryChapter(
      id: 'ch3_chibi',
      title: '赤壁雄风',
      subtitle: '第三章 · 火攻',
      description: '曹操率八十万大军南下，孙刘联军在赤壁以少胜多，一把火烧尽曹操统一天下之梦。',
      backgroundImage: '${_imgBase}chibi.jpg',
      storySource: '三国',
      requiredLevel: 20,
      clearRewards: {
        CardRarity.ssr: 1,
        CardRarity.sr: 2,
      },
      stages: [
        StoryStage(
          id: 'ch3_s1',
          chapterId: 'ch3_chibi',
          stageNumber: 1,
          title: '舌战群儒',
          description: '诸葛亮只身赴东吴，说服孙权联刘抗曹',
          storyText: '''江东吴郡，文武百官齐聚。

张昭率先发难：「诸葛先生，你主刘备屡战屡败，如今想来联合我们，是想让我们替他挡刀吗？」

诸葛亮羽扇轻摇，微微一笑：「我主刘备虽然兵微将寡，但仁义之名天下皆知。而曹操虽是枭雄，却弑主篡汉，名不正言不顺。」

「况且，江东地利，长江天堑。曹军不习水战，百万大军又有何用？」

群臣哑口无言，孙权拍案而起：「好！我愿与刘豫州共拒曹操！」''',
          enemies: [
            StageEnemy(
              name: '张昭',
              title: '东吴谋士',
              cardType: CardType.spell,
              rarity: CardRarity.sr,
              hp: 90,
              attack: 25,
              defense: 8,
              speed: 18,
              cost: 4,
              keywords: ['辩论', '无效'],
              deckSize: 14,
              difficulty: 'hard',
              bossSkill: '言语攻势：使敌方技能无效',
            ),
            StageEnemy(
              name: '虞翻',
              title: '东吴儒将',
              cardType: CardType.spell,
              rarity: CardRarity.r,
              hp: 75,
              attack: 20,
              defense: 10,
              speed: 14,
              cost: 3,
              keywords: ['反驳'],
              deckSize: 10,
              difficulty: 'normal',
            ),
          ],
          rewards: StageRewards(
            coins: 200,
            exp: 55,
            cardCredits: 10,
          ),
          rules: const StageRules(forcedCardType: 'spell'),
          recommendedPower: 420,
        ),

        StoryStage(
          id: 'ch3_s2',
          chapterId: 'ch3_chibi',
          stageNumber: 2,
          title: '连环计苦肉计',
          description: '周瑜打黄盖，一个愿打一个愿挨',
          storyText: '''周瑜中军帐中，传来一阵杖责声。

黄盖大喊：「我跟你拼了！」

周瑜怒道：「大胆！拖出去斩了！」

诸葛亮在一旁冷笑：「好一出苦肉计。」

周瑜起身，亲自为黄盖解开绑绳：「老将军受委屈了。曹营中有人是我旧识，可为内应。」

黄盖老泪纵横：「都督放心，我必取曹操项上人头！」

夜色中，一艘小船悄悄驶向曹营……''',
          enemies: [
            StageEnemy(
              name: '黄盖',
              title: '东吴老将',
              cardType: CardType.unit,
              rarity: CardRarity.sr,
              hp: 200,
              attack: 26,
              defense: 16,
              speed: 10,
              cost: 5,
              keywords: ['战斗', '献祭', '守护'],
              deckSize: 16,
              difficulty: 'hard',
              bossSkill: '诈降：损失30%生命换取敌人全体中毒',
            ),
          ],
          rewards: StageRewards(
            coins: 250,
            exp: 65,
            cardCredits: 12,
          ),
          rules: const StageRules(noShield: true),
          recommendedPower: 550,
        ),

        StoryStage(
          id: 'ch3_s3',
          chapterId: 'ch3_chibi',
          stageNumber: 3,
          title: '火烧赤壁',
          description: '东南风起，火船冲入曹营',
          storyText: '''夜半三更，东南风起。

黄盖率十余艘火船，满载引火之物，顺风疾驰。

曹军水寨连成一片，浑然不知大难临头。

「放箭！」黄盖一声令下，火箭齐发。

火船撞入曹军船阵，瞬间火光冲天！曹操八十万大军土崩瓦解。

周瑜站在山头，羽扇轻摇：「万事俱备，只欠东风。如今东风已到，大事成矣！」

曹操败走华容道，仰天长叹：「郭奉孝若在，不使孤至此！」''',
          enemies: [
            StageEnemy(
              name: '曹操',
              title: '魏武之雄',
              cardType: CardType.unit,
              rarity: CardRarity.ssr,
              hp: 400,
              attack: 35,
              defense: 25,
              speed: 12,
              cost: 8,
              keywords: ['领导', '战术', '连锁', '必杀'],
              deckSize: 30,
              difficulty: 'boss',
              bossSkill: '魏武之威：每回合开始恢复20生命，全体友军攻+15%',
            ),
            StageEnemy(
              name: '张辽',
              title: '五子良将',
              cardType: CardType.unit,
              rarity: CardRarity.sr,
              hp: 180,
              attack: 28,
              defense: 14,
              speed: 16,
              cost: 5,
              keywords: ['突进', '闪避'],
              deckSize: 14,
              difficulty: 'hard',
            ),
          ],
          rewards: StageRewards(
            coins: 500,
            exp: 150,
            cardCredits: 25,
            guaranteedRarity: [CardRarity.ssr],
          ),
          rules: const StageRules(limitedDeck: true, maxDeckSize: 30),
          recommendedPower: 900,
        ),
      ],
    );
  }

  /// 第四章：梁山好汉（群像章）
  static StoryChapter _chapter4_Liangshan() {
    return StoryChapter(
      id: 'ch4_liangshan',
      title: '替天行道',
      subtitle: '第四章 · 聚义',
      description: '一百单八将齐聚梁山，替天行道，除暴安良。官军屡次征讨，梁山好汉皆一一化解。',
      backgroundImage: '${_imgBase}liangshan.jpg',
      storySource: '水浒',
      requiredLevel: 30,
      clearRewards: {
        CardRarity.ssr: 2,
        CardRarity.sr: 3,
      },
      stages: [
        StoryStage(
          id: 'ch4_s1',
          chapterId: 'ch4_liangshan',
          stageNumber: 1,
          title: '林冲落草',
          description: '豹子头林冲，风雪山神庙，杀死高衙内',
          storyText: '''风雪交加之夜，山神庙中。

林冲蜷缩在破旧的庙宇里，独自饮酒。高衙内派人放火烧了草料场，欲置他于死地。

林冲猛然惊醒，透过火光看到了仇人的身影。

「高俅老贼！欺我太甚！」

林冲抄起花枪，冲入风雪之中……

次日清晨，众人发现高衙内已死在枪下。林冲踏上了前往梁山的道路。''',
          enemies: [
            StageEnemy(
              name: '林冲',
              title: '豹子头',
              cardType: CardType.unit,
              rarity: CardRarity.ssr,
              hp: 320,
              attack: 32,
              defense: 20,
              speed: 18,
              cost: 6,
              keywords: ['战斗', '突进', '必杀', '贯穿'],
              deckSize: 22,
              difficulty: 'boss',
              bossSkill: '暴雨梨花枪：连续攻击3次，每次伤害递增',
            ),
            StageEnemy(
              name: '高衙内',
              title: '高俅之子',
              cardType: CardType.unit,
              rarity: CardRarity.n,
              hp: 60,
              attack: 8,
              defense: 15,
              speed: 6,
              cost: 2,
              keywords: ['仗势'],
              deckSize: 6,
              difficulty: 'easy',
            ),
          ],
          rewards: StageRewards(
            coins: 350,
            exp: 100,
            cardCredits: 18,
          ),
          rules: const StageRules(noShield: true),
          recommendedPower: 750,
        ),

        StoryStage(
          id: 'ch4_s2',
          chapterId: 'ch4_liangshan',
          stageNumber: 2,
          title: '武松打虎',
          description: '景阳冈上，武松徒手搏虎',
          storyText: '''三碗不过冈，武松连饮十八碗。

酒家劝道：「冈上有老虎，伤人性命，客官还是等明日再过吧。」

武松笑道：「我便要看看，这老虎有几颗脑袋！」

夜上景阳冈，酒意上涌。正要躺下歇息，忽见一阵狂风袭来——一只吊睛白额猛虎猛然扑出！

武松一闪，揪住老虎顶花皮，拳头如雨点般落下……

天明时分，武松打虎的消息传遍阳谷县，人人称颂。''',
          enemies: [
            StageEnemy(
              name: '猛虎',
              title: '景阳冈之王',
              cardType: CardType.unit,
              rarity: CardRarity.ssr,
              hp: 500,
              attack: 40,
              defense: 10,
              speed: 22,
              cost: 7,
              keywords: ['猛扑', '荆棘', '追击', '贯通'],
              deckSize: 25,
              difficulty: 'boss',
              bossSkill: '猛虎三扑：第一、二、三次攻击伤害递增50%',
            ),
          ],
          rewards: StageRewards(
            coins: 450,
            exp: 130,
            cardCredits: 22,
            guaranteedRarity: [CardRarity.sr],
          ),
          rules: const StageRules(doubleDamage: true),
          recommendedPower: 950,
        ),

        StoryStage(
          id: 'ch4_s3',
          chapterId: 'ch4_liangshan',
          stageNumber: 3,
          title: '梁山英雄会',
          description: '一百单八将排座次，聚义厅前宣誓言',
          storyText: '''忠义堂前，红绸招展。

一百单八将齐聚，分坐108把交椅。

宋江起身，朗声道：「众兄弟，我们虽然落草，但替天行道之心不变。今日梁山英雄会，共商大事！」

卢俊义、吴用、公孙胜分坐两侧。

关胜、林冲、秦明等武将威风凛凛。

鲁智深倒拔垂杨柳，武松赤手打虎。

燕青机智过人，时迁妙手空空。

宋江仰望忠义堂匾额，沉声道：「愿吾等兄弟，生死与共，永不相负！」

众好汉齐声应和：「替天行道！替天行道！」''',
          enemies: [
            StageEnemy(
              name: '宋江',
              title: '呼保义',
              cardType: CardType.unit,
              rarity: CardRarity.ur,
              hp: 600,
              attack: 38,
              defense: 28,
              speed: 14,
              cost: 9,
              keywords: ['领导', '战术', '墓效', '苏生', '连锁'],
              deckSize: 35,
              difficulty: 'boss',
              bossSkill: '及时雨：每3回合，全员恢复50%生命并清除负面状态',
            ),
            StageEnemy(
              name: '吴用',
              title: '智多星',
              cardType: CardType.spell,
              rarity: CardRarity.ssr,
              hp: 200,
              attack: 45,
              defense: 8,
              speed: 20,
              cost: 6,
              keywords: ['计谋', '封印', '无效', '连锁'],
              deckSize: 18,
              difficulty: 'hard',
              bossSkill: '十面埋伏：使敌方无法使用技能2回合',
            ),
          ],
          rewards: StageRewards(
            coins: 800,
            exp: 250,
            cardCredits: 40,
            guaranteedRarity: [CardRarity.ssr, CardRarity.ssr],
          ),
          rules: const StageRules(limitedDeck: true, maxDeckSize: 30),
          recommendedPower: 1400,
        ),
      ],
    );
  }

  /// 第五章：白虎试炼（试炼章）
  static StoryChapter _chapter5_Baiwei() {
    return StoryChapter(
      id: 'ch5_baiwei',
      title: '白虎试炼',
      subtitle: '第五章 · 试炼',
      description: '神秘的白虎试炼降临，只有真正的强者才能通过。击败四方神兽，获得白虎之力。',
      backgroundImage: '${_imgBase}baiwei.jpg',
      storySource: '原创',
      requiredLevel: 40,
      clearRewards: {
        CardRarity.ur: 1,
        CardRarity.ssr: 2,
      },
      stages: [
        StoryStage(
          id: 'ch5_s1',
          chapterId: 'ch5_baiwei',
          stageNumber: 1,
          title: '青龙之怒',
          description: '东方的守护神青龙苏醒，考验挑战者',
          storyText: '''东方云海，青龙苏醒。

「渺小的人类，你为何闯入我的领地？」

青龙之声如雷霆万钧，天空电闪雷鸣。

「我乃四方神兽之青龙，掌管春风化雨。你若要通过试炼，必须展现出足以令我认可的力量！」

青龙腾云驾雾，鳞片闪耀，口吐水火风暴。

挑战者深吸一口气：「来吧！」''',
          enemies: [
            StageEnemy(
              name: '青龙',
              title: '东方守护神',
              cardType: CardType.unit,
              rarity: CardRarity.ur,
              hp: 800,
              attack: 50,
              defense: 30,
              speed: 25,
              cost: 10,
              keywords: ['水属性', '雷属性', '龙族', '苏生', '领导', '贯穿', '强化'],
              deckSize: 40,
              difficulty: 'boss',
              bossSkill: '龙卷风雷：攻击全体敌人，并恢复自身生命',
            ),
          ],
          rewards: StageRewards(
            coins: 600,
            exp: 200,
            cardCredits: 30,
          ),
          rules: const StageRules(limitedDeck: true, maxDeckSize: 30),
          recommendedPower: 1600,
        ),

        StoryStage(
          id: 'ch5_s2',
          chapterId: 'ch5_baiwei',
          stageNumber: 2,
          title: '朱雀之焰',
          description: '南方的炽热神兽朱雀，焚尽一切虚伪',
          storyText: '''南方火山，朱雀浴火重生。

「欢迎来到朱雀的领域。」

朱雀展开双翼，羽如烈焰，鸣声如凤鸣九天。

「我能感受到你心中燃烧的渴望。但在这炽热之地，唯有真正的热情才能通过。」

朱雀鸣叫一声，火焰化作千万只火凤席卷而来。

「展现你的决心吧，挑战者！」''',
          enemies: [
            StageEnemy(
              name: '朱雀',
              title: '南方守护神',
              cardType: CardType.unit,
              rarity: CardRarity.ur,
              hp: 700,
              attack: 60,
              defense: 20,
              speed: 30,
              cost: 10,
              keywords: ['火属性', '凤凰', '复苏', '暴击', '必杀', '连锁'],
              deckSize: 40,
              difficulty: 'boss',
              bossSkill: '涅槃之火：死亡时以50%生命复苏，并造成全屏火焰伤害',
            ),
          ],
          rewards: StageRewards(
            coins: 700,
            exp: 220,
            cardCredits: 35,
          ),
          rules: const StageRules(doubleDamage: true, noHealing: true),
          recommendedPower: 1800,
        ),

        StoryStage(
          id: 'ch5_s3',
          chapterId: 'ch5_baiwei',
          stageNumber: 3,
          title: '白虎降临',
          description: '四方神兽齐聚，白虎之力觉醒',
          storyText: '''白虎圣殿，四方响应。

青龙、朱雀、玄武齐齐现身，向中央的白色巨虎行礼。

白虎缓缓睁开眼睛，金色瞳孔如日月星辰。

「人类的挑战者，你通过了三神的考验。如今，只剩下我——白虎。」

白虎之力加诸于挑战者身上，一股磅礴力量涌入体内。

「你已证明了自己的实力。从今日起，你便是白虎的传承者，四方神兽之力将与你同在！」

白虎化作一道白光，融入挑战者体内……''',
          enemies: [
            StageEnemy(
              name: '白虎',
              title: '西方守护神·本体',
              cardType: CardType.unit,
              rarity: CardRarity.ur,
              hp: 1200,
              attack: 55,
              defense: 35,
              speed: 28,
              cost: 10,
              keywords: ['金属性', '虎族', '领导', '战术', '献祭', '灵祭召唤', '墓效', '苏生', '除外', '无效', '贯穿', '必杀'],
              deckSize: 50,
              difficulty: 'boss',
              bossSkill: '白虎神咒：立即清除战场，召唤2个高阶灵影',
            ),
          ],
          rewards: StageRewards(
            coins: 1000,
            exp: 300,
            cardCredits: 50,
            guaranteedRarity: [CardRarity.ur],
          ),
          rules: const StageRules(
            limitedDeck: true,
            maxDeckSize: 30,
            extraCondition: '击败白虎即可通关，无论剩余生命',
          ),
          recommendedPower: 2200,
        ),
      ],
    );
  }

  /// 第六章：明珠归来（大结局）
  static StoryChapter _chapter6_Mingzhu() {
    return StoryChapter(
      id: 'ch6_mingzhu',
      title: '明珠归来',
      subtitle: '第六章 · 结局',
      description: '传说中有一颗上古明珠，蕴含改天换地的力量。各方势力为争夺它而展开最终决战。',
      backgroundImage: '${_imgBase}mingzhu.jpg',
      storySource: '原创',
      requiredLevel: 50,
      clearRewards: {
        CardRarity.ur: 2,
        CardRarity.ssr: 3,
      },
      stages: [
        StoryStage(
          id: 'ch6_s1',
          chapterId: 'ch6_mingzhu',
          stageNumber: 1,
          title: '暗潮涌动',
          description: '神秘势力蠢蠢欲动，明珠争夺拉开序幕',
          storyText: '''世间流传着一个传说：上古时期，女娲补天遗留一颗七彩明珠，蕴含毁天灭地的力量。

千年来，无数英雄为其折腰。如今，封印松动，明珠即将现世。

各方势力闻风而动：

曹操帐下司马懿冷笑：「此物当归大魏。」

孙权麾下周瑜叹息：「明珠配美人，可惜……」

梁山宋江握紧双拳：「此乃天意，我必取之！」

而你，作为被命运选中的卡牌大师，踏上了寻找明珠的旅途……''',
          enemies: [
            StageEnemy(
              name: '司马懿',
              title: '冢虎',
              cardType: CardType.spell,
              rarity: CardRarity.ur,
              hp: 500,
              attack: 48,
              defense: 25,
              speed: 16,
              cost: 9,
              keywords: ['谋略', '无效', '封印', '连锁', '墓效', '除外'],
              deckSize: 40,
              difficulty: 'boss',
              bossSkill: '鹰视狼顾：使所有敌方效果持续3回合无效',
            ),
            StageEnemy(
              name: '曹仁',
              title: '天人之勇',
              cardType: CardType.unit,
              rarity: CardRarity.ssr,
              hp: 400,
              attack: 40,
              defense: 35,
              speed: 12,
              cost: 7,
              keywords: ['守护', '荆棘', '永续'],
              deckSize: 25,
              difficulty: 'hard',
            ),
          ],
          rewards: StageRewards(
            coins: 800,
            exp: 250,
            cardCredits: 40,
          ),
          rules: const StageRules(noShield: true),
          recommendedPower: 2000,
        ),

        StoryStage(
          id: 'ch6_s2',
          chapterId: 'ch6_mingzhu',
          stageNumber: 2,
          title: '群雄争霸',
          description: '各方霸主汇聚，明珠归属即将揭晓',
          storyText: '''明珠出世，光芒万丈。

四方霸主齐聚一堂：

蜀汉诸葛亮轻摇羽扇：「亮夜观天象，此物与我主有缘。」

东吴吕蒙沉吟：「都督不在，蒙代劳便是。」

梁山武松握紧双拳：「谁敢与俺一战！」

突然，明珠爆发出耀眼光芒，化作一道门户——

门户之中，隐约可见一尊上古战神的虚影。

「唯有真正的胜者，方能获得明珠之力！」

群雄闻言，纷纷拔剑……''',
          enemies: [
            StageEnemy(
              name: '吕布',
              title: '飞将·战神',
              cardType: CardType.unit,
              rarity: CardRarity.ur,
              hp: 900,
              attack: 65,
              defense: 30,
              speed: 32,
              cost: 10,
              keywords: ['飞将', '无双', '必杀', '突进', '贯穿', '战吼', '复苏'],
              deckSize: 45,
              difficulty: 'boss',
              bossSkill: '天下无双：连续攻击5次，每次伤害递增，并无视防御',
            ),
          ],
          rewards: StageRewards(
            coins: 1000,
            exp: 300,
            cardCredits: 50,
            guaranteedRarity: [CardRarity.ur],
          ),
          rules: const StageRules(limitedDeck: true, maxDeckSize: 35),
          recommendedPower: 2500,
        ),

        StoryStage(
          id: 'ch6_s3',
          chapterId: 'ch6_mingzhu',
          stageNumber: 3,
          title: '明珠之战',
          description: '最终决战，明珠之力觉醒',
          storyText: '''明珠悬浮于虚空之中，光芒流转不定。

你站在最后的神殿之中，面对着最后的守护者——上古战魂。

「人类，你历经千辛万苦，终于来到了这里。」

战魂的声音苍老而威严。

「但要获得明珠之力，你必须证明——你不仅仅是为了力量而来。」

明珠忽然爆发，七彩光芒笼罩整个空间。

「告诉我，你的卡牌之道，究竟为何？」

你凝视着明珠，沉声答道：「我的卡牌之道，是守护，是羁绊，是与伙伴们共同战斗的信念！」

明珠闻言，光芒大盛——''',
          enemies: [
            StageEnemy(
              name: '上古战魂',
              title: '明珠守护者',
              cardType: CardType.unit,
              rarity: CardRarity.ur,
              hp: 1500,
              attack: 60,
              defense: 40,
              speed: 25,
              cost: 10,
              keywords: ['永恒', '不灭', '领导', '战术', '献祭', '灵祭召唤', '墓效', '苏生', '除外', '无效', '连锁', '贯穿', '必杀', '强化', '弱化', '吸收'],
              deckSize: 60,
              difficulty: 'boss',
              bossSkill: '明珠共鸣：每回合随机发动一种效果：恢复/攻击全体/复活/除外',
            ),
          ],
          rewards: StageRewards(
            coins: 2000,
            exp: 500,
            cardCredits: 80,
            guaranteedRarity: [CardRarity.ur, CardRarity.ur],
          ),
          rules: const StageRules(
            limitedDeck: true,
            maxDeckSize: 30,
          ),
          recommendedPower: 3500,
        ),
      ],
    );
  }
}