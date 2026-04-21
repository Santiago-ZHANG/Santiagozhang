true},{id:7,name:'元素大师',desc:'使用所有7种元素各获胜10次',rew:'限定卡框',ic:'🎨',unl:false},{id:8,name:'10级晋升',desc:'达到10级',rew:'500钻石',ic:'⭐',unl:true},
{id:9,name:'首次十连',desc:'进行第一次十连抽卡',rew:'10连抽券',ic:'🎁',unl:false},{id:10,name:'卡组构建师',desc:'创建3套不同卡组',rew:'卡组栏位+1',ic:'🛠️',unl:true},
{id:11,name:'每日活跃',desc:'每天登录并完成3场战斗',rew:'50金币',ic:'📅',unl:false},{id:12,name:'月卡用户',desc:'购买月卡',rew:'专属月卡卡框',ic:'💳',unl:false}
];

let S={pHP:30,pMax:30,eHP:30,eMax:30,mana:0,maxM:10,turn:1,myT:true,hand:[],field:[],eField:[],sel:null,deck:[],streak:2};

function switchP(id){
document.querySelectorAll('.panel').forEach(p=>p.classList.remove('active'));
document.querySelectorAll('.nav-tab').forEach(t=>t.classList.remove('active'));
document.getElementById('panel-'+id).classList.add('active');
document.querySelector('[data-panel="'+id+'"]').classList.add('active');
if(id==='collection')renderCol();
if(id==='deck')renderDeck();
if(id==='achievements')renderAch();
if(id==='battle')initBattle();
}
document.querySelectorAll('.nav-tab').forEach(t=>t.addEventListener('click',()=>switchP(t.dataset.panel)));

function renderCol(){
let g=document.getElementById('collection-grid');
g.innerHTML=CARDS.map(c=>`<div class="card" onclick="showToast('${c.name} - ${EL[c.el]} ${c.rar}')"><div class="card-bg"></div><div class="card-cost">${c.cost}</div><div class="card-element">${EL[c.el]}</div><div class="card-name">${c.name}</div><div class="card-stats"><span class="card-atk">⚔️${c.atk}</span><span class="card-hp">❤️${c.hp}</span></div><div class="card-rarity rarity-${c.rar}">${c.rar}</div></div>`).join('');
}

function renderDeck(){
let l=document.getElementById('deck-builder-list');
l.innerHTML=CARDS.map(c=>`<div class="deck-card-item ${S.deck.includes(c.id)?'in-deck':''}" onclick="toggleD(${c.id})"><div class="dc-cost">${c.cost}</div><div class="dc-name">${EL[c.el]} ${c.name}</div><div class="dc-count">${S.deck.filter(id=>id===c.id).length}x</div></div>`).join('');
renderCur();
}
function toggleD(id){
let i=S.deck.indexOf(id);
if(i>-1)S.deck.splice(i,1);else if(S.deck.length<12)S.deck.push(id);else{showToast('卡组已满！(12张)');return;}
renderDeck();
}
function renderCur(){
let l=document.getElementById('current-deck-list');
let cnt={};
S.deck.forEach(id=>cnt[id]=(cnt[id]||0)+1);
l.innerHTML=Object.entries(cnt).map(([id,ct])=>{let c=CARDS.find(x=>x.id===parseInt(id));return`<div class="deck-card-item in-deck"><div class="dc-cost">${c.cost}</div><div class="dc-name">${c.name}</div><div class="dc-count">x${ct}</div></div>`;}).join('');
document.querySelector('.deck-card-count').textContent=S.deck.length+'/12 张卡牌';
}
function saveDeck(){if(S.deck.length!==12){showToast('卡组需要12张卡牌！');return;}showToast('✅ 卡组已保存！');}
function clearDeck(){S.deck=[];renderDeck();}

function initBattle(){
S={...S,pHP:30,eHP:30,mana:0,maxM:10,turn:1,myT:true,hand:shuffle([...CARDS]).slice(0,5),field:[],eField:[],sel:null,streak:S.streak};
renderMana();renderBf();renderHand();updateHP();addLog('战斗开始!','special');
}
function shuffle(a){let b=[...a];for(let i=b.length-1;i>0;i--){let j=Math.floor(Math.random()*(i+1));[b[i],b[j]]=[b[j],b[i]];}return b;}

