<!DOCTYPE html>
<html lang="zh-CN">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>卡灵战境</title>
<link rel="stylesheet" href="game.css">
</head>
<body>
<div id="top"><div class="logo">卡灵战境</div><div id="hdr"><span class="ri" id="tg">💎 128</span><span class="ri" id="tc">🃏 8</span></div></div>
<div id="app"></div>
<div id="nav"><div class="nb on" id="nb-home" onclick="nav('home')"><div class="nbi">🏠</div>首页</div><div class="nb" id="nb-col" onclick="nav('col')"><div class="nbi">🃏</div>收藏</div><div class="nb" id="nb-deck" onclick="nav('deck')"><div class="nbi">📚</div>卡组</div><div class="nb" id="nb-shop" onclick="nav('shop')"><div class="nbi">🏪</div>商店</div><div class="nb" id="nb-story" onclick="nav('story')"><div class="nbi">📖</div>剧情</div></div>
<div id="tost"></div>
<div id="modal"><div class="mo"><h3 id="mom"></h3><p id="mop"></p><div class="mb" id="mob"></div></div></div>
<div id="res"><div class="re" id="rem"></div><div class="rt" id="rtm"></div><div class="rs" id="rsu"></div><div id="rst"></div><div id="rac"></div></div>
<div id="sov"><div class="sbg" onclick="closeSt()"></div><div class="sd"><div id="ssp"></div><div id="stx"></div><div id="sch"></div></div></div>
<div id="cdd"><div class="cdbg" onclick="closeCD()"></div><div id="cdm"></div></div>
<div id="bat"><div class="bhdr"><button class="bbk" onclick="exitBat()">✕</button><div id="bti" class="bturn my">⚔️ 你的回合</div><div id="btxt">第 1 回合</div></div>
  <div class="bhp"><div class="bav">🤖</div><div class="bhx"><div class="bhn">敌方</div><div class="bhb"><div id="ehpf" class="bhf en" style="width:100%"></div></div><div class="bht">❤️ <span id="ehp">30</span> / 30</div></div><div class="bhv" id="ehv">30</div></div>
  <div class="bhp" style="padding:8px 13px"><div class="bav">🧙</div><div class="bhx"><div class="bhn">你</div><div class="bhb"><div id="phpf" class="bhf pl" style="width:100%"></div></div><div class="bht"><span id="php">30</span> / 30 ❤️</div></div><div class="bhv" id="phv">30</div></div>
  <div id="bfld"><div class="lane" id="fl0"></div><div class="ld"></div><div class="lane" id="fl1"></div><div class="ld2"></div><div class="lane" id="fl2"></div><div class="ld"></div><div class="lane" id="fl3"></div><div class="ld"></div><div class="lane" id="fl4"></div></div>
  <div id="bhand-wrap"><div id="bhand"></div></div>
  <div class="bctrl"><div class="mana" id="mana"></div><button id="btnDep" class="abtn abtn-d" disabled onclick="deploy()">🚀 部署</button><button class="abtn abtn-e" onclick="endTurn()">⚡ 结束</button><button class="abtn abtn-s" onclick="surrender()">🏳️</button></div>
  <div id="blog"><div class="ll sy">🎴 战斗开始！选择手牌部署。</div></div>
</div>
<script src="cards.js"></script>
<script src="logic.js"></script>
</body>
</html>
