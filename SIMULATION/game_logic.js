// ============ GAME STATE ============
let S={gold:1280,gem:50,level:7,rank:'白银Ⅲ',cards:[],deck:[],achievements:[],chapters:[],wins:0,losses:0,streak:0,maxStreak:0};
const loaded=localStorage.getItem('kaling_save');
if(loaded){try{S=JSON.parse(loaded);S.gold=S.gold||1280;S.gem=S.gem||50}catch(e){}}
S.cards=S.cards.length?S.cards:CARDS.map(c=>c.id);
S.achievements=S.achievements.length?S.achievements:ACHIEVEMENTS.map(a=>({...a}));
S.chapters=S.chapters.length?S.chapters:CHAPTERS.map(c=>({...c}));
S.deck=S.deck.length?S.deck:[];

// ============ PERSIST ============
function save(){localStorage.setItem('kaling_save',JSON.stringify(S));updateHUD()}
function updateHUD(){$('#gold').text(S.gold);$('#gem').text(S.gem);$('#level').text('Lv.'+S.level);$('#rank').text(S.rank);$('#hud-collected').text(S.cards.length)}

// ============ HELPERS ============
function $(s){return document.querySelector(s)}
function $$(s){return document.querySelectorAll(s)}
function html(el,s){if(el)el.innerHTML=s}
function show(id){$$$('.screen').forEach(s=>s.classList.remove('active'));$$$('.nav-btn').forEach(b=>b.classList.remove('active'));$('#'+id).classList.add('active');$$$('.nav-btn').forEach(b=>{if(b.onclick&&b.onclick.toString().includes(id))$(b).classList.add('active')})}
function showScreen(id){show(id)}
function $$$(s){return document.querySelectorAll(s)}
let toastTimer;
function toast(msg,cls='purple',dur=2500){const t=$('#toast');t.className='toast hidden '+cls;t.textContent=msg;t.classList.remove('hidden');clearTimeout(toastTimer);toastTimer=setTimeout(()=>t.classList.add('hidden'),dur)}

// ============ CARD RENDER ============
function renderCards(filter='all'){
  const grid=$('#cards-grid');
  if(!grid)return;
  const filtered=filter==='all'?CARDS:filter==='ssr'?CARDS.filter(c=>c.rarity==='ssr'):filter==='sr'?CARDS.filter(c=>c.rarity==='sr'):filter==='attack'?CARDS.filter(c=>c.type==='attack'):filter==='defense'?CARDS.filter(c=>c.type==='defense'):filter==='magic'?CARDS.filter(c=>c.type==='magic'):CARDS;
  const collected=filtered.filter(c=>S.cards.includes(c.id));
  html(grid,collected.map(c=>`<div class="card-item ${c.rarity==='ssr'?'ssr':c.rarity==='sr'?'sr':''}" onclick="showCardModal(${c.id})"><div class="card-art">${c.emoji}</div><div class="card-name">${c.name}</div><div class="card-meta"><span class="atk">⚔️${c.atk}</span><span class="hp">❤️${c.hp}</span></div></div>`).join(''));
  const cnt=$('#col-count');if(cnt)cnt.textContent=`${collected.length} / ${filtered.length} 已收集`}
function initFilters(){const bar=$('#filter-bar');if(!bar)return;const fs=['全部','攻击型','防御型','魔法型','SSR','SR'];const vals=['all','attack','defense','magic','ssr','sr'];html(bar,fs.map((f,i)=>`<button class="fbtn${i===0?' active':''}" onclick="filterCards('${vals[i]}',this)">${f}</button>`).join(''))}
function filterCards(f,btn){$$$('.fbtn').forEach(b=>b.classList.remove('active'));btn.classList.add('active');renderCards(f)}
function showCardModal(id){const c=CARDS.find(x=>x.id===id);if(!c)return;const owned=S.cards.includes(id);const rarityLabel={r:'普通',sr:'稀有',ssr:'超稀有'}[c.rarity];const typeLabel={attack:'攻击型',defense:'防御型',magic:'魔法型'}[c.type];const addBtn=owned?`<button class="btn btn-sm" onclick="addToDeck(${c.id})" style="margin-right:6px">➕ 加入卡组</button><button class="btn btn-sm btn-green" onclick="openPack()">开包获得</button>`:`<button class="btn btn-sm btn-gold" onclick="buyCard(${c.id})">💰 购买(200金币)</button>`;$('#modal').innerHTML=`<div class="modal-card"><button class="modal-close" onclick="closeModal()">✕</button><div class="modal-art">${c.emoji}</div><div class="modal-name">${c.name}</div><div class="modal-type">${rarityLabel} · ${typeLabel}</div><div class="modal-stats"><div class="mstat"><div class="mstat-l">攻击</div><div class="mstat-v atk">${c.atk}</div></div><div class="mstat"><div class="mstat-l">生命</div><div class="mstat-v hp">${c.hp}</div></div><div class="mstat"><div class="mstat-l">速度</div><div class="mstat-v spd">${c.spd}</div></div></div><div class="modal-desc">${c.desc}</div><div class="modal-skill"><div class="modal-skill-name">🎯 技能</div>${c.skill}</div><div class="modal-actions">${addBtn}</div></div>`;$('#modal').classList.remove('hidden')}
function closeModal(){$('#modal').classList.add('hidden')}
function buyCard(id){if(S.gold<200){toast('金币不足!','red');return}if(S.cards.includes(id)){toast('已拥有这张卡!','gold');return}S.gold-=200;S.cards.push(id);save();toast('购买成功!','gold');closeModal();renderCards();updateHUD()}
function addToDeck(id){if(S.deck.length>=12){toast('卡组已满(12张)','red');return}if(S.deck.includes(id)){toast('卡组中已有此卡','red');return}if(!S.cards.includes(id)){toast('先获得这张卡','red');return}S.deck.push(id);save();renderDeck();toast('已加入卡组!','green')}