function renderMana(){
document.getElementById('mana-container').innerHTML=Array(10).fill(0).map((_,i)=>`<div class="mana-crystal ${i<S.mana?'filled':''}">${i+1}</div>`).join('');
document.getElementById('current-mana').textContent=S.mana;
document.getElementById('max-mana').textContent=S.maxM;
}
function renderBf(){
document.getElementById('player-battlefield').innerHTML=S.field.map((c,i)=>`<div class="battle-card can-attack" onclick="atck(${i})"><div class="element">${EL[c.el]}</div><div class="bc-cost">${c.cost}</div><div class="bc-name">${c.name}</div><div class="bc-atk">⚔️${c.atk}</div><div class="bc-hp">❤️${c.hp}</div></div>`).join('')||'<div style="color:#555;font-size:12px">空</div>';
document.getElementById('enemy-battlefield').innerHTML=S.eField.map(c=>`<div class="battle-card"><div class="element">${EL[c.el]}</div><div class="bc-cost">${c.cost}</div><div class="bc-name">${c.name}</div><div class="bc-atk">⚔️${c.atk}</div><div class="bc-hp">❤️${c.hp}</div></div>`).join('')||'<div style="color:#555;font-size:12px">空</div>';
}
function renderHand(){
let h=document.getElementById('player-hand'),tc=S.hand.length;
h.innerHTML=S.hand.map((c,i)=>{let off=(i-(tc-1)/2)*55;return`<div class="hand-card ${c.cost<=S.mana?'playable':''}" style="left:calc(50% + ${off}px - 45px)" onclick="selCard(${i})"><div class="hc-cost">${c.cost}</div><div style="font-size:16px;margin:4px 0">${EL[c.el]}</div><div class="hc-name">${c.name}</div></div>`;}).join('');
}
function selCard(i){let c=S.hand[i];if(c.cost>S.mana){showToast('法力不足！');return;}S.sel=i;addLog('选择 '+c.name+'，点击部署','special');renderHand();}
function deployS(){if(S.sel===null){showToast('请先选择一张手牌！');return;}let c=S.hand[S.sel];if(S.field.length>=4){showToast('战场已满！(最多4张)');return;}S.mana-=c.cost;S.field.push({...c});S.hand.splice(S.sel,1);S.sel=null;addLog('部署 '+c.name,'special');renderMana();renderBf();renderHand();}
function atck(i){let a=S.field[i];if(S.eField.length>0){let ti=Math.floor(Math.random()*S.eField.length);let t=S.eField[ti];let d=calcDmg(a,t);t.hp-=d;a.hp-=Math.floor(d*0.3);addLog(a.name+' 攻击 '+t.name+'，造成 '+d+' 点伤害！','damage');if(t.hp<=0){S.eField.splice(ti,1);addLog(t.name+' 被击倒！','damage');}if(a.hp<=0){S.field.splice(i,1);addLog(a.name+' 被反击！','damage');}}else{S.eHP-=a.atk;addLog(a.name+' 直接攻击对方英雄，造成 '+a.atk+' 点伤害！','damage');}renderBf();updateHP();checkEnd();}
function calcDmg(a,t){let m=1;if((a.el==='fire'&&t.el==='wood')||(a.el==='water'&&t.el==='fire')||(a.el==='thunder'&&t.el==='water')||(a.el==='wood'&&t.el==='earth')||(a.el==='light'&&t.el==='dark'))m=1.3;return Math.floor(a.atk*m);}

