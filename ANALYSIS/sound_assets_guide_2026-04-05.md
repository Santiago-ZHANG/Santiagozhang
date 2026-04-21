# 音效资源指南 — 2026-04-05

## 当前状态

### ✅ 程序化音效已实现
- **不再是阻塞项！** 游戏现在有音效
- `ProceduralSoundGenerator` 在首次播放时生成 WAV 文件并缓存
- `BattleSoundManager` 自动降级：优先 MP3 → fallback 程序化 WAV

### ❌ 正式音效（待替换）
- 正式上线前建议替换为专业音效（MP3 格式）
- 当前程序化音效仅作为开发测试和临时替代

---

## 文件清单

### 当前程序化音效（已有 fallback）

| 音效 | 文件名 | 状态 | 正式版 |
|------|--------|------|--------|
| 攻击 | attack.mp3 | ✅ 程序化 | 建议替换 |
| 命中 | hit.mp3 | ✅ 程序化 | 建议替换 |
| 部署 | deploy.mp3 | ✅ 程序化 | 建议替换 |
| 暴击 | crit.mp3 | ✅ 程序化 | 建议替换 |
| 死亡 | death.mp3 | ✅ 程序化 | 建议替换 |
| 胜利 | victory.mp3 | ✅ 程序化 | 建议替换 |
| 失败 | defeat.mp3 | ✅ 程序化 | 建议替换 |
| 点击 | click.mp3 | ✅ 程序化 | 建议替换 |
| 治疗 | heal.mp3 | ✅ 程序化 | 建议替换 |
| 护盾 | shield.mp3 | ✅ 程序化 | 建议替换 |
| 法力 | mana_crystal.mp3 | ✅ 程序化 | 建议替换 |
| 洗牌 | card_shuffle.mp3 | ✅ 程序化 | 建议替换 |
| 咒术部署 | deploy_spell.mp3 | ✅ 程序化 | 建议替换 |

### 元素音效（7个，待实现）

| 元素 | 文件名 | 频率参考 |
|------|--------|---------|
| 火 | element_fire.mp3 | 180Hz |
| 水 | element_water.mp3 | 300Hz |
| 木 | element_wood.mp3 | 250Hz |
| 雷 | element_thunder.mp3 | 600Hz |
| 光 | element_light.mp3 | 880Hz |
| 暗 | element_dark.mp3 | 120Hz |
| 地 | element_earth.mp3 | 80Hz |

---

## 程序化音效技术规格

### WAV 生成参数
```
采样率: 44100 Hz
位深度: 16-bit PCM
声道: 单声道
文件格式: WAV (RIFF)
```

### 各音效特征

| 音效 | 波形 | 基频 | 时长 | 特征 |
|------|------|------|------|------|
| attack | 锯齿波 | 220Hz | 200ms | 短促冲击 |
| hit | 正弦波 | 100Hz | 150ms | 低频撞击 |
| deploy | 正弦波 | 440→880Hz | 300ms | 上升音调 |
| crit | 锯齿波 | 880→1760Hz | 250ms | 高频啸叫 |
| death | 正弦波 | 300→50Hz | 400ms | 下降低音 |
| victory | 正弦波 | C5+E5+G5和弦 | 600ms | 上升和弦 |
| defeat | 正弦波 | 392→196Hz | 800ms | 下降小调 |
| click | 方波 | 1000Hz | 80ms | 短促哔声 |
| heal | 正弦波 | C5→G5 | 400ms | 柔和上升 |
| shield | 正弦波 | E6 | 200ms | 清脆叮声 |

---

## 如何替换为正式音效

### 步骤 1: 下载免费音效
来源：
- **pixabay.com/sound-effects/** (CC0)
- **freesound.org** (需注册)
- **mixkit.co** (免费商用)

推荐关键词：
```
attack: "sword slash", "weapon swoosh"
hit: "impact hit", "punch hit"
deploy: "card place", "object place"
victory: "victory fanfare", "triumph"
defeat: "defeat", "game over"
crit: "critical hit", "slam"
```

### 步骤 2: 转换为 MP3
- 使用 `ffmpeg`: `ffmpeg -i input.wav -b:a 192k output.mp3`
- 或使用在线转换工具

### 步骤 3: 放入 assets/sounds/
```
card_realm/
└── assets/
    └── sounds/
        ├── attack.mp3
        ├── hit.mp3
        ├── deploy.mp3
        ├── crit.mp3
        ├── death.mp3
        ├── victory.mp3
        ├── defeat.mp3
        ├── click.mp3
        ├── heal.mp3
        ├── shield.mp3
        ├── mana_crystal.mp3
        ├── card_shuffle.mp3
        ├── deploy_spell.mp3
        ├── element_fire.mp3
        ├── element_water.mp3
        ├── element_wood.mp3
        ├── element_thunder.mp3
        ├── element_light.mp3
        ├── element_dark.mp3
        └── element_earth.mp3
```

### 步骤 4: 清理缓存（可选）
删除 App Documents 目录下的缓存音效：
- iOS: `/var/mobile/.../Documents/sounds/`
- Android: `/data/data/.../files/sounds/`

---

## BGM 资源（未来）

| 用途 | 时长 | 建议风格 |
|------|------|---------|
| bgm_home.mp3 | 循环2-3min | 轻快、神秘 |
| bgm_battle.mp3 | 循环2-3min | 紧张、史诗 |
| bgm_story.mp3 | 循环2-3min | 古风、叙事 |
| bgm_victory.mp3 | 30s | 胜利 fanfare |
| bgm_defeat.mp3 | 30s | 低沉、悲壮 |

来源：
- **freesound.org** (CC0)
- **pixabay.com/music/** (免费商用)
- **mixkit.co/music/** (免费)