// ============ DECK ============
const PRESETS=[{name:'⚡ 速攻流',desc:'高攻低血，快速击杀',cards:[3,4,6,11,8,15,9,7,12,16,1,2]},{name:'🛡️ 控制流',desc:'高血量，持续消耗',cards:[2,5,9,10,13,15,1,6,7,8,11,12]},{name:'✨ 魔法流',desc:'魔法伤害，爆发力强',cards:[1,6,9,11,14,16,4,5,7,8,12,15]}];
function renderDeck(){const slots=$('#deck-slots');const n=$('#deck-n');if(!slots)return;if(n)n.textContent=S.deck.length+'/12';html(slots,S.deck.length?S.deck.map(id=>{const c=CARDS.find(x=>x.id===id);return`<div class="deck-slot"><div class="slot-icon">${c.emoji}</div><div style="flex:1;min-width:0"><div style="font-size:12px;font-weight:bold;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${c.name}</div><div style="font-size:11px;color:#8888aa"><span class="atk">⚔${c.atk}</span> · <span class="hp">❤${c.hp}</span></div></div><button class="deck-slot-remove" onclick="event.stopPropagation();removeFromDeck(${id})" style="background:none;border:none;color:#ff6b6b;cursor:pointer;font-size:16px">✕</button></div>`}).join(''):'<div style="color:#444466;font-size:13px;text-align:center;padding:20px">卡组为空，请添加卡牌或使用随机生成</div>');const pre=$('#deck-presets');if(pre)html(pre,PRESETS.map(p=>`<div class="preset-item" onclick="loadPresetDeck(${JSON.stringify(p.cards).replace(/"/g,'&quot;')})"><div class="preset-name">${p.name}</div><div class="preset-desc">${p.desc}</div></div>`).join(''))}
function removeFromDeck(id){S.deck=S.deck.filter(x=>x!==id);save();renderDeck();toast('已从卡组移除','purple')}
function loadPresetDeck(ids){S.deck=ids.filter(id=>S.cards.includes(id));save();renderDeck();toast('预设卡组已加载!','green')}
function saveDeck(){if(S.deck.length<5){toast('卡组至少需要5张卡','red');return}save();toast('卡组已保存!','green')}
function clearDeck(){S.deck=[];save();renderDeck()}
function randomDeck(){const owned=CARDS.filter(c=>S.cards.includes(c.id));const shuffled=[...owned].sort(()=>Math.random()-.5);S.deck=shuffled.slice(0,Math.min(12,shuffled.length)).map(c=>c.id);save();renderDeck();toast('随机卡组已生成!','gold')}

