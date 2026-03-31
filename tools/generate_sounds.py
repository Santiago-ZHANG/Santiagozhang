#!/usr/bin/env python3
"""
卡灵战境 · 游戏音效生成器
使用纯 Python 内置模块 (wave + struct + math) 生成 WAV 文件
无需任何外部依赖
"""
import math
import struct
import wave
import os
import random

# ─── 配置 ───────────────────────────────────────────────────────────────────
import pathlib
SAMPLE_RATE = 22050
# 解析为绝对路径
SCRIPT_DIR = pathlib.Path(__file__).resolve().parent  # tools/
PROJECT_DIR = SCRIPT_DIR.parent                       # card_realm/
OUTPUT_DIR = str(PROJECT_DIR / 'assets' / 'sounds')

os.makedirs(OUTPUT_DIR, exist_ok=True)

# ─── 工具函数 ────────────────────────────────────────────────────────────────

def write_wav(filename, samples, sample_rate=SAMPLE_RATE):
    """将样本列表写入 WAV 文件"""
    filepath = os.path.join(OUTPUT_DIR, filename)
    with wave.open(filepath, 'w') as w:
        w.setnchannels(1)           # 单声道
        w.setsampwidth(2)           # 16-bit
        w.setframerate(sample_rate)
        for s in samples:
            s = max(-1.0, min(1.0, s))  # 限幅
            w.writeframes(struct.pack('<h', int(s * 32767)))
    print(f'  ✅ {filename} ({len(samples)} samples, {len(samples)/sample_rate:.2f}s)')
    return filepath


def envelope(attack=0.005, decay=0.05, sustain=0.7, release=0.1, duration=0.3, sr=SAMPLE_RATE):
    """ADSR 包络"""
    total = int(duration * sr)
    a = int(attack * sr)
    d = int(decay * sr)
    r = int(release * sr)
    s_end = total - r
    env = []
    for i in range(total):
        if i < a:
            env.append(i / a)
        elif i < a + d:
            env.append(1.0 - (1.0 - sustain) * (i - a) / d)
        elif i < s_end:
            env.append(sustain)
        else:
            env.append(sustain * (total - i) / r)
    return env


def sine(freq, duration, sr=SAMPLE_RATE, phase=0.0):
    """生成正弦波"""
    n = int(duration * sr)
    return [math.sin(2 * math.pi * freq * i / sr + phase) for i in range(n)]


def saw(freq, duration, sr=SAMPLE_RATE):
    """生成锯齿波（金属感）"""
    n = int(duration * sr)
    return [2 * (i * freq / sr % 1) - 1 for i in range(n)]


def square(freq, duration, sr=SAMPLE_RATE, duty=0.5):
    """生成方波"""
    n = int(duration * sr)
    return [1.0 if (i / sr % (1/freq)) < duty else -1.0 for i in range(n)]


def noise(duration, sr=SAMPLE_RATE):
    """生成白噪声"""
    n = int(duration * sr)
    return [random.uniform(-1, 1) for _ in range(n)]


def mix(*signals):
    """混合多个音频信号（等长）"""
    max_len = max(len(s) for s in signals)
    result = []
    for i in range(max_len):
        vals = [s[i] if i < len(s) else 0 for s in signals]
        result.append(sum(vals) / len(vals))
    return result


def apply(audio, env):
    """将包络应用到音频"""
    return [a * e for a, e in zip(audio, env)]


def with_decay(audio, decay_time=0.3, sr=SAMPLE_RATE):
    """应用指数衰减"""
    n = len(audio)
    decay_samples = int(decay_time * sr)
    result = []
    for i, a in enumerate(audio):
        if i < n - decay_samples:
            result.append(a)
        else:
            d = (n - i) / decay_samples
            result.append(a * d)
    return result


def freq_sweep(start_freq, end_freq, duration, sr=SAMPLE_RATE):
    """频率扫描（滑音效果）"""
    n = int(duration * sr)
    return [math.sin(2 * math.pi * t * (start_freq + (end_freq - start_freq) * t / n) / sr)
            for t in range(n)]


def vibrato(freq, depth, rate, duration, sr=SAMPLE_RATE):
    """带颤音的振荡"""
    n = int(duration * sr)
    return [math.sin(2 * math.pi * freq * t / sr +
                     depth * math.sin(2 * math.pi * rate * t / sr))
            for t in range(n)]


