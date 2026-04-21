
// ─── GAME DATA ───────────────────────────────────────────────
const ELEMENTS={fire:'🔥',water:'💧',wood:'🌿',thunder:'⚡',light:'✨',dark:'🌑',earth:'🪨'};
const RARE_COLORS={N:'#9E9E9E',R:'#4CAF50',SR:'#2196F3',SSR:'#9C27B0',UR:'#FF9800'};
const RARE_ORDER=['N','R','SR','SSR','UR'];
const ALL_CARDS=[
{id:1,name:'关羽',element:'wood',cost:5,atk:1200,hp:1400,spd:22,rare:'UR',desc:'青龙偃月刀，斩尽一切敌',tags:['暴击+20%','护盾'],emoji:'⚔️'},
{id:2,name:'刘备',element:'light',cost:4,atk:800,hp:1600,spd:18,rare:'UR',desc:'以德服人，众望所归',tags:['治疗','团队增益'],emoji:'👑'},
{id:3,name:'张飞',element:'fire',cost:4,atk:1400,hp:1000,spd:30,rare:'SR',desc:'一声吼退百万军',tags:['先攻','撕裂'],emoji:'🔥'},
{id:4,name:'曹操',element:'dark',cost:6,atk:1100,hp:1300,spd:20,rare:'UR',desc:'乱世奸雄，挟天子以令诸侯',tags:['沉默','削弱'],emoji:'🗡️'},
{id:5,name:'诸葛亮',element:'thunder',cost:7,atk:600,hp:1000,spd:15,rare:'UR',desc:'借东风火烧连营',tags:['法术增强','控制'],emoji:'📿'},
{id:6,name:'周瑜',element:'fire',cost:5,atk:1000,hp:900,spd:28,rare:'SSR',desc:'雄姿英发，谈笑间樯橹灰飞烟灭',tags:['火烧','群体伤害'],emoji:'🔥'},
{id:7,name:'黄忠',element:'earth',cost:3,atk:900,hp:700,spd:25,rare:'SR',desc:'老当益壮，百步穿杨',tags:['远程','精准'],emoji:'🏹'},
{id:8,name:'马超',element:'earth',cost:4,atk:1100,hp:800,spd:32,rare:'SR',desc:'西凉铁骑，天下无敌',tags:['冲锋','追击'],emoji:'🐎'},
{id:9,name:'赵云',element:'water',cost:4,atk:1000,hp:900,spd:35,rare:'SSR',desc:'常山赵子龙，七进七出',tags:['闪避','连击'],emoji:'⚡'},
{id:10,name:'吕布',element:'fire',cost:6,atk:1600,hp:1000,spd:25,rare:'SSR',desc:'人中吕布，马中赤兔',tags:['无双','反伤'],emoji:'🔥'},
{id:11,name:'貂蝉',element:'dark',cost:3,atk:400,hp:800,spd:20,rare:'SR',desc:'闭月羞花，沉鱼落雁',tags:['魅惑','干扰'],emoji:'🌙'},
{id:12,name:'典韦',element:'earth',cost:5,atk:1300,hp:1200,spd:18,rare:'SR',desc:'古之恶来，护卫主公',tags:['护卫','反伤'],emoji:'🪓'},
{id:13,name:'许褚',element:'earth',cost:4,atk:1100,hp:1300,spd:15,rare:'R',desc:'虎痴大将，忠心护主',tags:['护卫'],emoji:'🛡️'},
{id:14,name:'张辽',element:'water',cost:4,atk:900,hp:1000,spd:28,rare:'R',desc:'威震逍遥津，百战百胜',tags:['突击','减速'],emoji:'🌊'},
{id:15,name:'甘宁',element:'water',cost:3,atk:700,hp:600,spd:30,rare:'R',desc:'锦帆贼，夜袭敌营',tags:['夜袭','暴击'],emoji:'🌊'},
{id:16,name:'太史慈',element:'thunder',cost:3,atk:750,hp:650,spd:26,rare:'R',desc:'东吴名将，剑术无双',tags:['连击'],emoji:'⚡'},
{id:17,name:'周泰',element:'earth',cost:3,atk:600,hp:1100,spd:16,rare:'R',desc:'浴血奋战，不死将军',tags:['复苏','护盾'],emoji:'🪨'},
{id:18,name:'魏延',element:'fire',cost:4,atk:950,hp:850,spd:24,rare:'R',desc:'蜀汉上将，子午谷奇谋',tags:['奇袭'],emoji:'🔥'},
{id:19,name:'姜维',element:'thunder',cost:5,atk:850,hp:1100,spd:22,rare:'SSR',desc:'天水麒麟儿，继承孔明之志',tags:['传承','团队增益'],emoji:'⚡'},
{id:20,name:'庞统',element:'dark',cost:5,atk:700,hp:900,spd:18,rare:'SSR',desc:'凤雏先生，连环计破董卓',tags:['连环','控制'],emoji:'🌑'},
{id:21,name:'法正',element:'light',cost:3,atk:500,hp:700,spd:20,rare:'R',desc:'蜀汉谋主，奇谋百出',tags:['辅助','增益'],emoji:'✨'},
{id:22,name:'徐晃',element:'earth',cost:4,atk:850,hp:1100,spd:20,rare:'R',desc:'曹营名将，坚守阵地',tags:['防御','护盾'],emoji:'🛡️'},
{id:23,name:'文丑',element:'thunder',cost:5,atk:1150,hp:1050,spd:24,rare:'SR',desc:'河北四庭柱，威震八方',tags:['压制'],emoji:'⚡'},
{id:24,name:'颜良',element:'fire',cost:5,atk:1200,hp:1000,spd:22,rare:'SR',desc:'袁绍麾下猛将，所向披靡',tags:['强攻'],emoji:'🔥'},
{id:25,name:'公孙瓒',element:'light',cost:3,atk:700,hp:650,spd:28,rare:'R',desc:'白马义从，北平太守',tags:['冲锋'],emoji:'🐎'},
{id:26,name:'袁绍',element:'dark',cost:6,atk:900,hp:1400,spd:14,rare:'SR',desc:'四世三公，兵多将广',tags:['资源'],emoji:'👑'},
{id:27,name:'董卓',element:'fire',cost:6,atk:1000,hp:1500,spd:10,rare:'SR',desc:'挟天子以令诸侯，残暴不仁',tags:['压制','削弱'],emoji:'💀'},
{id:28,name:'华雄',element:'earth',cost:4,atk:1000,hp:900,spd:20,rare:'R',desc:'关西猛将，耀武扬威',tags:['强攻'],emoji:'⚔️'},
{id:29,name:'纪灵',element:'earth',cost:4,atk:900,hp:1000,spd:18,rare:'R',desc:'袁术麾下第一猛将',tags:['防御'],emoji:'🛡️'},
{id:30,name:'陈宫',element:'thunder',cost:4,atk:400,hp:800,spd:16,rare:'SR',desc:'足智多谋，辅佐吕布',tags:['计谋','反制'],emoji:'📜'},
{id:31,name:'高顺',element:'fire',cost:4,atk:950,hp:800,spd:22,rare:'R',desc:'陷阵营统帅，攻无不克',tags:['突击'],emoji:'🔥'},
{id:32,name:'张任',element:'thunder',cost:4,atk:880,hp:920,spd:21,rare:'R',desc:'刘璋麾下名将，箭法如神',tags:['精准','控制'],emoji:'🏹'},
{id:33,name:'泠苞',element:'water',cost:3,atk:650,hp:620,spd:24,rare:'N',desc:'西凉军将领',tags:[],emoji:'🌊'},
{id:34,name:'邓贤',element:'earth',cost:2,atk:450,hp:500,spd:20,rare:'N',desc:'蜀中将领',tags:[],emoji:'🪨'},
{id:35,name:'李严',element:'earth',cost:4,atk:780,hp:950,spd:18,rare:'R',desc:'蜀汉重臣，能文能武',tags:['双重'],emoji:'📜'},
{id:36,name:'法正',element:'light',cost:4,atk:550,hp:750,spd:19,rare:'R',desc:'谋主之才，奇计频出',tags:['计谋'],emoji:'✨'},
{id:37,name:'简雍',element:'light',cost:2,atk:300,hp:500,spd:15,rare:'N',desc:'蜀汉外交官',tags:['外交'],emoji:'✨'},
{id:38,name:'孙乾',element:'light',cost:2,atk:280,hp:480,spd:14,rare:'N',desc:'蜀汉说客',tags:['外交'],emoji:'✨'},
{id:39,name:'伊籍',element:'thunder',cost:3,atk:400,hp:600,spd:17,rare:'N',desc:'蜀汉学士，机敏过人',tags:['机敏'],emoji:'📜'},
{id:40,name:'秦宓',element:'water',cost:3,atk:380,hp:580,spd:16,rare:'N',desc:'天辩之士',tags:['辩才'],emoji:'💧'},
{id:41,name:'张松',element:'dark',cost:3,atk:420,hp:560,spd:22,rare:'N',desc:'西川别驾，暗献地图',tags:['间谍'],emoji:'🗺️'},
{id:42,name:'黄权',element:'thunder',cost:4,atk:680,hp:820,spd:18,rare:'R',desc:'蜀汉谏臣，忠义无双',tags:['忠谏'],emoji:'📜'},
{id:43,name:'王平',element:'earth',cost:3,atk:620,hp:700,spd:20,rare:'N',desc:'蜀汉名将，镇守汉中',tags:['防御'],emoji:'🪨'},
{id:44,name:'马谡',element:'thunder',cost:4,atk:580,hp:680,spd:24,rare:'R',desc:'言过其实，纸上谈兵',tags:['谋略'],emoji:'📖'},
{id:45,name:'关平',element:'wood',cost:4,atk:800,hp:900,spd:23,rare:'R',desc:'关羽之子，英勇善战',tags:['护卫'],emoji:'⚔️'},
{id:46,name:'关兴',element:'light',cost:3,atk:720,hp:650,spd:26,rare:'R',desc:'关羽次子，少有英名',tags:['突击'],emoji:'✨'},
{id:47,name:'张苞',element:'fire',cost:3,atk:760,hp:600,spd:28,rare:'R',desc:'张飞之子，骁勇异常',tags:['冲锋'],emoji:'🔥'},
];
const ACHIEVEMENTS=[
{id:1,name:'初出茅庐',desc:'赢得第一场战斗',reward:'+50',icon:'⚔️'},{id:2,name:'连胜勇者',desc:'取得5连胜',reward:'+100',icon:'🔥'},
{id:3,name:'百战百胜',desc:'累计赢得10场战斗',reward:'+200',icon:'🏆'},{id:4,name:'收集家',desc:'收集50张不同卡牌',reward:'限定卡框',icon:'🎴'},
{id:5,name:'桃园之魂',desc:'使用刘备关羽张飞赢得战斗',reward:'刘备·少年版',icon:'👑'},{id:6,name:'全力一击',desc:'使用全力一击获胜',reward:'+100',icon:'⚡'},
{id:7,name:'精英猎手',desc:'击败10个精英敌人',reward:'+100',icon:'🎯'},{id:8,name:'传说之路',desc:'获得10张UR卡牌',reward:'限定立绘',icon:'✨'},
{id:9,name:'卡组大师',desc:'创建5个不同卡组',reward:'+200',icon:'📚'},{id:10,name:'剧情通关',desc:'完成第一章剧情',reward:'+100',icon:'📖'},
{id:11,name:'无伤通关',desc:'满血状态获胜',reward:'+150',icon:'💚'},{id:12,name:'绝境逆转',desc:'HP低于20%时获胜',reward:'+200',icon:'🌟'},
{id:13,name:'元素大师',desc:'使用7种元素各赢1次',reward:'+150',icon:'🎨'},{id:14,name:'段位新星',desc:'达到白银段位',reward:'卡背·星辰',icon:'⭐'},
{id:15,name:'钻石之心',desc:'达到钻石段位',reward:'卡背·钻石',icon:'💎'},{id:16,name:'大师之巅',desc:'达到大师段位',reward:'称号·大师',icon:'👑'},
{id:17,name:'每日活跃',desc:'完成每日任务',reward:'+30',icon:'📅'},{id:18,name:'周常完成',desc:'完成每周任务',reward:'+100',icon:'📆'},
{id:19,name:'首充礼包',desc:'完成第一次充值',reward:'限定卡·貂蝉',icon:'💰'},{id:20,name:'月卡贵族',desc:'购买月卡',reward:'卡框·月卡专属',icon:'🌙'},
{id:21,name:'战令先锋',desc:'购买战令',reward:'战令专属卡·张角',icon:'📜'},{id:22,name:'分享达人',desc:'分享战斗截图5次',reward:'+50',icon:'📤'},
{id:23,name:'十连首抽',desc:'进行第一次十连召唤',reward:'+150',icon:'📦'},{id:24,name:'全成就',desc:'解锁所有其他成就',reward:'称号·传说',icon:'🏅'},
];
const STORY={
ch1:[{speaker:'刘备',avatar:'👤',text:'二位贤弟，今日我们三人相遇于此，实乃天意。'},{speaker:'关羽',avatar:'⚔️',text:'大哥说得是。我关某漂泊半生，今日终于得遇明主。'},{speaker:'张飞',avatar:'🔥',text:'俺也一样！俺也一样！'},{speaker:'刘备',avatar:'👤',text:'前方一片桃林，花开正盛。不如就在此处结为异姓兄弟如何？',choices:[{text:'正合我意！',next:0,effect:'+5%蜀国卡攻击'},{text:'需从长计议',next:1,effect:'+5%蜀国卡生命'}]},{speaker:'刘备',avatar:'👤',text:'今日起，我们三人同心协力，匡扶汉室，共创大业！'},{speaker:'关羽',avatar:'⚔️',text:'不求同年同月同日生，只愿同年同月同日死。'},{speaker:'张飞',avatar:'🔥',text:'俺也一样！'},{speaker:'关羽',avatar:'⚔️',text:'大哥，三弟，我们今日结义，当同生共死，永不相负！'},{speaker:'张飞',avatar:'🔥',text:'俺张飞发誓，此生追随二位兄长，若违此誓，天打雷劈！'},{speaker:'刘备',avatar:'👤',text:'好！有二位贤弟相助，何愁汉室不兴，天下不定！'}],
ch3:[{speaker:'周瑜',avatar:'🔥',text:'只需三日，便可借得东风，届时火烧曹军，定能取胜！'},{speaker:'诸葛亮',avatar:'📿',text:'公瑾莫急，我已设坛祭风，只待天时。'},{speaker:'周瑜',avatar:'🔥',text:'好！传令下去，明日全军备战！'},{speaker:'黄盖',avatar:'🏹',text:'大都督，末将愿领火船之计！'},{speaker:'周瑜',avatar:'🔥',text:'好！黄老将军，此计若成，你便是首功！'},{speaker:'诸葛亮',avatar:'📿',text:'今夜丑时，东风必起。诸位准备妥当了吗？'}]
};
const state={coins:1280,wins:31,losses:19,streak:3,collection:[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47],decks:[{id:1,name:'桃园之约',cards:[1,2,3,6,9,13,14,15,17,21,25,33]},{id:2,name:'魏武之师',cards:[4,12,18,22,26,27,31,32,35,42,44,46]}],currentDeck:1,achievements:[{id:1,unlocked:true,progress:'1/1'},{id:2,unlocked:true,progress:'5/5'},{id:3,unlocked:true,progress:'10/10'},{id:4,unlocked:false,progress:'3/10'},{id:5,unlocked:false,progress:'0/3'},{id:6,unlocked:true,progress:'1/1'},{id:7,unlocked:true,progress:'3/5'},{id:8,unlocked:false,progress:'1/20'}],chapters:[{id:1,name:'桃园结义',desc:'刘备关羽张飞三人在桃园结为异姓兄弟',progress:100,status:'done',bg:'forest'},{id:2,name:'虎牢关之战',desc:'十八路诸侯讨伐董卓，吕布挑战群雄',progress:60,status:'done',bg:'fire'},{id:3,name:'赤壁之战',desc:'孙刘联军火烧曹军战舰，以少胜多',progress:30,status:'active',bg:'night'},{id:4,name:'夺取西川',desc:'刘备入蜀，夺取刘璋地盘',progress:0,status:'locked',bg:'forest'},{id:5,name:'汉中之战',desc:'刘备与曹操争夺汉中',progress:0,status:'locked',bg:'earth'},{id:6,name:'夷陵之战',desc:'刘备为关羽报仇，攻打东吴',progress:0,status:'locked',bg:'fire'}]};
let battle=null;
let currentChapter=[];
let dialogueIndex=0;

