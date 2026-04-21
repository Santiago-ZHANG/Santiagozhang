import 'dart:math';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart';

/// 程序化音效生成器
/// 当 .mp3 文件缺失时，生成简单的程序化音效作为临时替代
/// 使用 Dart 的 ByteData 构建最小有效 WAV 文件（8-bit PCM）
///
/// 局限性：只能生成简单波形，正式上线前需替换为专业音效文件
class ProceduralSoundGenerator {
  static final ProceduralSoundGenerator _instance = ProceduralSoundGenerator._internal();
  factory ProceduralSoundGenerator() => _instance;
  ProceduralSoundGenerator._internal();

  bool _initialized = false;
  bool _fallbackEnabled = true; // 当文件缺失时启用程序化音效

  bool get fallbackEnabled => _fallbackEnabled;
  void setFallbackEnabled(bool enabled) => _fallbackEnabled = enabled;

  // ═══════════════════════════════════════════════════════════════════════
  // 音效生成方法
  // ═══════════════════════════════════════════════════════════════════════

  /// 生成攻击音效（短促的锯齿波冲击）
  Uint8List generateAttackSound() {
    return _generateWav(
      durationMs: 200,
      frequencyHz: 220,
      waveType: _WaveType.sawtooth,
      volume: 0.6,
      envelope: _Envelope(attack: 0.01, decay: 0.05, sustain: 0.3, release: 0.1),
      noiseAmount: 0.2,
    );
  }

  /// 生成命中音效（低频撞击）
  Uint8List generateHitSound() {
    return _generateWav(
      durationMs: 150,
      frequencyHz: 100,
      waveType: _WaveType.sine,
      volume: 0.7,
      envelope: _Envelope(attack: 0.005, decay: 0.03, sustain: 0.4, release: 0.05),
      noiseAmount: 0.4,
    );
  }

  /// 生成部署音效（上升音调）
  Uint8List generateDeploySound() {
    return _generateWav(
      durationMs: 300,
      frequencyHz: 440,
      frequencyEnd: 880,
      waveType: _WaveType.sine,
      volume: 0.5,
      envelope: _Envelope(attack: 0.01, decay: 0.05, sustain: 0.5, release: 0.15),
    );
  }

  /// 生成暴击音效（高频啸叫）
  Uint8List generateCritSound() {
    return _generateWav(
      durationMs: 250,
      frequencyHz: 880,
      frequencyEnd: 1760,
      waveType: _WaveType.sawtooth,
      volume: 0.7,
      envelope: _Envelope(attack: 0.005, decay: 0.02, sustain: 0.6, release: 0.1),
      noiseAmount: 0.3,
    );
  }

  /// 生成死亡音效（下降低音）
  Uint8List generateDeathSound() {
    return _generateWav(
      durationMs: 400,
      frequencyHz: 300,
      frequencyEnd: 50,
      waveType: _WaveType.sine,
      volume: 0.6,
      envelope: _Envelope(attack: 0.01, decay: 0.05, sustain: 0.4, release: 0.2),
    );
  }

  /// 生成胜利音效（上升和弦）
  Uint8List generateVictorySound() {
    final List<Uint8List> notes = [];
    for (final freq in [523.25, 659.25, 783.99]) { // C5, E5, G5
      notes.add(_generateWav(
        durationMs: 600,
        frequencyHz: freq,
        waveType: _WaveType.sine,
        volume: 0.4,
        envelope: _Envelope(attack: 0.02, decay: 0.1, sustain: 0.5, release: 0.2),
      ));
    }
    return _mergeWavs(notes);
  }

  /// 生成失败音效（下降小调）
  Uint8List generateDefeatSound() {
    return _generateWav(
      durationMs: 800,
      frequencyHz: 392,
      frequencyEnd: 196,
      waveType: _WaveType.sine,
      volume: 0.5,
      envelope: _Envelope(attack: 0.05, decay: 0.1, sustain: 0.4, release: 0.3),
    );
  }

  /// 生成点击音效（短促哔声）
  Uint8List generateClickSound() {
    return _generateWav(
      durationMs: 80,
      frequencyHz: 1000,
      waveType: _WaveType.square,
      volume: 0.3,
      envelope: _Envelope(attack: 0.001, decay: 0.01, sustain: 0.2, release: 0.02),
    );
  }

