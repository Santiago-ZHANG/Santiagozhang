+battle.lanes[i].map((cid,ci)=>renderBattleCard(cid,true,i,ci)).join('')}</div></div>`).join('');
  document.getElementById('handCards').innerHTML=battle.hand.map(cid=>{const c=getCard(cid);if(!c)return'';const canPlay=c.cost<=battle.mana;return`<div class="hand-card${!canPlay?' style="opacity:0.4"':''}" onclick="playCard(${cid})"><div class="hc-cost">${c.cost}</div><div class="hc-img">${c.emoji||'⚔️'}</div><div class="hc-name">${c.name}</div></div>`;}).join('');
  document.getElementById('btnAttack').disabled=battle.phase==='deploy';
  document.getElementById('btnPower').disabled=battle.fullPowerUsed||battle.mana<battle.maxMana||battle.phase!=='deploy';
}
function renderBattleCard(cid,isPlayer,lane,cardIdx){
  const c=getCard(cid);if(!c)return'';
  const atk=c.atk;const hp=c.hp;
  return`<div class="battle-card" style="cursor:${isPlayer?'pointer':'default'}"><div class="bc-img">${c.emoji||'⚔️'}</div><div class="bc-info"><div class="bc-name">${c.name}</div><div class="bc-stats"><span class="bc-atk">⚔️${atk}</span><span class="bc-hp">♥${hp}</span></div></div>${isPlayer?`<div class="bc-cd">${c.spd||20}</div>`:''}</div>`;
}
function playCard(cid){
  if(battle.phase!=='deploy')return;
  const c=getCard(cid);if(!c||c.cost>battle.mana){showToast('法力不足！');return;}
  const lane=battle.lanes.findIndex(l=>l.length<5);
  if(lane<0){showToast('所有线路已满！');return;}
  battle.mana-=c.cost;battle.hand=battle.hand.filter(id=>id!==cid);battle.lanes[lane].push(cid);
  addLog(`部署 ${c.name} 到${['左','中','右'][lane]}路`,'info');
  setTimeout(()=>renderBattle(),300);
}
function aiDeploy(){
  for(let i=0;i<3;i++){
    if(battle.enemyHand.length>0&&battle.enemyLanes[i].length<3){
      const cid=battle.enemyHand.pop();if(cid!==undefined)battle.enemyLanes[i].push(cid);
      if(battle.enemyHand.length===0)break;
    }
  }
}
function executeBattlePhase(){
  if(battle.phase==='deploy'){battle.phase='attack';renderBattle();}
  for(let i=0;i<3;i++){
    const pCards=battle.lanes[i];const eCards=battle.enemyLanes[i];
    if(pCards.length===0||eCards.length===0)continue;
    for(const pcid of pCards){
      const pc=getCard(pcid);if(!pc)continue;let atk=pc.atk;
      if(battle.fullPower)atk=Math.floor(atk*1.5);
      const ecid=eCards[0];const ec=getCard(ecid);if(!ec)continue;
      let ehp=ec.hp;const bonus=getElementBonus(pc.element,ec.element);const finalAtk=Math.floor(atk*bonus);
      ehp-=finalAtk;
      addLog(`${pc.name} → ${ec.name} ${bonus>1?'(克制!'+Math.floor(bonus*100)+'%)':''} ${finalAtk}伤害`,'dmg');
      if(ehp<=0){battle.enemyLanes[i]=battle.enemyLanes[i].slice(1);addLog(`${ec.name} 被击倒！`,'info');}else{ec.hp=ehp;}
    }
    for(const ecid of eCards){
      const ec=getCard(ecid);if(!ec)continue;let eatk=ec.atk;
      if(pCards.length>0){
        const pcid=pCards[0];const pc=getCard(pcid);if(!pc)continue;
        let php=pc.hp;const cbonus=getElementBonus(ec.element,pc.element);const finalEAtk=Math.floor(eatk*cbonus);
        php-=finalEAtk;
        addLog(`${ec.name} ← ${pc.name} 反击${finalEAtk}伤害`,'dmg');
        if(php<=0){battle.lanes[i]=battle.lanes[i].slice(1);addLog(`${pc.name} 被击倒！`,'info');}else{pc.hp=php;}
      }else{
        const dmg=Math.floor(eatk*0.3);battle.playerHp-=dmg;
        addLog(`${ec.name} 直接攻击！造成 ${dmg} 伤害`,'dmg');
      }
    }
  }
  for(let i=0;i<3;i++){
    if(battle.lanes[i].length===0&&battle.enemyLanes[i].length>0){
      const ecid=battle.enemyLanes[i][0];const ec=getCard(ecid);if(!ec)continue;
      const dmg=Math.floor(ec.atk*0.5);battle.playerHp-=dmg;
      addLog(`${ec.name} 趁机攻击！造成 ${dmg} 伤害`,'dmg');
    }
  }
  renderBattle();checkBattleEnd();
}
function getElementBonus(atkElem,defElem){
  const chart={'fire':'wood','water':'fire','wood':'earth','thunder':'water','light':'dark','dark':'light','earth':'thunder'};
  return chart[atkElem]===defElem?1.3:1.0;
}
function activateFullPower(){
  if(battle.fullPowerUsed||battle.mana<battle.maxMana)return;
  battle.fullPower=true;battle.fullPowerUsed=true;
  document.getElementById('powerBanner').classList.add('active');
  document.getElementById('btnPower').classList.add('active');
  addLog('⚡ 全力一击激活！本回合攻击+50%！','info');renderBattle();
}
function endTurn(){
  battle.turn++;battle.mana=Math.min(battle.maxMana,battle.mana+1);battle.phase='deploy';battle.fullPower=false;
  document.getElementById('powerBanner').classList.remove('active');
  document.getElementById('btnPower').classList.remove('active');
  const allDeck=state.decks.find(d=>d.id===state.currentDeck)?.cards||[1,2,3];
  const pool=shuffle([...allDeck]);
  if(battle.hand.length<8&&pool.length>0)battle.hand.push(pool[0]);
  aiDeploy();renderBattle();
  addLog(`回合 ${battle.turn} 开始，法力+1，当前${battle.mana}/${battle.maxMana}`,'info');
}
function checkBattleEnd(){
  if(battle.playerHp<=0)endBattle(false);
  else if(battle.enemyLanes.every(l=>l.length===0))endBattle(true);
}
function endBattle(victory){
  const overlay=document.getElementById('battleResult');
  overlay.className='battle-result '+(victory?'victory':'defeat')+' active';
  document.getElementById('resultTitle').textContent=victory?'🏆 胜利！':'💀 失败...';
  if(victory){
    const reward=100+(battle.turn-1)*20+(battle.fullPower?50:0);
    state.coins+=reward;state.wins++;state.streak++;
    if(state.streak>=5&&!state.achievements[1].unlocked){state.achievements[1].unlocked=true;state.achievements[1].progress='5/5';}
    if(state.wins>=10&&!state.achievements[2].unlocked){state.achievements[2].unlocked=true;state.achievements[2].progress='10/10';}
    if(!state.achievements[5].unlocked&&battle.fullPower){state.achievements[5].unlocked=true;state.achievements[5].progress='1/1';}
    document.getElementById('resultReward').textContent='+'+reward+' 💰';
    addLog('🏆 战斗胜利！获得 '+reward+' 金币','info');
  }else{state.losses++;state.streak=0;document.getElementById('resultReward').textContent='再来一局？';}
  document.getElementById('menuCoins').textContent=state.coins;
  document.getElementById('menuWinRate').textContent=Math.round(state.wins/(state.wins+state.losses)*100)+'%';
  document.getElementById('menuStreak').textContent=state.streak+'连胜';
}
function closeBattleResult(){
  document.getElementById('battleResult').classList.remove('active','victory','defeat');
  showScreen('menu');
}
function addLog(msg,type){
  battle.log.unshift({msg,type});
  if(battle.log.length>20)battle.log.pop();
  document.getElementById('battleLog').innerHTML=battle.log.map(l=>`<div class="log-line ${l.type}">${l.msg}</div>`).join('');
}
function showToast(msg){
  const existing=document.querySelector('.toast');if(existing)existing.remove();
  const t=document.createElement('div');t.className='toast';t.textContent=msg;document.body.appendChild(t);
  setTimeout(()=>t.remove(),3000);
}
document.getElementById('menuCoins').textContent=state.coins;
document.getElementById('menuCards').textContent=state.collection.length;
document.getElementById('menuWinRate').textContent=Math.round(state.wins/(state.wins+state.losses)*100)+'%';
document.getElementById('menuStreak').textContent=state.streak+'连胜';
</script>
</body>
</html>
