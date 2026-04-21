+'/'+ST.losses+'</div><div class="rsl">战绩</div></div>';
$('rac').innerHTML='<button class="rbtn rbk" onclick="closeRes()">返回首页</button><button class="rbtn rga" onclick="restart()">再来一局</button>';
updTop()}
function closeRes(){$('res').classList.remove('act')}
function restart(){$('res').classList.remove('act');startBattle()}
function unlockAch(id){var a=ST.achs[id];if(a&&!a.unlocked){a.unlocked=true;a.p=a.t;if(cur==='ach')renderAchs();toast('🏅 成就解锁：'+a.ic+a.n+'！奖励：'+a.rw,'g')}}
function exitBat(){$('bat').classList.remove('act');ST.active=false;cur='home'}
function sur(){mdl('投降','确定要投降吗？\n\n投降将扣除一颗宝石。',[{l:'取消',t:'mc',f:'closeM()'},{l:'确认投降',t:'mr',f:'doSur()'}])}
function doSur(){closeM();ST.active=false;ST.losses++;ST.streak=0;ST.gems=Math.max(0,ST.gems-1);updTop();addLog('🏳️ 你投降了！','at');setTimeout(function(){$('bat').classList.remove('act');cur='home';toast('🏳️ 投降成功！-1 💎','r')},500)}
// INIT
$('app').appendChild(mkHome());
$('app').appendChild(mkCol());
$('app').appendChild(mkDeck());
$('app').appendChild(mkShop());
$('app').appendChild(mkStory());
$('app').appendChild(mkAch());
initFrow();
renderCol();
renderDeck();
renderDkPick();
renderAchs();
renderChaps();
updTop();
nav('home');
</script>
</body>
</html>