  /// 生成治疗音效（柔和上升）
  Uint8List generateHealSound() {
    return _generateWav(
      durationMs: 400,
      frequencyHz: 523.25,
      frequencyEnd: 783.99,
      waveType: _WaveType.sine,
      volume: 0.4,
      envelope: _Envelope(attack: 0.02, decay: 0.1, sustain: 0.5, release: 0.2),
    );
  }

  /// 生成护盾音效（清脆叮声）
  Uint8List generateShieldSound() {
    return _generateWav(
      durationMs: 200,
      frequencyHz: 1318.51, // E6
      waveType: _WaveType.sine,
      volume: 0.4,
      envelope: _Envelope(attack: 0.005, decay: 0.02, sustain: 0.5, release: 0.1),
    );
  }

  /// 生成法力水晶音效（叮~清脆音）
  Uint8List generateManaCrystalSound() {
    return _generateWav(
      durationMs: 150,
      frequencyHz: 1046.5, // C6
      waveType: _WaveType.sine,
      volume: 0.35,
      envelope: _Envelope(attack: 0.005, decay: 0.01, sustain: 0.4, release: 0.08),
    );
  }

  /// 生成洗牌音效（短促沙沙声）
  Uint8List generateShuffleSound() {
    return _generateWav(
      durationMs: 350,
      frequencyHz: 200,
      waveType: _WaveType.sine,
      volume: 0.3,
      envelope: _Envelope(attack: 0.01, decay: 0.05, sustain: 0.3, release: 0.2),
      noiseAmount: 0.6,
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // 核心 WAV 生成引擎
  // ═══════════════════════════════════════════════════════════════════════

  /// 波形类型
  static const _sampleRate = 44100;
  static const _bitsPerSample = 16;
  static const _numChannels = 1;

  /// 生成 WAV 文件字节数据
  Uint8List _generateWav({
    required int durationMs,
    required double frequencyHz,
    double? frequencyEnd,
    required _WaveType waveType,
    required double volume,
    required _Envelope envelope,
    double noiseAmount = 0.0,
  }) {
    final numSamples = (_sampleRate * durationMs / 1000).round();
    final samples = Int16List(numSamples);
    final random = Random();

    final freqStart = frequencyHz;
    final freqDelta = ((frequencyEnd ?? frequencyHz) - frequencyHz) / numSamples;

    for (int i = 0; i < numSamples; i++) {
      final t = i / _sampleRate;
      final progress = i / numSamples;

      // 频率扫频
      final freq = freqStart + freqDelta * i;
      final phase = 2 * pi * freq * t;

      // 基础波形
      double sample;
      switch (waveType) {
        case _WaveType.sine:
          sample = sin(phase);
          break;
        case _WaveType.square:
          sample = phase % (2 * pi) < pi ? 1.0 : -1.0;
          break;
        case _WaveType.sawtooth:
          sample = 2 * ((phase / (2 * pi)) % 1.0) - 1.0;
          break;
        case _WaveType.triangle:
          sample = 2 * ((((phase / (2 * pi)) % 1.0) * 2) - 1.0).abs() - 1.0;
          break;
      }

      // ADSR 包络
      double envValue;
      final attackEnd = (envelope.attack * durationMs / 1000 * _sampleRate).round();
      final decayEnd = attackEnd + (envelope.decay * durationMs / 1000 * _sampleRate).round();
      final sustainEnd = numSamples - (envelope.release * durationMs / 1000 * _sampleRate).round();

      if (i < attackEnd) {
        envValue = i / attackEnd;
      } else if (i < decayEnd) {
        envValue = 1.0 - (1.0 - envelope.sustain) * ((i - attackEnd) / (decayEnd - attackEnd));
      } else if (i < sustainEnd) {
        envValue = envelope.sustain;
      } else {
        final releaseProgress = (i - sustainEnd) / (numSamples - sustainEnd);
        envValue = envelope.sustain * (1.0 - releaseProgress);
      }

      // 添加噪声
      if (noiseAmount > 0) {
        final noise = (random.nextDouble() * 2 - 1) * noiseAmount;
        sample = sample * (1 - noiseAmount) + noise * noiseAmount;
      }

      // 混合并应用音量
      final value = (sample * envValue * volume * 32767).round().clamp(-32768, 32767);
      samples[i] = value;
    }

    return _buildWavBytes(samples);
  }

  /// 构建标准 WAV 文件头
  Uint8List _buildWavBytes(Int16List samples) {
    final dataSize = samples.length * 2; // 16-bit = 2 bytes
    final fileSize = 36 + dataSize;

    final buffer = ByteData(44 + dataSize);

    // RIFF header
    buffer.setUint8(0, 0x52); // R
    buffer.setUint8(1, 0x49); // I
    buffer.setUint8(2, 0x46); // F
    buffer.setUint8(3, 0x46); // F
    buffer.setUint32(4, fileSize, Endian.little);
    buffer.setUint8(8, 0x57);  // W
    buffer.setUint8(9, 0x41);  // A
    buffer.setUint8(10, 0x56); // V
    buffer.setUint8(11, 0x45); // E

    // fmt chunk
    buffer.setUint8(12, 0x66); // f
    buffer.setUint8(13, 0x6D); // m
    buffer.setUint8(14, 0x74); // t
    buffer.setUint8(15, 0x20); // space
    buffer.setUint32(16, 16, Endian.little); // chunk size
    buffer.setUint16(20, 1, Endian.little);  // audio format (PCM)
    buffer.setUint16(22, _numChannels, Endian.little);
    buffer.setUint32(24, _sampleRate, Endian.little);
    buffer.setUint32(28, _sampleRate * _numChannels * _bitsPerSample ~/ 8, Endian.little);
    buffer.setUint16(32, _numChannels * _bitsPerSample ~/ 8, Endian.little);
    buffer.setUint16(34, _bitsPerSample, Endian.little);

    // data chunk
    buffer.setUint8(36, 0x64); // d
    buffer.setUint8(37, 0x61); // a
    buffer.setUint8(38, 0x74); // t
    buffer.setUint8(39, 0x61); // a
    buffer.setUint32(40, dataSize, Endian.little);

    // PCM data
    for (int i = 0; i < samples.length; i++) {
      buffer.setInt16(44 + i * 2, samples[i], Endian.little);
    }

    return buffer.buffer.asUint8List();
  }

  /// 合并多个 WAV 数据（用于和弦）
  Uint8List _mergeWavs(List<Uint8List> wavs) {
    if (wavs.isEmpty) return Uint8List(0);
    if (wavs.length == 1) return wavs.first;

    // 找到最大长度
    int maxLen = 0;
    for (final wav in wavs) {
      if (wav.length > maxLen) maxLen = wav.length;
    }

    // 解析每个 WAV 的数据部分并混合
    final mixed = Int16List(maxLen ~/ 2 - 22); // 减去44字节header
    for (final wav in wavs) {
      if (wav.length < 44) continue;
      final dataStart = 44;
      final dataLen = (wav.length - dataStart) ~/ 2;
      for (int i = 0; i < dataLen && i < mixed.length; i++) {
        final value = wav.buffer.asByteData().getInt16(dataStart + i * 2, Endian.little);
        final mixedValue = mixed[i] + value;
        mixed[i] = (mixedValue ~/ wavs.length).clamp(-32768, 32767);
      }
    }

    return _buildWavBytes(mixed);
  }

  // ═══════════════════════════════════════════════════════════════════════
  // 元素属性音效（基于频率的简单变体）
  // ═══════════════════════════════════════════════════════════════════════

  /// 生成元素攻击音效（基于元素类型选择频率）
  Uint8List generateElementSound(String element) {
    double baseFreq;
    switch (element) {
      case 'fire':
        baseFreq = 180;
        break;
      case 'water':
        baseFreq = 300;
        break;
      case 'wood':
        baseFreq = 250;
        break;
      case 'thunder':
        baseFreq = 600;
        break;
      case 'light':
        baseFreq = 880;
        break;
      case 'dark':
        baseFreq = 120;
        break;
      case 'earth':
        baseFreq = 80;
        break;
      default:
        baseFreq = 220;
    }
    return _generateWav(
      durationMs: 300,
      frequencyHz: baseFreq,
      frequencyEnd: baseFreq * 1.5,
      waveType: _WaveType.sawtooth,
      volume: 0.5,
      envelope: _Envelope(attack: 0.01, decay: 0.05, sustain: 0.4, release: 0.15),
      noiseAmount: 0.2,
    );
  }
}

enum _WaveType { sine, square, sawtooth, triangle }

class _Envelope {
  final double attack;
  final double decay;
  final double sustain;
  final double release;

  const _Envelope({
    required this.attack,
    required this.decay,
    required this.sustain,
    required this.release,
  });
}