// ============ BATTLE ============
let B={};
function startBattle(){if(S.deck.length<5){toast('卡组至少需要5张卡!','red');show('deck');return}const playerCards=S.deck.map(id=>CARDS.find(c=>c.id===id));const playerAvgAtk=Math.round(playerCards.reduce((s,c)=>s+c.atk,0)/playerCards.length);const playerAvgHp=Math.round(playerCards.reduce((s,c)=>s+c.hp,0)/playerCards.length);const enemyIdx=Math.floor(Math.random()*ENEMIES.length);const enemy={...ENEMIES[enemyIdx]};B={phase:'player',turn:1,playerHp:playerAvgHp*2+80,playerMaxHp:playerAvgHp*2+80,enemyHp:enemy.hp*2,enemyMaxHp:enemy.hp*2,playerCards,enemyDef:Math.round(enemy.atk*.6),playerDef:Math.round(playerAvgAtk*.5),log:[],skillUsed:false,stunned:false};html($('#blog'),'<div>⚔️ 战斗开始！</div>');html($('#enemy-display-name'),enemy.name);html($('#enemy-art'),enemy.art);html($('#player-display-name'),'灵境法师');html($('#player-art'),'🧙');updateBattleHP();renderBattleActions();show('battle')}
function renderBattleActions(){const acts=$('#bacts');if(!acts)return;const isStunned=B.stunned;html(acts,`<button class="btn btn-red" onclick="bAction('attack')" ${isStunned?'disabled':''}>⚔️ 攻击</button><button class="btn btn-green" onclick="bAction('defend')" ${isStunned?'disabled':''}>🛡️ 防御</button><button class="btn" onclick="bAction('skill')" ${isStunned||B.skillUsed?'disabled':''}>✨ 技能</button><button class="btn" onclick="bAction('heal')" ${isStunned?'disabled':''}>💚 治疗</button>`)}
function bAction(type){if(B.phase!=='player')return;B.phase='enemy';renderBattleActions();const card=B.playerCards[Math.floor(Math.random()*B.playerCards.length)];if(B.stunned){addLog('⛔ 处于眩晕状态，本回合无法行动！');B.stunned=false;B.phase='player';renderBattleActions();return}let dmg=0,heal=0,desc='';if(type==='attack'){dmg=Math.round(card.atk*(.8+Math.random()*.4)-B.enemyDef*.3);dmg=Math.max(dmg,1);B.enemyHp=Math.max(0,B.enemyHp-dmg);desc=`⚔️ 你的${card.name}发动攻击，造成 ${dmg} 伤害！`;showDmgNum(dmg,false);animateArt('player','attacking');setTimeout(()=>animateArt('enemy','hit'),250)}else if(type==='defend'){const block=Math.round(B.enemyDef*.8);dmg=Math.max(0,Math.round(B.enemy.atk*(.7+Math.random()*.3))-block);B.playerHp=Math.max(0,B.playerHp-dmg);desc=`🛡️ 防御姿态！受到 ${dmg} 伤害（减免${block}）`;animateArt('player','attacking');setTimeout(()=>animateArt('player','hit'),250)}else if(type==='skill'){const skillDmg=Math.round(card.atk*1.8*(.8+Math.random()*.4));B.enemyHp=Math.max(0,B.enemyHp-skillDmg);desc=`✨ 技能【${card.name}】释放！造成 ${skillDmg} 伤害！`;B.skillUsed=true;showDmgNum(skillDmg,false);animateArt('player','attacking');setTimeout(()=>animateArt('enemy','hit'),250)}else if(type==='heal'){heal=Math.round(B.playerMaxHp*.15);B.playerHp=Math.min(B.playerMaxHp,B.playerHp+heal);desc=`💚 发动治疗，恢复 ${heal} HP！`;showDmgNum(heal,true)}addLog(desc);updateBattleHP();if(B.enemyHp<=0){battleEnd(true);return}setTimeout(enemyTurn,1200)}
function enemyTurn(){const dmg=Math.round(B.enemy.atk*(.8+Math.random()*.4)-B.playerDef*.2);const actual=Math.max(1,dmg);B.playerHp=Math.max(0,B.playerHp-actual);addLog(`👹 敌方${B.enemy.name}攻击，造成 ${actual} 伤害！`);animateArt('enemy','attacking');setTimeout(()=>animateArt('player','hit'),250);updateBattleHP();if(B.playerHp<=0){battleEnd(false);return}const stunRoll=Math.random()<.2;if(stunRoll){B.stunned=true;addLog('⛔ 你被眩晕了，下回合无法行动！')}B.phase='player';B.turn++;renderBattleActions()}
function animateArt(who,cls){const el=$(`#${who}-art`);if(!el)return;el.classList.remove('attacking','hit');void el.offsetWidth;el.classList.add(cls);setTimeout(()=>el.classList.remove(cls),600)}
function showDmgNum(val,isHeal){const el=document.createElement('div');el.className='damage-num'+(isHeal?' heal-num':'');el.textContent=(isHeal?'+':'-')+val;const arena=$('#battle');const rect=arena?arena.getBoundingClientRect():{left:0,top:0};el.style.left=(rect.left+rect.width/2-20+Math.random()*40)+'px';el.style.top=(rect.top+rect.height/2+Math.random()*40)+'px';document.body.appendChild(el);setTimeout(()=>el.remove(),900)}
function addLog(msg){B.log.unshift(msg);if(B.log.length>8)B.log.pop();html($('#blog'),B.log.map(l=>`<div>${l}</div>`).join(''))}
function updateBattleHP(){const ep=Math.round(B.enemyHp/B.enemyMaxHp*100);const pp=Math.round(B.playerHp/B.playerMaxHp*100);$('#enemy-hp-bar').style.width=ep+'%';$('#player-hp-bar').style.width=pp+'%';$('#enemy-hp-txt').textContent=Math.round(B.enemyHp)+'/'+B.enemyMaxHp;$('#player-hp-txt').textContent=Math.round(B.playerHp)+'/'+B.playerMaxHp}
function battleEnd(win){if(win){S.wins++;S.streak++;S.maxStreak=Math.max(S.maxStreak,S.streak);S.gold+=50+Math.round(Math.random()*30);S.gem+=2;if(S.streak>=3){const ach6=S.achievements.find(a=>a.id===6);if(ach6&&ach6.progress<ach6.max){ach6.progress=ach6.max;toast('🏅 成就解锁：连胜战士!','gold')}}const ach1=S.achievements.find(a=>a.id===1);if(ach1&&ach1.progress<ach1.max){ach1.progress=1;toast('🏅 首战告捷!','gold')}addLog('🏆 你赢了！获得 50+ 金币');html($('#bacts'),`<div class="battle-result win">🏆 胜利！</div><button class="btn btn-gold" onclick="startBattle()">🔄 再来一局</button><button class="btn" onclick="show('home')">🏠 返回主页</button>`)}else{S.losses++;S.streak=0;addLog('💀 你输了……');html($('#bacts'),`<div class="battle-result lose">💀 战败</div><button class="btn btn-red" onclick="startBattle()">🔄 复仇</button><button class="btn" onclick="show('home')">🏠 返回主页</button>`)}save();updateHUD()}
$('#enemy-hp-bar').style.width='100%';$('#player-hp-bar').style.width='100%';