// ─── NAV ──────────────────────────────────────────────────────
function showScreen(id){
  document.querySelectorAll('.screen').forEach(s=>s.classList.remove('active'));
  document.getElementById(id).classList.add('active');
  const nav=document.getElementById('mainNav');
  if(id==='menu'){nav.classList.remove('show');}
  else{nav.classList.add('show');buildNav(id);}
  if(id==='collection')renderCollection();
  if(id==='shop')renderShop();
  if(id==='story')renderChapters();
  if(id==='achievements')renderAchievements();
  if(id==='deck')renderDeck();
}
function buildNav(active){
  const btns=[{id:'menu',icon:'🏠',label:'主页'},{id:'collection',icon:'🎴',label:'收藏'},{id:'deck',icon:'📚',label:'卡组'},{id:'shop',icon:'🏪',label:'商店'},{id:'story',icon:'📖',label:'剧情'},{id:'achievements',icon:'🏆',label:'成就'}];
  document.getElementById('mainNav').innerHTML=btns.map(b=>`<button class="nav-btn${b.id===active?' active':''}" onclick="showScreen('${b.id}')"><span class="nicon">${b.icon}</span>${b.label}</button>`).join('');
}

// ─── CARDS ────────────────────────────────────────────────────
function getCard(id){return ALL_CARDS.find(c=>c.id===id)}
function getOwnedCards(){return state.collection.map(id=>getCard(id)).filter(Boolean)}
function openCardModal(id){
  const c=getCard(id);if(!c)return;
  document.getElementById('modalName').textContent=c.name;
  document.getElementById('modalRare').textContent=c.rare;
  document.getElementById('modalRare').style.color=RARE_COLORS[c.rare];
  document.getElementById('modalElement').textContent=(ELEMENTS[c.element]||'⚔️')+' '+(c.element||'fire')+'属性';
  document.getElementById('modalCost').textContent=c.cost;
  document.getElementById('modalImg').textContent=c.emoji||'⚔️';
  document.getElementById('modalAtk').textContent=c.atk;
  document.getElementById('modalHp').textContent=c.hp;
  document.getElementById('modalSpd').textContent=c.spd||20;
  document.getElementById('modalDesc').textContent=c.desc||'无描述';
  document.getElementById('modalTags').innerHTML=(c.tags||[]).map(t=>`<span class="tag">${t}</span>`).join('');
  document.getElementById('cardModal').classList.add('active');
}
function closeModal(){document.getElementById('cardModal').classList.remove('active')}
function renderCollection(){
  document.getElementById('colCount').textContent=state.collection.length;
  const cards=getOwnedCards().sort((a,b)=>RARE_ORDER.indexOf(a.rare)-RARE_ORDER.indexOf(b.rare));
  document.getElementById('collectionGrid').innerHTML=cards.map(c=>`<div class="gcard" data-rare="${c.rare}" onclick="openCardModal(${c.id})"><span class="element-badge">${ELEMENTS[c.element]||'⚔️'}</span><div class="gcard-img">${c.emoji||'⚔️'}</div><div class="gcard-name">${c.name}</div><div class="gcard-meta"><span class="gcard-cost">${c.cost}</span><span class="gcard-rare" style="color:${RARE_COLORS[c.rare]}">${c.rare}</span></div><div class="gcard-atk-hp"><span class="atk">⚔️${c.atk}</span><span class="hp">♥${c.hp}</span></div></div>`).join('');
}
function filterRare(rare,el){
  document.querySelectorAll('.badge').forEach(b=>b.classList.remove('active'));
  el.classList.add('active');
  let cards=getOwnedCards();
  if(rare!=='all')cards=cards.filter(c=>c.rare===rare);
  cards.sort((a,b)=>RARE_ORDER.indexOf(a.rare)-RARE_ORDER.indexOf(b.rare));
  document.getElementById('collectionGrid').innerHTML=cards.map(c=>`<div class="gcard" data-rare="${c.rare}" onclick="openCardModal(${c.id})"><span class="element-badge">${ELEMENTS[c.element]||'⚔️'}</span><div class="gcard-img">${c.emoji||'⚔️'}</div><div class="gcard-name">${c.name}</div><div class="gcard-meta"><span class="gcard-cost">${c.cost}</span><span class="gcard-rare" style="color:${RARE_COLORS[c.rare]}">${c.rare}</span></div><div class="gcard-atk-hp"><span class="atk">⚔️${c.atk}</span><span class="hp">♥${c.hp}</span></div></div>`).join('');
}

