
        const CARD_ELEMENTS = { fire: '🔥', water: '💧', wood: '🌿', thunder: '⚡', light: '✨', dark: '🌑', earth: '🪨' };
        const CARD_RARITIES = ['N', 'R', 'SR', 'SSR', 'UR'];
        
        const ALL_CARDS = [
            { id: 1, name: '火焰战士', cost: 2, attack: 15, hp: 20, element: 'fire', rarity: 'R' },
            { id: 2, name: '水流护卫', cost: 2, attack: 12, hp: 25, element: 'water', rarity: 'R' },
            { id: 3, name: '森林德鲁伊', cost: 3, attack: 18, hp: 22, element: 'wood', rarity: 'R' },
            { id: 4, name: '雷电法师', cost: 4, attack: 25, hp: 15, element: 'thunder', rarity: 'SR' },
            { id: 5, name: '圣光骑士', cost: 5, attack: 22, hp: 30, element: 'light', rarity: 'SR' },
            { id: 6, name: '暗影刺客', cost: 3, attack: 28, hp: 12, element: 'dark', rarity: 'SR' },
            { id: 7, name: '大地巨人', cost: 6, attack: 20, hp: 45, element: 'earth', rarity: 'R' },
            { id: 8, name: '龙焰领主', cost: 7, attack: 35, hp: 35, element: 'fire', rarity: 'SSR' },
            { id: 9, name: '海皇波塞冬', cost: 8, attack: 30, hp: 40, element: 'water', rarity: 'SSR' },
            { id: 10, name: '永恒橡树', cost: 6, attack: 15, hp: 50, element: 'wood', rarity: 'SSR' },
            { id: 11, name: '天罚之眼', cost: 9, attack: 50, hp: 25, element: 'thunder', rarity: 'UR' },
            { id: 12, name: '炽天使长', cost: 10, attack: 40, hp: 50, element: 'light', rarity: 'UR' },
            { id: 13, name: '炎魔领主', cost: 4, attack: 20, hp: 18, element: 'fire', rarity: 'R' },
            { id: 14, name: '潮汐之子', cost: 3, attack: 14, hp: 20, element: 'water', rarity: 'R' },
            { id: 15, name: '丛林虎', cost: 5, attack: 24, hp: 22, element: 'wood', rarity: 'SR' },
            { id: 16, name: '小火苗', cost: 1, attack: 8, hp: 10, element: 'fire', rarity: 'N' },
            { id: 17, name: '水珠', cost: 1, attack: 6, hp: 12, element: 'water', rarity: 'N' },
            { id: 18, name: '嫩芽', cost: 1, attack: 5, hp: 14, element: 'wood', rarity: 'N' },
        ];
        
        const ACHIEVEMENTS = [
            { id: 1, name: '初出茅庐', desc: '赢得第一场战斗', reward: '100金币', icon: '🎖️', unlocked: true },
            { id: 2, name: '连胜战士', desc: '达成3连胜', reward: '200金币', icon: '🔥', unlocked: true },
            { id: 3, name: '连胜大师', desc: '达成5连胜', reward: 'SSR卡牌', icon: '⚡', unlocked: false },
            { id: 4, name: '收藏家', desc: '收集50张不同卡牌', reward: '500金币', icon: '📚', unlocked: true },
            { id: 5, name: '传说猎人', desc: '获得一张UR卡牌', reward: 'UR卡自选', icon: '👑', unlocked: false },
            { id: 6, name: '章节完成者', desc: '通关第一章', reward: '300金币', icon: '📖', unlocked: true },
            { id: 7, name: '元素大师', desc: '使用所有7种元素各获胜10次', reward: '限定卡框', icon: '🎨', unlocked: false },
            { id: 8, name: '10级晋升', desc: '达到10级', reward: '500钻石', icon: '⭐', unlocked: true },
            { id: 9, name: '首次十连', desc: '进行第一次十连抽卡', reward: '10连抽券', icon: '🎁', unlocked: false },
            { id: 10, name: '卡组构建师', desc: '创建3套不同卡组', reward: '卡组栏位+1', icon: '🛠️', unlocked: true },
            { id: 11, name: '每日活跃', desc: '每天登录并完成3场战斗', reward: '50金币', icon: '📅', unlocked: false },
            { id: 12, name: '月卡用户', desc: '购买月卡', reward: '专属月卡卡框', icon: '💳', unlocked: false },
        ];
        
        let gameState = {
            playerHP: 30, playerMaxHP: 30,
            enemyHP: 30, enemyMaxHP: 30,
            mana: 0, maxMana: 10, turn: 1,
            isPlayerTurn: true,
            playerHand: [], playerField: [], enemyField: [],
            selectedCard: null, currentDeck: [], battleScore: 0, streak: 2,
        };
        
        function switchPanel(panelId) {
            document.querySelectorAll('.panel').forEach(p => p.classList.remove('active'));
            document.querySelectorAll('.nav-tab').forEach(t => t.classList.remove('active'));
            document.getElementById('panel-' + panelId).classList.add('active');
            document.querySelector(`[data-panel="${panelId}"]`).classList.add('active');
            if (panelId === 'collection') renderCollection();
            if (panelId === 'deck') renderDeckBuilder();
            if (panelId === 'achievements') renderAchievements();
            if (panelId === 'battle') initBattle();
        }
        
        document.querySelectorAll('.nav-tab').forEach(tab => {
            tab.addEventListener('click', () => switchPanel(tab.dataset.panel));
        });
        
        function renderCollection() {
            const grid = document.getElementById('collection-grid');
            grid.innerHTML = ALL_CARDS.map(card => `
                <div class="card" onclick="showToast('${card.name} - ${CARD_ELEMENTS[card.element]} ${card.rarity}卡')">
                    <div class="card-bg"></div>
                    <div class="card-cost">${card.cost}</div>
                    <div class="card-element">${CARD_ELEMENTS[card.element]}</div>
                    <div class="card-name">${card.name}</div>
                    <div class="card-stats"><span class="card-atk">⚔️${card.attack}</span><span class="card-hp">❤️${card.hp}</span></div>
                    <div class="card-rarity rarity-${card.rarity}">${card.rarity}</div>
                </div>
            `).join('');
        }
        
        function renderDeckBuilder() {
            const list = document.getElementById('deck-builder-list');
            list.innerHTML = ALL_CARDS.map(card => `
                <div class="deck-card-item ${gameState.currentDeck.includes(card.id) ? 'in-deck' : ''}" onclick="toggleDeckCard(${card.id})">
                    <div class="dc-cost">${card.cost}</div>
                    <div class="dc-name">${CARD_ELEMENTS[card.element]} ${card.name}</div>
                    <div class="dc-count">${gameState.currentDeck.filter(id => id === card.id).length}x</div>
                </div>
            `).join('');
            renderCurrentDeck();
        }
        
        function toggleDeckCard(cardId) {
            const idx = gameState.currentDeck.indexOf(cardId);
            if (idx > -1) gameState.currentDeck.splice(idx, 1);
            else if (gameState.currentDeck.length < 12) gameState.currentDeck.push(cardId);
            else { showToast('卡组已满！(12张)'); return; }
            renderDeckBuilder();
        }
        
        function renderCurrentDeck() {
            const list = document.getElementById('current-deck-list');
            const counts = {};
            gameState.currentDeck.forEach(id => counts[id] = (counts[id] || 0) + 1);
            list.innerHTML = Object.entries(counts).map(([id, count]) => {
                const card = ALL_CARDS.find(c => c.id === parseInt(id));
                return `<div class="deck-card-item in-deck"><div class="dc-cost">${card.cost}</div><div class="dc-name">${card.name}</div><div class="dc-count">x${count}</div></div>`;
            }).join('');
            document.querySelector('.deck-card-count').textContent = `${gameState.currentDeck.length}/12 张卡牌`;
        }
        
        function saveDeck() {
            if (gameState.currentDeck.length !== 12) { showToast('卡组需要12张卡牌！'); return; }
            showToast('✅ 卡组已保存！');
        }
        
        function clearDeck() { gameState.currentDeck = []; renderDeckBuilder(); }
        
        function initBattle() {
            gameState = { ...gameState, playerHP: 30, enemyHP: 30, mana: 0, maxMana: 10, turn: 1, isPlayerTurn: true,
                playerHand: shuffleArray([...ALL_CARDS]).slice(0, 5), playerField: [], enemyField: [], selectedCard: null, battleScore: 0 };
            renderMana(); renderBattleField(); renderHand(); updateHP();
            addLog('战斗开始!', 'special');
        }
        
        function shuffleArray(arr) {
            const a = [...arr];
            for (let i = a.length - 1; i > 0; i--) {
                const j = Math.floor(Math.random() * (i + 1));
                [a[i], a[j]] = [a[j], a[i]];
            }
            return a;
        }
        
        function renderMana() {
            const container = document.getElementById('mana-container');
            container.innerHTML = Array(10).fill(0).map((_, i) =>
                `<div class="mana-crystal ${i < gameState.mana ? 'filled' : ''}">${i + 1}</div>`
            ).join('');
            document.getElementById('current-mana').textContent = gameState.mana;
            document.getElementById('max-mana').textContent = gameState.maxMana;
        }
        
        function renderBattleField() {
            const playerField = document.getElementById('player-battlefield');
            const enemyField = document.getElementById('enemy-battlefield');
            playerField.innerHTML = gameState.playerField.map((card, i) => `
                <div class="battle-card can-attack" onclick="attackWithCard(${i})">
                    <div class="element">${CARD_ELEMENTS[card.element]}</div>
                    <div class="bc-cost">${card.cost}</div>
                    <div class="bc-name">${card.name}</div>
                    <div class="bc-atk">⚔️${card.attack}</div>
                    <div class="bc-hp">❤️${card.hp}</div>
                </div>
            `).join('') || '<div style="color: #555; font-size: 12px;">空</div>';
            enemyField.innerHTML = gameState.enemyField.map(card => `
                <div class="battle-card">
                    <div class="element">${CARD_ELEMENTS[card.element]}</div>
                    <div class="bc-cost">${card.cost}</div>
                    <div class="bc-name">${card.name}</div>
                    <div class="bc-atk">⚔️${card.attack}</div>
                    <div class="bc-hp">❤️${card.hp}</div>
                </div>
            `).join('') || '<div style="color: #555; font-size: 12px;">空</div>';
        }
        
        function renderHand() {
            const hand = document.getElementById('player-hand');
            const totalCards = gameState.playerHand.length;
            hand.innerHTML = gameState.playerHand.map((card, i) => {
                const offset = (i - (totalCards - 1) / 2) * 55;
                const playable = card.cost <= gameState.mana;
                return `<div class="hand-card ${playable ? 'playable' : ''}" style="left: calc(50% + ${offset}px - 45px);" onclick="selectHandCard(${i})">
                    <div class="hc-cost">${card.cost}</div>
                    <div style="font-size: 16px; margin: 4px 0;">${CARD_ELEMENTS[card.element]}</div>
                    <div class="hc-name">${card.name}</div>
                </div>`;
            }).join('');
        }
        
        function selectHandCard(index) {
            const card = gameState.playerHand[index];
            if (card.cost > gameState.mana) { showToast('法力不足！'); return; }
            gameState.selectedCard = index;
            addLog(`选择 ${card.name}，点击部署`, 'special');
            renderHand();
        }
        
        function deploySelected() {
            if (gameState.selectedCard === null) { showToast('请先选择一张手牌！'); return; }
            const card = gameState.playerHand[gameState.selectedCard];
            if (gameState.playerField.length >= 4) { showToast('战场已满！(最多4张)'); return; }
            gameState.mana -= card.cost;
            gameState.playerField.push({ ...card });
            gameState.playerHand.splice(gameState.selectedCard, 1);
            gameState.selectedCard = null;
            addLog(`部署 ${card.name}`, 'special');
            renderMana(); renderBattleField(); renderHand();
        }
        
        function attackWithCard(fieldIndex) {
            const attacker = gameState.playerField[fieldIndex];
            if (gameState.enemyField.length > 0) {
                const targetIdx = Math.floor(Math.random() * gameState.enemyField.length);
                const target = gameState.enemyField[targetIdx];
                const damage = calculateDamage(attacker, target);
                target.hp -= damage;
                attacker.hp -= Math.floor(damage * 0.3);
                addLog(`${attacker.name} 攻击 ${target.name}，造成 ${damage} 点伤害！`, 'damage');
                if (target.hp <= 0) { gameState.enemyField.splice(targetIdx, 1); addLog(`${target.name} 被击倒！`, 'damage'); }
                if (attacker.hp <= 0) { gameState.playerField.splice(fieldIndex, 1); addLog(`${attacker.name} 被反击！`, 'damage'); }
            } else {
                gameState.enemyHP -= attacker.attack;
                addLog(`${attacker.name} 直接攻击对方英雄，造成 ${attacker.attack} 点伤害！`, 'damage');
            }
            renderBattleField(); updateHP(); checkBattleEnd();
        }
        
        function calculateDamage(attacker, defender) {
            let mult = 1;
            if ((attacker.element === 'fire' && defender.element === 'wood') ||
                (attacker.element === 'water' && defender.element === 'fire') ||
                (attacker.element === 'thunder' && defender.element === 'water') ||
                (attacker.element === 'wood' && defender.element === 'earth') ||
                (attacker.element === 'light' && defender.element === 'dark')) mult = 1.3;
            return Math.floor(attacker.attack * mult);
        }
        
        function endTurn() {
            if (!gameState.isPlayerTurn) return;
            gameState.isPlayerTurn = false;
            gameState.selectedCard = null;
            setTimeout(() => { enemyTurn(); }, 500);
        }
        
        function enemyTurn() {
            addLog('敌方回合...', 'special');
            const playableCards = ALL_CARDS.filter(c => c.cost <= gameState.turn);
            if (playableCards.length > 0 && gameState.enemyField.length < 4) {
                const card = playableCards[Math.floor(Math.random() * playableCards.length)];
                gameState.enemyField.push({ ...card });
                addLog(`敌方部署 ${card.name}`, 'special');
            }
            gameState.enemyField.forEach((enemy) => {
                if (gameState.playerField.length > 0) {
                    const targetIdx = Math.floor(Math.random() * gameState.playerField.length);
                    const target = gameState.playerField[targetIdx];
                    const damage = calculateDamage(enemy, target);
                    target.hp -= damage;
                    addLog(`${enemy.name} 攻击 ${target.name}，造成 ${damage} 点伤害！`, 'damage');
                    if (target.hp <= 0) { gameState.playerField.splice(targetIdx, 1); addLog(`${target.name} 被击倒！`, 'damage'); }
                } else {
                    gameState.playerHP -= enemy.attack;
                    addLog(`${enemy.name} 直接攻击你，造成 ${enemy.attack} 点伤害！`, 'damage');
                }
            });
            renderBattleField(); renderHand(); updateHP();
            if (checkBattleEnd()) return;
            setTimeout(() => {
                gameState.turn++;
                gameState.mana = Math.min(gameState.turn, gameState.maxMana);
                gameState.isPlayerTurn = true;
                if (gameState.playerHand.length < 8 && ALL_CARDS.length > 0) {
                    const newCard = ALL_CARDS[Math.floor(Math.random() * ALL_CARDS.length)];
                    gameState.playerHand.push(newCard);
                }
                addLog(`第 ${gameState.turn} 回合开始`, 'special');
                renderMana(); renderHand();
            }, 500);
        }
        
        function updateHP() {
            const playerBar = document.getElementById('player-hp-bar');
            const enemyBar = document.getElementById('enemy-hp-bar');
            const playerPct = (gameState.playerHP / gameState.playerMaxHP) * 100;
            const enemyPct = (gameState.enemyHP / gameState.enemyMaxHP) * 100;
            playerBar.style.width = playerPct + '%';
            enemyBar.style.width = enemyPct + '%';
            playerBar.className = 'hp-bar' + (playerPct < 30 ? ' low' : playerPct < 60 ? ' medium' : '');
            enemyBar.className = 'hp-bar' + (enemyPct < 30 ? ' low' : enemyPct < 60 ? ' medium' : '');
            document.getElementById('player-hp-text').textContent = `${gameState.playerHP}/${gameState.playerMaxHP} HP`;
            document.getElementById('enemy-hp-text').textContent = `${gameState.enemyHP}/${gameState.enemyMaxHP} HP`;
        }
        
        function addLog(text, type = '') {
            const log = document.getElementById('battle-log');
            const entry = document.createElement('div');
            entry.className = 'log-entry log-' + type;
            entry.textContent = `[${gameState.turn}] ${text}`;
            log.insertBefore(entry, log.firstChild);
        }
        
        function checkBattleEnd() {
            if (gameState.playerHP <= 0) { showBattleResult(false); return true; }
            if (gameState.enemyHP <= 0) { showBattleResult(true); return true; }
            return false;
        }
        
        function showBattleResult(victory) {
            const result = document.getElementById('battle-result');
            const text = document.getElementById('result-text');
            const details = document.getElementById('result-details');
            if (victory) {
                text.textContent = '🏆 胜利!';
                text.className = 'result-text result-victory';
                details.textContent = `+${15 + gameState.turn * 2} 金币 | +1 经验 | ${gameState.streak}连`;
                gameState.streak++;
            } else {
                text.textContent = '💀 失败';
                text.className = 'result-text result-defeat';
                details.textContent = '+5 金币（参与奖励）';
                gameState.streak = 0;
            }
            result.classList.add('show');
        }
        
        function closeBattleResult() {
            document.getElementById('battle-result').classList.remove('show');
            switchPanel('home');
        }
        
        function retreat() {
            if (confirm('确定要撤退吗？将获得少量参与奖励。')) {
                gameState.playerHP = 0;
                showBattleResult(false);
            }
        }
        
        function renderAchievements() {
            const grid = document.getElementById('achievements-grid');
            grid.innerHTML = ACHIEVEMENTS.map(a => `
                <div class="achievement ${a.unlocked ? 'unlocked' : 'locked'}">
                    <div class="achievement-icon">${a.icon}</div>
                    <div class="achievement-info">
                        <div class="a-name">${a.name}</div>
                        <div class="a-desc">${a.desc}</div>
                        <div class="a-reward">🎁 ${a.reward}</div>
                    </div>
                </div>
            `).join('');
        }
        
        let storyStep = 0;
        function advanceStory(choice) {
            storyStep++;
            const texts = [
                '"二位贤弟，今日我们在此桃园结为异姓兄弟，如何？"',
                '"愿意！能与你二位结为兄弟，是我一生的荣幸。"',
                '"好！从今往后，我们同心协力，匡扶汉室！"',
                '"兄长说得对！我们兄弟三人当共创大业！"',
                '【刘备、关羽、张飞在桃园结为异姓兄弟】',
                '"报——！前方发现黄巾贼踪迹！"',
            ];
            document.getElementById('story-text').textContent = texts[storyStep] || '【第一章完】';
            if (storyStep >= texts.length - 1) {
                document.getElementById('story-choices').innerHTML = '<div class="story-choice" onclick="showToast(\'第一章已完成！\')">进入第二章</div>';
            }
        }
        
        function showToast(msg) {
            const toast = document.getElementById('toast');
            toast.textContent = msg;
            toast.classList.add('show');
            setTimeout(() => toast.classList.remove('show'), 2000);
        }
        
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', () => {
                document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                btn.classList.add('active');
            });
        });
        
        renderCollection();
        renderAchievements();
    </script>
</body>
</html>