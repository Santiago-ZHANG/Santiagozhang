// 16 Cards - 完整卡牌数据
var CD=[
  {id:1,n:'火凤',e:'fire',r:'SSR',c:6,a:95,h:70,ic:'🔥',kw:'暴击·火焰爆发'},
  {id:2,n:'水龙',e:'water',r:'SSR',c:7,a:85,h:90,ic:'🐉',kw:'水之护盾·龙息'},
  {id:3,n:'雷神',e:'thunder',r:'UR',c:8,a:110,h:80,ic:'⚡',kw:'雷鸣·麻痹'},
  {id:4,n:'木灵',e:'wood',r:'SR',c:4,a:60,h:75,ic:'🌿',kw:'荆棘之鞭'},
  {id:5,n:'暗骑士',e:'dark',r:'SR',c:5,a:72,h:65,ic:'🗡️',kw:'暗影·吸血'},
  {id:6,n:'圣光天使',e:'light',r:'SSR',c:6,a:78,h:95,ic:'👼',kw:'治疗·神光'},
  {id:7,n:'岩巨人',e:'earth',r:'R',c:4,a:55,h:100,ic:'🪨',kw:'护盾强化'},
  {id:8,n:'炎狼',e:'fire',r:'R',c:3,a:62,h:52,ic:'🐺',kw:'烈焰爪击'},
  {id:9,n:'冰霜龙',e:'water',r:'SR',c:6,a:70,h:80,ic:'🐲',kw:'冰封吐息'},
  {id:10,n:'暗影刺客',e:'dark',r:'R',c:3,a:68,h:40,ic:'🥷',kw:'背刺·瞬移'},
  {id:11,n:'光之弓手',e:'light',r:'SR',c:4,a:65,h:55,ic:'🏹',kw:'精准射击'},
  {id:12,n:'雷鹰',e:'thunder',r:'R',c:3,a:58,h:48,ic:'🦅',kw:'闪电冲击'},
  {id:13,n:'木精灵',e:'wood',r:'N',c:2,a:35,h:45,ic:'🧚',kw:'治愈术'},
  {id:14,n:'土傀儡',e:'earth',r:'N',c:2,a:30,h:60,ic:'🎭',kw:'土墙'},
  {id:15,n:'火元素',e:'fire',r:'N',c:1,a:28,h:30,ic:'🔥',kw:'火焰弹'},
  {id:16,n:'光耀龙',e:'light',r:'UR',c:9,a:120,h:100,ic:'✨',kw:'圣光审判'}
];
var ST={
  gems:128,wins:0,losses:0,streak:0,
  deck:[CD[0],CD[3],CD[5],CD[8],CD[11],CD[15]],
  achs:{fw:{id:'fw',ic:'🏆',n:'首战告捷',d:'赢首胜',rw:'💎×10',p:0,t:1,unlocked:false},
        w10:{id:'w10',ic:'⚔️',n:'连胜新星',d:'累计10胜',rw:'💎×50',p:0,t:10,unlocked:false},
        ws3:{id:'ws3',ic:'🔥',n:'三连胜',d:'3连胜',rw:'💎×20',p:0,t:3,unlocked:false},
        sch1:{id:'sch1',ic:'📖',n:'桃园之约',d:'完第一章',rw:'限定卡×1',p:0,t:1,unlocked:false},
        dfull:{id:'dfull',ic:'📚',n:'组牌达人',d:'12张卡组',rw:'💎×15',p:0,t:12,unlocked:false},
        em:{id:'em',ic:'⚡',n:'元素大师',d:'7元素各胜1次',rw:'UR卡×1',p:0,t:7,unlocked:false}},
  chap:1,sStep:0,ph:30,eh:30,mana:1,mmana:1,turn:1,pt:true,active:false,
  pField:[[],[],[],[],[]],eField:[[],[],[],[],[]],hand:[],pDeck:[],eDeck:[],sel:null
};
var DLG={1:[{sp:'刘备',tx:'今日我等在此桃园结为异姓兄弟，不求同年同月同日生，但愿同年同月同日死。',ch:[]},{sp:'关羽',tx:'关某虽是一介武夫，但也知忠义二字。今日得遇二位兄长，实乃三生有幸！',ch:[]},{sp:'张飞',tx:'俺也一样！俺也一样！',ch:[]},{sp:'刘备',tx:'罢了，今日起我们便是兄弟。随我共赴国难！',ch:[{t:'匡扶汉室',e:'+10攻击力'},{t:'以退为进',e:'+10防御力'}]}]};
var CHAPS=[{id:1,num:'第一章',tit:'桃园三结义',desc:'刘备关羽张飞桃园结义。',prog:60,unlocked:true},{id:2,num:'第二章',tit:'黄巾之乱',desc:'平定黄巾起义。',prog:30,unlocked:true},{id:3,num:'第三章',tit:'赤壁之战',desc:'孙刘联军大破曹军。',prog:0,unlocked:false},{id:4,num:'第四章',tit:'梁山聚义',desc:'一百零八好汉齐聚。',prog:0,unlocked:false},{id:5,num:'第五章',tit:'官渡之战',desc:'曹操大破袁绍。',prog:0,unlocked:false},{id:6,num:'第六章',tit:'三分天下',desc:'魏蜀吴三国鼎立。',prog:0,unlocked:false}];
var EC={fire:'fi',water:'wt',wood:'wd',thunder:'th',light:'lt',dark:'dk',earth:'et'};
var RC={N:'#9E9E9E',R:'#42A5F5',SR:'#AB47BC',SSR:'#FF9800',UR:'#FFD700'};