// ─── SHOP ─────────────────────────────────────────────────────
function renderShop(){document.getElementById('shopCoins').textContent=state.coins;}
function buyItem(price){
  if(state.coins<price){showToast('金币不足！');return;}
  state.coins-=price;
  const count=Math.floor(Math.random()*3)+3;
  let newNames=[];
  for(let i=0;i<count;i++){
    const r=Math.random();
    const rare=r>0.97?'UR':r>0.90?'SSR':r>0.75?'SR':r>0.50?'R':'N';
    const pool=ALL_CARDS.filter(c=>c.rare===rare);
    if(pool.length>0){const c=pool[Math.floor(Math.random()*pool.length)];if(!state.collection.includes(c.id))state.collection.push(c.id);newNames.push(c.name);}
  }
  document.getElementById('shopCoins').textContent=state.coins;
  document.getElementById('menuCoins').textContent=state.coins;
  document.getElementById('menuCards').textContent=state.collection.length;
  showToast(newNames.length>0?'获得: '+newNames.join(', '):'获得'+count+'张卡牌！');
}

// ─── STORY ────────────────────────────────────────────────────
function renderChapters(){
  document.getElementById('storyChapters').innerHTML=state.chapters.map(ch=>{
    const locked=ch.status==='locked';
    return`<div class="chapter-card${locked?' locked':''}" ${!locked?`onclick="startChapter(${ch.id})`:''}>
      <div class="ch-num">第${ch.id}章</div><div class="ch-name">${ch.name}</div><div class="ch-desc">${ch.desc}</div>
      <div class="ch-progress"><div class="ch-bar" style="width:${ch.progress}%"></div></div>
      <div class="ch-status${ch.status==='done'?' done':''}">${ch.status==='done'?'✓ 已完成':ch.status==='active'?'进行中':'🔒 未解锁'}</div>
    </div>`;
  }).join('');
}
function startChapter(id){
  currentChapter=STORY['ch'+id]||STORY.ch1;
  dialogueIndex=0;
  showScreen('storyDialogue');
  const ch=state.chapters.find(c=>c.id===id);
  document.getElementById('storyBg').className='story-bg '+(ch?ch.bg:'night');
  renderDialogue();
}
function renderDialogue(){
  if(dialogueIndex>=currentChapter.length){exitStory();return;}
  const d=currentChapter[dialogueIndex];
  document.getElementById('speakerAvatar').textContent=d.avatar||'👤';
  document.getElementById('speakerName').textContent=d.speaker||'???';
  document.getElementById('dialogueText').innerHTML='<span class="typing-cursor">|</span>';
  let i=0;
  const iv=setInterval(()=>{
    if(i<d.text.length){
      document.getElementById('dialogueText').innerHTML=d.text.substring(0,++i)+'<span class="typing-cursor">|</span>';
    }else{
      document.getElementById('dialogueText').textContent=d.text;
      clearInterval(iv);
    }
  },40);
  if(d.choices&&d.choices.length>0){
    document.getElementById('dialogueChoices').innerHTML=d.choices.map((c,i)=>`<button class="choice-btn" onclick="makeChoice(${i})">${c.text} <span style="color:#FFD700;font-size:0.8em">${c.effect||''}</span></button>`).join('');
    document.getElementById('btnNextDialogue').style.display='none';
  }else{document.getElementById('dialogueChoices').innerHTML='';document.getElementById('btnNextDialogue').style.display='block';}
}
function advanceDialogue(){dialogueIndex++;renderDialogue();}
function makeChoice(idx){dialogueIndex++;renderDialogue();}
function exitStory(){showScreen('story');}

// ─── ACHIEVEMENTS ─────────────────────────────────────────────
function renderAchievements(){
  const unlocked=state.achievements.filter(a=>a.unlocked).length;
  document.getElementById('achCount').textContent=unlocked;
  document.getElementById('achievementList').innerHTML=ACHIEVEMENTS.map((a,i)=>{
    const ua=state.achievements[i];const done=ua&&ua.unlocked;
    return`<div class="achievement-card ${done?'unlocked':'locked'}">
      <div class="achievement-icon">${a.icon}</div>
      <div class="achievement-info"><div class="aname">${a.name}</div><div class="adesc">${a.desc}</div><div class="aprogress">进度: ${ua?ua.progress:'0/1'}</div></div>
      <div class="achievement-reward">${a.reward}</div>
    </div>`;
  }).join('');
}

// ─── DECK ─────────────────────────────────────────────────────
function renderDeck(){
  const deck=state.decks.find(d=>d.id===state.currentDeck)||state.decks[0];
  document.getElementById('deckListContainer').innerHTML=state.decks.map(d=>`<div class="deck-item${d.id===state.currentDeck?' active':''}" onclick="selectDeck(${d.id})"><span class="di-icon">📚</span><div class="di-info"><div class="di-name">${d.name}</div><div class="di-count">${d.cards.length}张卡</div></div></div>`).join('');
  renderDeckEditor();
}
function selectDeck(id){state.currentDeck=id;renderDeck();}
function renderDeckEditor(){
  const deck=state.decks.find(d=>d.id===state.currentDeck);
  if(!deck){document.getElementById('deckEditTitle').textContent='选择或新建卡组';return;}
  document.getElementById('deckEditTitle').textContent=deck.name;
  document.getElementById('deckCardCount').textContent=deck.cards.length+'/12';
  const deckSet=new Set(deck.cards);
  const owned=getOwnedCards();
  document.getElementById('deckCardPicker').innerHTML=owned.map(c=>`<div class="mini-card${deckSet.has(c.id)?' in-deck':''}" onclick="toggleDeckCard(${c.id})"><div class="mc-icon">${c.emoji||'⚔️'}</div><div class="mc-name">${c.name}</div><div class="mc-cost">${c.cost}</div></div>`).join('');
}
function toggleDeckCard(id){
  const deck=state.decks.find(d=>d.id===state.currentDeck);if(!deck)return;
  const idx=deck.cards.indexOf(id);
  if(idx>=0){deck.cards.splice(idx,1);}else{if(deck.cards.length>=12){showToast('卡组最多12张！');return;}deck.cards.push(id);}
  renderDeckEditor();
}
function createNewDeck(){
  const name=prompt('输入卡组名称：','新卡组');if(!name)return;
  const id=Date.now()%10000;
  state.decks.push({id,name,cards:[]});
  state.currentDeck=id;
  renderDeck();showToast('卡组已创建！');
}

// ─── BATTLE ───────────────────────────────────────────────────
function startBattle(){
  showScreen('battle');buildNav('battle');
  const playerDeck=state.decks.find(d=>d.id===state.currentDeck)||state.decks[0];
  const deckCards=playerDeck.cards.length>0?playerDeck.cards:[1,2,3,6,9,13,14,15,17,21,25,33];
  battle={playerHp:1000,maxHp:1000,mana:1,maxMana:8,turn:1,hand:shuffle([...deckCards]).slice(0,5),lanes:[[],[],[]],enemyLanes:[[],[],[]],enemyHp:1000,enemyMaxHp:1000,fullPower:false,fullPowerUsed:false,phase:'deploy',log:[]};
  document.getElementById('powerBanner').classList.remove('active');
  renderBattle();addLog('⚔️ 战斗开始！请部署手牌。','info');
  setTimeout(()=>{aiDeploy();renderBattle();},800);
}
function shuffle(arr){const a=[...arr];for(let i=a.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[a[i],a[j]]=[a[j],a[i]];}return a;}
function renderBattle(){
  if(!battle)return;
  document.getElementById('playerHpBar').style.width=(battle.playerHp/battle.maxHp*100)+'%';
  document.getElementById('playerHpVal').textContent=Math.max(0,battle.playerHp);
  document.getElementById('turnNum').textContent=battle.turn;
  document.getElementById('phaseIndicator').textContent=battle.phase==='deploy'?'部署阶段':'攻击阶段';
  document.getElementById('manaDisplay').innerHTML=Array.from({length:battle.maxMana},(_,i)=>`<div class="mana-gem${i<battle.mana?' active':''}"></div>`).join('');
  const laneNames=['左路','中路','右路'];
  document.getElementById('lanesContainer').innerHTML=[0,1,2].map(i=>`<div class="lane"><div class="lane-hdr">${laneNames[i]} ${battle.enemyLanes[i].length>0?'👤'+battle.enemyLanes[i].length:''}</div><div class="battle-cards-enemy">${battle.enemyLanes[i].map(cid=>renderBattleCard(cid,false,i)).join('')}</div><div class="battle-cards">