def arpeggio(base_freq, intervals, note_dur, sr=SAMPLE_RATE):
    """琶音（上行/下行）"""
    result = []
    for interval in intervals:
        freq = base_freq * (2 ** (interval / 12))
        note = sine(freq, note_dur, sr)
        env = envelope(attack=0.003, decay=0.01, sustain=0.6,
                       release=note_dur * 0.3, duration=note_dur, sr=sr)
        result.extend(apply(note, env))
    return result


# ════════════════════════════════════════════════════════════════════════════
# 游戏音效生成
# ════════════════════════════════════════════════════════════════════════════

def generate_attack():
    """⚔️ 攻击音效：金属撞击感（锯齿波 + 高频噪声）"""
    dur = 0.18
    # 基础金属频率
    fundamental = sine(440, dur)
    harmonic2 = saw(880, dur)
    harmonic3 = sine(1320, dur, phase=0.3)
    # 高频噪声（撞击感）
    hit_noise = [n * 0.3 for n in noise(0.05)]
    hit_noise += [0] * (int(0.18 * SAMPLE_RATE) - len(hit_noise))
    # 混合
    combined = mix(fundamental, [h * 0.4 for h in harmonic2],
                  [h * 0.3 for h in harmonic3], hit_noise)
    env = envelope(attack=0.002, decay=0.02, sustain=0.3, release=0.15, duration=dur)
    audio = apply(combined, env)
    return with_decay(audio, decay_time=0.15)


def generate_crit():
    """💥 暴击音效：比普通攻击更强更亮"""
    dur = 0.25
    fundamental = saw(523, dur)  # C5
    harmonic2 = saw(1047, dur)  # C6
    harmonic3 = sine(1568, dur, phase=0.2)  # G6
    # 更强的噪声
    crit_noise = [n * 0.5 for n in noise(0.08)]
    crit_noise += [0] * (int(0.25 * SAMPLE_RATE) - len(crit_noise))
    combined = mix(fundamental, [h * 0.5 for h in harmonic2],
                   [h * 0.4 for h in harmonic3], crit_noise)
    env = envelope(attack=0.001, decay=0.03, sustain=0.5, release=0.2, duration=dur)
    audio = apply(combined, env)
    return with_decay(audio, decay_time=0.22)


def generate_hit():
    """💢 命中音效：沉闷的打击感"""
    dur = 0.12
    low = sine(80, dur)  # 低频
    mid = sine(160, dur)  # 中频
    noise_burst = [n * 0.4 for n in noise(0.04)]
    noise_burst += [0] * (int(0.12 * SAMPLE_RATE) - len(noise_burst))
    combined = mix([l * 0.6 for l in low], [m * 0.5 for m in mid], noise_burst)
    env = envelope(attack=0.001, decay=0.01, sustain=0.2, release=0.1, duration=dur)
    return with_decay(apply(combined, env), decay_time=0.1)


def generate_deploy():
    """✨ 部署音效：魔法上升音"""
    dur = 0.3
    # 频率从低到高扫频
    sweep = freq_sweep(200, 1200, dur)
    # 叠加谐波
    harmonic = saw(800, dur)
    combined = mix(sweep, [h * 0.3 for h in harmonic])
    env = envelope(attack=0.01, decay=0.05, sustain=0.5, release=0.2, duration=dur)
    return with_decay(apply(combined, env), decay_time=0.25)


def generate_death():
    """💀 死亡音效：下降的恐怖音"""
    dur = 0.5
    # 下扫频
    sweep = freq_sweep(800, 100, dur)
    # 低频底音
    low = sine(60, dur)
    combined = mix(sweep, [l * 0.4 for l in low])
    env = envelope(attack=0.01, decay=0.1, sustain=0.3, release=0.3, duration=dur)
    return with_decay(apply(combined, env), decay_time=0.45)


def generate_victory():
    """🏆 胜利音效：上行琶音和弦"""
    dur = 0.6
    # 基础音
    c4 = 261.63
    e4 = 329.63
    g4 = 392.00
    c5 = 523.25
    e5 = 659.25
    g5 = 783.99
    # 上行琶音
    arp = arpeggio(c4, [0, 4, 7, 12, 16, 19, 24], 0.07)
    # 叠加和弦
    chord = mix(
        sine(c4, dur), sine(e4, dur), sine(g4, dur),
        [n * 0.3 for n in noise(0.02)]
    )
    chord_env = envelope(attack=0.01, decay=0.05, sustain=0.6, release=0.4, duration=dur)
    chord = apply(chord, chord_env)
    result = list(arp) + chord[len(arp):] if len(arp) < len(chord) else mix([list(arp), chord])
    return with_decay(result, decay_time=0.5)