function endTurn(){if(!S.myT)return;S.myT=false;S.sel=null;setTimeout(()=>{enemyTurn();},500);}
function enemyTurn(){addLog('敌方回合...','special');let pc=CARDS.filter(c=>c.cost<=S.turn);if(pc.length>0&&S.eField.length<4){let c=pc[Math.floor(Math.random()*pc.length)];S.eField.push({...c});addLog('敌方部署 '+c.name,'special');}
S.eField.forEach(e=>{if(S.field.length>0){let ti=Math.floor(Math.random()*S.field.length);let t=S.field[ti];let d=calcDmg(e,t);t.hp-=d;addLog(e.name+' 攻击 '+t.name+'，造成 '+d+' 点伤害！','damage');if(t.hp<=0){S.field.splice(ti,1);addLog(t.name+' 被击倒！','damage');}}else{S.pHP-=e.atk;addLog(e.name+' 直接攻击你，造成 '+e.atk+' 点伤害！','damage');}});
renderBf();renderHand();updateHP();if(checkEnd())return;
setTimeout(()=>{S.turn++;S.mana=Math.min(S.turn,S.maxM);S.myT=true;if(S.hand.length<8&&CARDS.length>0)S.hand.push({...CARDS[Math.floor(Math.random()*CARDS.length)]});addLog('第 '+S.turn+' 回合开始','special');renderMana();renderHand();},500);}

function updateHP(){let pb=document.getElementById('player-hp-bar'),eb=document.getElementById('enemy-hp-bar');let pp=(S.pHP/S.pMax)*100,ep=(S.eHP/S.eMax)*100;pb.style.width=pp+'%';eb.style.width=ep+'%';pb.className='hp-bar'+(pp<30?' low':pp<60?' medium':'');eb.className='hp-bar'+(ep<30?' low':ep<60?' medium':'');document.getElementById('player-hp-text').textContent=S.pHP+'/'+S.pMax+' HP';document.getElementById('enemy-hp-text').textContent=S.eHP+'/'+S.eMax+' HP';}
function addLog(txt,typ=''){let l=document.getElementById('battle-log');let e=document.createElement('div');e.className='log-entry log-'+typ;e.textContent='['+S.turn+'] '+txt;l.insertBefore(e,l.firstChild);}
function checkEnd(){if(S.pHP<=0){showRes(false);return true;}if(S.eHP<=0){showRes(true);return true;}return false;}
function showRes(v){let r=document.getElementById('battle-result'),t=document.getElementById('result-text'),d=document.getElementById('result-details');if(v){t.textContent='🏆 胜利!';t.className='result-text result-victory';d.textContent='+${15+S.turn*2} 金币 | +1 经验 | '+S.streak+'连';S.streak++;}else{t.textContent='💀 失败';t.className='result-text result-defeat';d.textContent='+5 金币（参与奖励）';S.streak=0;}r.classList.add('show');}
function closeBattleResult(){document.getElementById('battle-result').classList.remove('show');switchP('home');}
function retreat(){if(confirm('确定要撤退吗？')){S.pHP=0;showRes(false);}}

function renderAch(){document.getElementById('achievements-grid').innerHTML=ACHS.map(a=>`<div class="achievement ${a.unl?'unlocked':'locked'}"><div class="achievement-icon">${a.ic}</div><div class="achievement-info"><div class="a-name">${a.name}</div><div class="a-desc">${a.desc}</div><div class="a-reward">🎁 ${a.rew}</div></div></div>`).join('');}

let storyStep=0;
function advanceStory(){storyStep++;let texts=['"二位贤弟，今日我们在此桃园结为异姓兄弟，如何？"','"愿意！能与你二位结为兄弟，是我一生的荣幸。"','"好！从今往后，我们同心协力，匡扶汉室！"','"兄长说得对！我们兄弟三人当共创大业！"','【刘备、关羽、张飞在桃园结为异姓兄弟】','"报——！前方发现黄巾贼踪迹！"'];document.getElementById('story-text').textContent=texts[storyStep]||'【第一章完】';if(storyStep>=texts.length-1)document.getElementById('story-choices').innerHTML='<div class="story-choice" onclick="showToast(\'第一章已完成！\')">进入第二章</div>';}

function showToast(msg){let t=document.getElementById('toast');t.textContent=msg;t.classList.add('show');setTimeout(()=>t.classList.remove('show'),2000);}
document.querySelectorAll('.filter-btn').forEach(b=>b.addEventListener('click',()=>{document.querySelectorAll('.filter-btn').forEach(x=>x.classList.remove('active'));b.classList.add('active');}));
renderCol();renderAch();
</script>
</body>
</html>