// ============ SHOP ============
const SHOP_PACKS=[
  {name:'🌟 基础卡包',desc:'包含5张卡牌，大概率SR以下',price:100,popular:true,icon:'📦',cards:3,rarity:'r'},
  {name:'💜 稀有卡包',desc:'包含5张卡牌，保底1张SR',price:300,icon:'🎁',cards:5,rarity:'sr'},
  {name:'🌈 限定卡包',desc:'包含5张卡牌，保底1张SSR',price:680,icon:'👑',cards:5,rarity:'ssr'},
  {name:'⚔️ 初级对战入场券',desc:'允许参加3场PVP对战',price:80,icon:'🎫',cards:0},
  {name:'💎 宝石礼包(小)',desc:'获得50宝石',price:6,icon:'💎',cards:0},
  {name:'💰 金币礼包(大)',desc:'获得2000金币',price:30,icon:'🪙',cards:0},
];
const SHOP_MONTHLY=[{name:'🌟 月卡',desc:'每日获得10次卡牌制作次数+专属月卡边框',price:25,icon:'📅',note:'¥25/月，自动续费'},];
const SHOP_BP=[{name:'⚔️ 战令 S1',desc:'4周专属奖励，解锁限定卡牌"白虎战神"',price:45,icon:'📋',note:'¥45/赛季'}];
function shopTab(tab){['packs','monthly','battlepass'].forEach(t=>{const b=$(`#tab-${t}`);if(b)b.style.cssText=t===tab?'border-bottom:2px solid #f0c040':'background:#1a1a3a'});const data=tab==='packs'?SHOP_PACKS:tab==='monthly'?SHOP_MONTHLY:SHOP_BP;const grid=$('#shop-items');html(grid,data.map(i=>`<div class="shop-item${i.popular?' popular':''}"><div class="shop-icon">${i.icon}</div><div class="shop-name">${i.name}</div><div class="shop-desc">${i.desc}</div>${i.note?`<div style="font-size:11px;color:#6666cc;margin-bottom:8px">${i.note}</div>`:''}<div class="shop-price">¥${i.price}</div><button class="btn btn-sm${i.price<=S.gold?' btn-gold':''}" onclick="purchase('${tab}','${i.name}')">购买</button></div>`).join(''))}
function purchase(tab,name){toast(`${name} - 暂未接入支付系统，请稍后!`,'gold')}
function openPack(){const c=CARDS.filter(x=>S.cards.includes(x.id));const uncollected=CARDS.filter(x=>!S.cards.includes(x.id));const packSize=3;let newCards=[];if(uncollected.length>=packSize){newCards=uncollected.sort(()=>Math.random()-.5).slice(0,packSize)}else{newCards=[...uncollected,...CARDS.filter(x=>!S.cards.includes(x.id)).sort(()=>Math.random()-.5)].slice(0,packSize)}newCards.forEach(c=>{if(!S.cards.includes(c.id))S.cards.push(c.id)});S.gold-=100;save();toast(`🎉 获得: ${newCards.map(c=>c.emoji).join(' ')}`,'gold');renderCards();updateHUD();if(newCards.some(c=>c.rarity==='ssr'))toast('🌟 恭喜获得SSR卡牌!','gold')}