def generate_defeat():
    """😢 失败音效：下行的悲伤音"""
    dur = 0.6
    # 下行琶音
    arp = arpeggio(392, [0, -2, -4, -7, -12, -16], 0.08)
    # 低频底音
    low = sine(130, dur)
    # 对齐长度后混合
    min_len = min(len(arp), len(low))
    combined = [(arp[i] * 0.7 + low[i] * 0.4) for i in range(min_len)]
    env = envelope(attack=0.02, decay=0.1, sustain=0.4, release=0.4, duration=dur)
    if len(combined) < int(dur * SAMPLE_RATE):
        combined += [0.0] * (int(dur * SAMPLE_RATE) - len(combined))
    return with_decay(apply(combined, env), decay_time=0.5)


def generate_heal():
    """💚 治疗音效：明亮的上升音"""
    dur = 0.4
    # 高频亮音
    chime = vibrato(880, 15, 6, dur)
    harmonic = sine(1760, dur)
    # 叠加小量噪声（空气感）
    air = [n * 0.1 for n in noise(dur)]
    combined = mix(chime, [h * 0.4 for h in harmonic], air)
    env = envelope(attack=0.03, decay=0.05, sustain=0.5, release=0.3, duration=dur)
    return with_decay(apply(combined, env), decay_time=0.35)


def generate_shield():
    """🛡️ 护盾音效：气泡上浮"""
    dur = 0.2
    # 频率上升
    sweep = freq_sweep(300, 1200, dur)
    pop = [s * 0.8 for s in sweep]
    env = envelope(attack=0.005, decay=0.03, sustain=0.4, release=0.15, duration=dur)
    return with_decay(apply(pop, env), decay_time=0.18)


def generate_click():
    """🔊 点击音效：短促的"滴"声"""
    dur = 0.06
    tone = sine(1200, dur)
    noise_burst = [n * 0.2 for n in noise(0.015)]
    noise_burst += [0] * (int(0.06 * SAMPLE_RATE) - len(noise_burst))
    combined = mix(tone, noise_burst)
    env = envelope(attack=0.001, decay=0.005, sustain=0.1, release=0.05, duration=dur)
    return with_decay(apply(combined, env), decay_time=0.05)


def generate_deploy_spell():
    """🔮 法术部署：魔法光芒音效"""
    dur = 0.25
    sweep = freq_sweep(400, 2000, dur)
    shimmer = vibrato(1200, 20, 8, dur)
    combined = mix(sweep, [s * 0.4 for s in shimmer])
    env = envelope(attack=0.01, decay=0.04, sustain=0.4, release=0.18, duration=dur)
    return with_decay(apply(combined, env), decay_time=0.22)


# ─── 主函数 ─────────────────────────────────────────────────────────────────

def main():
    print(f'\n🎵 卡灵战境音效生成器')
    print(f'   输出目录: {OUTPUT_DIR}')
    print(f'   采样率: {SAMPLE_RATE} Hz')
    print(f'   生成中...\n')

    generators = [
        ('attack.wav',       generate_attack,      '⚔️  攻击'),
        ('crit.wav',          generate_crit,         '💥 暴击'),
        ('hit.wav',           generate_hit,           '💢 命中'),
        ('deploy.wav',        generate_deploy,       '✨ 部署'),
        ('deploy_spell.wav',  generate_deploy_spell,  '🔮 法术部署'),
        ('death.wav',         generate_death,        '💀 死亡'),
        ('victory.wav',      generate_victory,     '🏆 胜利'),
        ('defeat.wav',        generate_defeat,      '😢 失败'),
        ('heal.wav',          generate_heal,         '💚 治疗'),
        ('shield.wav',       generate_shield,        '🛡️ 护盾'),
        ('click.wav',         generate_click,        '🔊 点击'),
    ]

    for filename, generator, label in generators:
        try:
            audio = generator()
            write_wav(filename, audio)
        except Exception as e:
            print(f'  ❌ {filename}: {e}')

    # 验证生成
    files = os.listdir(OUTPUT_DIR)
    print(f'\n🎉 完成！已生成 {len(files)} 个音效文件:\n')
    for f in sorted(files):
        size = os.path.getsize(os.path.join(OUTPUT_DIR, f))
        print(f'  • {f} ({size/1024:.1f} KB)')


if __name__ == '__main__':
    main()
