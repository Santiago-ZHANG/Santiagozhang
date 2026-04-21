showRes(win){$('res').classList.add('act');$('res').className=win?'vc':'df';$('rem').textContent=win?'🏆':'💀';$('rtm').textContent=win?'胜利!':'失败';$('rtm').className='rt '+(win?'rv':'rd');$('rsu').textContent=win?'恭喜！获得 💎×5':'再接再厉！';$('rst').innerHTML='<div><div class="rsv">'+ST.turn+'</div><div class="rsl">回合</div></div><div><div class="rsv">'+Math.max(0,ST.ph)+'</div><div class="rsl">剩余HP</div></div><div><div class="rsv">'+ST.wins+'胜/'+ST.losses+'负</div><div class="rsl">战绩</div></div>';$('rac').innerHTML='<button class="rbtn rbtn-b" onclick="closeRes()">返回首页</button><button class="rbtn rbtn-a" onclick="restart()">再来一局</button>';updTop()}
function closeRes(){$('res').classList.remove('act');nav('home')}
function restart(){$('res').classList.remove('act');startBattle()}
function unlockAch(id){var a=ST.achs[id];if(a&&!a.u){a.u=true;a.p=a.t;if(cur==='ach')renderAchs();toast('🏅 成就解锁：'+a.ic+a.n+'！奖励：'+a.rw,'g')}}
function exitBat(){$('bat').classList.remove('act');ST.active=false;nav('home')}
function surrender(){mdl('投降','确定要投降吗？\n\n投降将扣除一颗宝石。',[{l:'取消',c:'mbtn-c',f:'closeM()'},{l:'确认投降',c:'mbtn-c',f:'doSur()'}])}
function doSur(){closeM();ST.active=false;ST.losses++;ST.gems=Math.max(0,ST.gems-1);updTop();addLog('🏳️ 你投降了！','at');setTimeout(function(){$('bat').classList.remove('act');nav('home');toast('🏳️ 投降！-1 💎','r')},500)}
// INIT
$('app').appendChild(mkHome());
$('app').appendChild(mkCol());
$('app').appendChild(mkDeck());
$('app').appendChild(mkShop());
$('app').appendChild(mkStory());
$('app').appendChild(mkAch());
updTop();
