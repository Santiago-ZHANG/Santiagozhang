
        spawnBeam(isPlayer,lane,atkSlot);
        spawnHitParticles(defPos.x,defPos.y,atk.element,isCrit);
        if(isCrit){triggerFlash('#ffffff',0.18);spawnCritText(defPos.x,defPos.y);}
        addFloatText((isCrit?'💥 ':'')+dmg,defPos.x,defPos.y-20,isCrit?'#ffd700':'#ff5252',isCrit?28:22);
        addLog(atk.name+' -> '+def.name+' '+dmg+(isCrit?' (暴击!)':''),isCrit?'crit':'info');
        if(def.currentHp<=0){addLog(def.name+' 阵亡！','crit');spawnDeathParticles(defPos.x,defPos.y,def.rarity);}
        updateUI();
        await delay(250);
      }
    }
  }
}
function getCardPos(isPlayer,lane,slot){
  const laneW=W/3;
  const baseY=isPlayer? H*0.56:H*0.22;
  const baseX=laneW*lane+laneW/2;
  const x=baseX+(slot-1)*75;
  const y=baseY+slot*12;
  return {x,y};
}
async function playAttackAnim(from,to,isCrit,elem,defPos,isPlayer){
  const dur=isCrit?400:280;
  const steps=24;
  const st=dur/steps;
  const len=Math.sqrt((to.x-from.x)*(to.x-from.x)+(to.y-from.y)*(to.y-from.y))||1;
  for(let i=0;i<Math.floor(steps*0.2);i++){
    const t=i/(steps*0.2);
    const dx=to.x-from.x,dy=to.y-from.y;
    const nx=dx/len,ny=dy/len;
    ctx.clearRect(0,0,W,H);drawBg();renderBattle();
    drawAttacker(from.x-nx*6*t,from.y-ny*6*t,1-t*0.06,isCrit,elem);
    await st;
  }
  for(let i=Math.floor(steps*0.2);i<Math.floor(steps*0.65);i++){
    const t=(i-steps*0.2)/(steps*0.45);
    const ease=1-(1-t)*(1-t);
    const dx=to.x-from.x,dy=to.y-from.y;
    const nx=dx/len,ny=dy/len;
    ctx.clearRect(0,0,W,H);drawBg();renderBattle();
    drawAttacker(from.x+nx*len*ease,from.y+ny*len*ease,1+Math.sin(t*Math.PI)*0.22,isCrit,elem);
    await st;
  }
  for(let i=Math.floor(steps*0.65);i<=steps;i++){
    const t=(i-steps*0.65)/(steps*0.35);
    const bounce=Math.sin(t*Math.PI)*(1-t)*8;
    const dx=to.x-from.x,dy=to.y-from.y;
    const nx=dx/len,ny=dy/len;
    ctx.clearRect(0,0,W,H);drawBg();renderBattle();
    drawAttacker(to.x-nx*bounce*(1-t),to.y-ny*bounce*(1-t),1-(1-t)*0.15,isCrit&&t<0.3,elem);
    await st;
  }
}
function drawAttacker(x,y,scale,isCrit,elem){
  const ec=elem&&EC[elem]?EC[elem]:'#ffffff';
  ctx.save();ctx.translate(x,y);ctx.scale(scale,scale);
  ctx.shadowBlur=isCrit?40:20;ctx.shadowColor=isCrit?'#ffd700':ec;
  ctx.fillStyle=isCrit?'rgba(255,215,0,0.3)':'rgba(255,255,255,0.15)';
  ctx.beginPath();ctx.arc(0,0,48,0,Math.PI*2);ctx.fill();
  ctx.strokeStyle=isCrit?'#ffd700':ec;ctx.lineWidth=4;
  ctx.beginPath();ctx.arc(0,0,48,0,Math.PI*2);ctx.stroke();
  if(isCrit){ctx.strokeStyle='#ffd700';ctx.lineWidth=3;ctx.beginPath();ctx.moveTo(-20,-20);ctx.lineTo(20,20);ctx.moveTo(20,-20);ctx.lineTo(-20,20);ctx.stroke();}
  ctx.restore();
}
function spawnHitParticles(x,y,elem,isCrit){
  const ec=elem&&EC[elem]?EC[elem]:'#ff5252';
  const colors=isCrit?['#ffd700','#ffffff','#ff8c00','#ff5252']:['#ff5252','#ff8c00','#ffffff',ec];
  for(let i=0;i<(isCrit?28:16);i++){const a=Math.random()*Math.PI*2;const sp=100+Math.random()*180;particles.push({x,y,vx:Math.cos(a)*sp,vy:Math.sin(a)*sp-50,color:colors[Math.floor(Math.random()*colors.length)],size:3+Math.random()*(isCrit?8:5),life:0.5+Math.random()*0.4,maxLife:0.9,alive:true});}
}
function spawnDeathParticles(x,y,rarity){
  const rc=rarity&&RC[rarity]?RC[rarity]:'#9c9cff';
  const colors=['#9932cc','#4b0082','#ff1493','#ffffff',rc,'#1a0a2e'];
  for(let i=0;i<35;i++){const a=Math.random()*Math.PI*2;const sp=80+Math.random()*200;particles.push({x,y,vx:Math.cos(a)*sp,vy:Math.sin(a)*sp-80,color:colors[Math.floor(Math.random()*colors.length)],size:4+Math.random()*8,life:0.6+Math.random()*0.5,maxLife:1.1,alive:true});}
}
function spawnDeployParticles(x,y,rarity){
  const rc=rarity&&RC[rarity]?RC[rarity]:'#ffffff';
  for(let i=0;i<20;i++){const a=Math.random()*Math.PI*2;const sp=60+Math.random()*120;particles.push({x,y,vx:Math.cos(a)*sp,vy:Math.sin(a)*sp-40,color:['#ffffff','#ffd700','#64b5f6',rc][Math.floor(Math.random()*4)],size:3+Math.random()*6,life:0.4+Math.random()*0.3,maxLife:0.7,alive:true});}
}
function spawnVictoryParticles(){for(let i=0;i<80;i++){setTimeout(function(){particles.push({x:Math.random()*W,y:-10,vx:(Math.random()-0.5)*140,vy:150+Math.random()*120,color:Math.random()<0.5?'#ffd700':'#ff8c00',size:3+Math.random()*6,life:1.5+Math.random()*0.8,maxLife:2.3,alive:true});},i*25);}}
function spawnCritText(x,y){floatTexts.push({text:'💥 CRIT!',x:x,y:y-30,color:'#ffd700',size:24,alpha:1,alive:true,vy:-30});}
function spawnDirectBeam(isPlayer,lane){const y1=isPlayer?H*0.55:H*0.25;const y2=isPlayer?H*0.15:H*0.82;const x=W/3*lane+W/6;beams.push({x:x,y:y1,ex:x,ey:y2,color:isPlayer?'#ff5722':'#2196f3',t:0,dur:0.4,alive:true,w:18});beams.push({x:x,y:y1,ex:x,ey:y2,color:'#ffffff',t:0,dur:0.4,alive:true,w:4});}
function spawnBeam(isPlayer,lane,slot){const y1=isPlayer?H*0.52:H*0.28;const y2=isPlayer?H*0.28:H*0.52;const x=W/3*lane+W/6+(slot-1)*50;beams.push({x:x,y:y1,ex:x,ey:y2,color:isPlayer?'#2196f3':'#ff5722',t:0,dur:0.3,alive:true,w:14});beams.push({x:x,y:y1,ex:x,ey:y2,color:'#ffffff',t:0,dur:0.3,alive:true,w:3});}
function triggerFlash(color,alpha){screenFlash={color:color,alpha:alpha,dur:alpha*1000,el:0};}
function addFloatText(text,x,y,color,size){floatTexts.push({text:text,x:x,y:y,color:color||'#fff',size:size||20,alpha:1,alive:true,vy:-50});}
async function delay(ms){return new Promise(function(r){setTimeout(r,ms);});}
function addLog(msg,cls){cls=cls||'';var el=document.getElementById('log-entries');if(!el)return;var div=document.createElement('div');div.className='log-entry'+(cls?' '+cls:'');div.textContent=msg;el.insertBefore(div,el.firstChild);while(el.children.length>15)el.removeChild(el.lastChild);}
function showTurnIndicator(txt){var el=document.getElementById('turn-indicator');if(el){el.textContent=txt;el.classList.add('show');}}
function hideTurnIndicator(){var el=document.getElementById('turn-indicator');if(el)el.classList.remove('show');}
function updateUI(){document.getElementById('turn-display')&&(document.getElementById('turn-display').textContent=G.turn||1);document.getElementById('streak')&&(document.getElementById('streak').textContent=G.streak||0);var ep=Math.max(0,Math.round((G.enemyHp/G.enemyMaxHp)*100));var pp=Math.max(0,Math.round((G.playerHp/G.playerMaxHp)*100));document.getElementById('enemy-hp-bar')&&(document.getElementById('enemy-hp-bar').style.width=ep+'%');document.getElementById('player-hp-bar')&&(document.getElementById('player-hp-bar').style.width=pp+'%');document.getElementById('enemy-hp-txt')&&(document.getElementById('enemy-hp-txt').textContent=Math.max(0,G.enemyHp)+'/'+G.enemyMaxHp);document.getElementById('player-hp-txt')&&(document.getElementById('player-hp-txt').textContent=Math.max(0,G.playerHp)+'/'+G.playerMaxHp);document.getElementById('enemy-name')&&(document.getElementById('enemy-name').textContent=G.enemy&&G.enemy.name?G.enemy.name:'敌方');updateManaDisplay();if(G.enemyHp<=0)G.victory=true;if(G.playerHp<=0)G.victory=false;}
function updateManaDisplay(){var el=document.getElementById('mana-gems');if(!el)return;var html='';for(var i=0;i<G.maxMana;i++){var full=i<G.mana;var pulse=full&&G.mana>=G.maxMana?' pulse':'';html+='<div class="gem'+(full?' full'+pulse:'')+'"></div>';}el.innerHTML=html;var mt=document.getElementById('mana-txt');if(mt)mt.textContent=G.mana+'/'+G.maxMana;}
function showResult(){var rs=document.getElementById('result-screen');var ri=document.getElementById('result-icon');var rt=document.getElementById('result-text');var rr=document.getElementById('result-reward');if(G.victory===true){ri.textContent='🏆';rt.textContent='胜利！';rt.className='result-text win';G.streak++;var gold=50+Math.floor(Math.random()*30);var gem=2+Math.floor(Math.random()*3);rr.textContent='+'+gold+' 金币 · +'+gem+' 宝石';G.gold=(G.gold||1280)+gold;G.gem=(G.gem||50)+gem;document.getElementById('gold-display')&&(document.getElementById('gold-display').textContent=G.gold);document.getElementById('gem-display')&&(document.getElementById('gem-display').textContent=G.gem);spawnVictoryParticles();}else{ri.textContent='💀';rt.textContent='战败';rt.className='result-text lose';rr.textContent='再接再厉！';G.streak=0;}rs.style.display='flex';}
function hideResult(){document.getElementById('result-screen')&&(document.getElementById('result-screen').style.display='none');}
function surrender(){if(G.animating||G.victory!==null)return;G.victory=false;showResult();}
function restartGame(){hideResult();particles=[];beams=[];floatTexts=[];ctx.clearRect(0,0,W,H);initGame();}
function startGame(){document.getElementById('start-screen')&&(document.getElementById('start-screen').style.display='none');initGame();requestAnimationFrame(gameLoop);}
function renderBattle(){
  ctx.fillStyle='#0a0a14';ctx.fillRect(0,0,W,H);
  var laneW=W/3;
  for(var i=0;i<3;i++){
    var lx=i*laneW;
    var hasPlayer=G.playerField&&G.playerField[i]&&G.playerField[i].some(function(c){return c&&c.currentHp>0;});
    var hasEnemy=G.enemyField&&G.enemyField[i]&&G.enemyField[i].some(function(c){return c&&c.currentHp>0;});
    ctx.fillStyle=hasPlayer?'rgba(26,115,232,0.12)':'rgba(26,115,232,0.04)';ctx.fillRect(lx,H*0.35,laneW,H*0.38);
    if(hasPlayer){ctx.strokeStyle='rgba(26,115,232,0.4)';ctx.lineWidth=2;ctx.strokeRect(lx+2,H*0.35+2,laneW-4,H*0.38-4);}
    ctx.fillStyle=hasEnemy?'rgba(220,67,53,0.12)':'rgba(220,67,53,0.04)';ctx.fillRect(lx,0,laneW,H*0.35);
    if(hasEnemy){ctx.strokeStyle='rgba(220,67,53,0.4)';ctx.lineWidth=2;ctx.strokeRect(lx+2,2,laneW-4,H*0.35-4);}
    if(i>0){ctx.strokeStyle='rgba(95,99,104,0.25)';ctx.lineWidth=1;ctx.beginPath();ctx.moveTo(lx,0);ctx.lineTo(lx,H);ctx.stroke();}
  }
  ctx.strokeStyle='rgba(95,99,104,0.2)';ctx.setLineDash([8,8]);ctx.beginPath();ctx.moveTo(0,H*0.35);ctx.lineTo(W,H*0.35);ctx.stroke();ctx.beginPath();ctx.moveTo(0,H*0.73);ctx.lineTo(W,H*0.73);ctx.stroke();ctx.setLineDash([]);
  var mg=ctx.createLinearGradient(0,0,W,0);mg.addColorStop(0,'rgba(100,181,246,0)');mg.addColorStop(0.5,'rgba(100,181,246,0.15)');mg.addColorStop(1,'rgba(100,181,246,0)');ctx.fillStyle=mg;ctx.fillRect(0,H*0.35,W,5);ctx.fillRect(0,H*0.73,W,5);
  if(G.playerField){for(var lane=0;lane<3;lane++){G.playerField[lane].forEach(function(card,slot){if(card&&card.currentHp>0){var pos=getCardPos(true,lane,slot);drawCardOnCanvas(pos.x,pos.y,card,true);}});}}
  if(G.enemyField){for(var lane=0;lane<3;lane++){G.enemyField[lane].forEach(function(card,slot){if(card&&card.currentHp>0){var pos=getCardPos(false,lane,slot);drawCardOnCanvas(pos.x,pos.y,card,false);}});}}
  floatTexts.forEach(function(ft){ctx.save();ctx.globalAlpha=Math.max(0,ft.alpha);ctx.font='bold '+ft.size+'px Microsoft YaHei';ctx.textAlign='center';ctx.shadowBlur=10;ctx.shadowColor=ft.color;ctx.fillStyle='#000';ctx.fillText(ft.text,ft.x+2,ft.y+2);ctx.fillStyle=ft.color;ctx.fillText(ft.text,ft.x,ft.y);ctx.restore();});floatTexts=floatTexts.filter(function(f){return f.alive;});
}
function drawCardOnCanvas(x,y,card,isPlayer){
  var w=68,h=90;
  var rc=card.rarity&&RC[card.rarity]?RC[card.rarity]:'#9e9e9e';
  var ec=card.element&&EC[card.element]?EC[card.element]:'#888';
  ctx.save();ctx.translate(x,y);
  ctx.shadowBlur=isPlayer?15:10;ctx.shadowColor=rc;ctx.strokeStyle=rc;ctx.lineWidth=2.5;ctx.beginPath();ctx.roundRect(-w/2,-h/2,w,h,7);ctx.stroke();
  ctx.shadowBlur=0;ctx.fillStyle='#0c0c20';ctx.beginPath();ctx.roundRect(-w/2,-h/2,w,h,7);ctx.fill();
  var grad=ctx.createLinearGradient(-w/2,0,w/2,0);grad.addColorStop(0,rc+'cc');grad.addColorStop(1,rc+'44');ctx.fillStyle=grad;ctx.beginPath();ctx.roundRect(-w/2,-h/2,w,h*0.2,7);ctx.fill();
  ctx.fillStyle='rgba(30,80,200,0.9)';ctx.beginPath();ctx.arc(-w/2+12,-h/2+16,9,0,Math.PI*2);ctx.fill();ctx.fillStyle='#fff';ctx.font='bold 10px Microsoft YaHei';ctx.textAlign='center';ctx.fillText(card.cost,-w/2+12,-h/2+20);
  ctx.fillStyle='#fff';ctx.font='bold 9px Microsoft YaHei';ctx.textAlign='center';ctx.fillText(card.name.substring(0,5),2,-h/2+13);
  ctx.fillStyle=ec;ctx.fillRect(-w/2+4,-h/2+20,w-8,2);
  ctx.font='30px serif';ctx.textAlign='center';ctx.fillText(card.emoji||'🃏',0,-3);
  var hpPct=Math.max(0,card.currentHp/card.hp);ctx.fillStyle='#111';ctx.fillRect(-w/2+4,h/2-22,w-8,6);ctx.fillStyle=hpPct>0.5?'#4caf50':hpPct>0.25?'#ff9800':'#f44336';ctx.fillRect(-w/2+4,h/2-22,(w-8)*hpPct,6);
  ctx.font='bold 11px Microsoft YaHei';ctx.textAlign='left';ctx.fillStyle='#ff5252';ctx.fillText('⚔'+card.atk,-w/2+4,h/2-8);ctx.textAlign='right';ctx.fillStyle='#69f0ae';ctx.fillText('❤'+(card.currentHp||card.hp),w/2-4,h/2-8);
  var rarLabel=card.rarity?card.rarity.toUpperCase():'N';ctx.fillStyle=rc;ctx.font='bold 7px Microsoft YaHei';ctx.textAlign='right';ctx.fillText(rarLabel,w/2-4,-h/2+13);
  ctx.restore();
}
function updateParticles(dt){
  particles.forEach(function(p){p.x+=p.vx*dt;p.y+=p.vy*dt;p.vy+=100*dt;p.life-=dt;if(p.life<=0)p.alive=false;});particles=particles.filter(function(p){return p.alive;});
  beams.forEach(function(b){b.t+=dt;if(b.t>=b.dur)b.alive=false;});beams=beams.filter(function(b){return b.alive;});
  floatTexts.forEach(function(f){f.y+=f.vy*dt;f.alpha-=dt*1.5;if(f.alpha<=0)f.alive=false;});floatTexts=floatTexts.filter(function(f){return f.alive;});
  if(screenFlash.color){screenFlash.el+=dt*1000;if(screenFlash.el>=screenFlash.dur)screenFlash.color=null;}
}
function renderParticles(){
  particles.forEach(function(p){var alpha=Math.max(0,p.life/p.maxLife);ctx.save();ctx.globalAlpha=alpha;ctx.shadowBlur=10;ctx.shadowColor=p.color;ctx.fillStyle=p.color;ctx.beginPath();ctx.arc(p.x,p.y,p.size*(0.3+alpha*0.7),0,Math.PI*2);ctx.fill();ctx.restore();});
  beams.forEach(function(b){var prog=b.t/b.dur;var alpha=1-prog;ctx.save();ctx.globalAlpha=alpha;ctx.strokeStyle=b.color;ctx.lineWidth=b.w||12;ctx.shadowBlur=25;ctx.shadowColor=b.color;ctx.lineCap='round';ctx.beginPath();ctx.moveTo(b.x,b.y);ctx.lineTo(b.x+(b.ex-b.x)*Math.min(prog*1.2,1),b.y+(b.ey-b.y)*Math.min(prog*1.2,1));ctx.stroke();ctx.strokeStyle='#fff';ctx.lineWidth=b.w?Math.max(2,b.w/4):3;ctx.shadowBlur=0;ctx.beginPath();ctx.moveTo(b.x,b.y);ctx.lineTo(b.x+(b.ex-b.x)*Math.min(prog*1.2,1),b.y+(b.ey-b.y)*Math.min(prog*1.2,1));ctx.stroke();ctx.restore();});
  if(screenFlash.color){var a2=screenFlash.alpha*(1-screenFlash.el/screenFlash.dur);ctx.save();ctx.globalAlpha=Math.max(0,a2);ctx.fillStyle=screenFlash.color;ctx.fillRect(0,0,W,H);ctx.restore();}
}
var lastTime=0;
function gameLoop(ts){var dt=Math.min((ts-lastTime)/1000,0.05);lastTime=ts;ctx.clearRect(0,0,W,H);drawBg();updateParticles(dt);renderBattle();renderParticles();requestAnimationFrame(gameLoop);}
drawBg();renderBattle();
</script>
</body>
</html>