// ============ STORY ============
function renderChapters(){const list=$('#chapter-list');if(!list)return;html(list,S.chapters.map((ch,i)=>{const locked=i>0&&S.chapters[i-1].progress<100;return`<div class="chapter-card${locked?' locked':''}" onclick="${locked?'alert(\'请先通关前一章\')':`startChapter(${ch.id})`}"><div class="chapter-num${ch.progress>=100?' done':''}">${ch.progress>=100?'✓':ch.id}</div><div class="chapter-info"><div class="chapter-title">${ch.title}</div><div class="chapter-desc">${ch.desc}</div><div class="chapter-bar"><div class="chapter-fill" style="width:${ch.progress}%"></div></div><div class="chapter-reward">🎁 ${ch.reward}</div></div></div>`}).join(''))}
function startChapter(id){const ch=S.chapters.find(c=>c.id===id);if(!ch||!ch.stories||ch.stories.length===0){toast('该章节暂未开放，敬请期待!','gold');return}let idx=0;function showLine(){if(idx>=ch.stories.length){battleInStory(id);return}const s=ch.stories[idx];html($('#chapter-list'),`<div style="max-width:700px;margin:0 auto"><div class="story-dialog"><div class="sd-name">${s.speaker}</div><div class="sd-text">${s.text}</div></div><div style="display:flex;gap:10px;justify-content:center;margin-top:20px"><button class="btn" onclick="nextLine()">▶ 继续</button>${idx<ch.stories.length-1?'<button class="btn btn-sm" onclick="skipChapter('+id+')">⏭ 跳过剧情</button>':''}</div></div>`)}window.nextLine=()=>{idx++;showLine()};window.skipChapter=(cid)=>{S.chapters.find(c=>c.id===cid).progress=100;save();toast('章节已完成!','green');renderChapters();show('story')};showLine()}
function battleInStory(id){html($('#chapter-list'),`<div style="max-width:600px;margin:0 auto;text-align:center"><div style="font-size:40px;margin:20px 0">⚔️</div><div style="font-size:18px;font-weight:bold;color:#f0c040;margin-bottom:10px">BOSS战</div><p style="color:#8888aa;font-size:13px;margin-bottom:20px">击败本章BOSS即可通关!</p><button class="btn btn-red" onclick="storyBattleWin(${id})">⚔️ 进入战斗</button></div>`)}
function storyBattleWin(id){S.chapters.find(c=>c.id===id).progress=100;save();const ch=S.chapters.find(c=>c.id===id);const ach4=S.achievements.find(a=>a.id===4);if(id===1&&ach4&&ach4.progress<ach4.max){ach4.progress=1;toast('🏅 成就解锁：章节完成!','gold')}toast(`🎉 ${ch.title} 通关完成! 奖励: ${ch.reward}`,'gold');renderChapters();renderAchievements();updateHUD();show('story')}

// ============ ACHIEVEMENTS ============
function renderAchievements(){const grid=$('#ach-grid');if(!grid)return;const total=S.achievements.reduce((s,a)=>s+(a.progress>=a.max?a.pts:0),0);const ptsEl=$('#ach-pts');if(ptsEl)ptsEl.textContent=`${total} / 2000`;html(grid,S.achievements.map(a=>{const done=a.progress>=a.max;return`<div class="ach-item${done?' done':''}${!done&&a.progress===0?' locked':''}"><div class="ach-icon">${a.icon}</div><div style="flex:1"><div class="ach-name">${a.name}${done?' ✓':''}</div><div class="ach-desc">${a.desc}</div>${!done?`<div class="ach-bar"><div class="ach-fill" style="width:${Math.round(a.progress/a.max*100)}%"></div></div>`:''}</div><div class="ach-pts">${a.pts}pt</div></div>`}).join(''))}

// ============ INIT ============
function init(){updateHUD();initFilters();renderCards();renderDeck();renderChapters();renderAchievements();shopTab('packs')}
document.addEventListener('DOMContentLoaded',init);
if(document.readyState!=='loading')init();
</script>
</body>
</html>
