import 'dart:math';
import 'package:flutter/material.dart';

/// 卡牌插画绘制器 — 每个元素有独特的手绘风格图案
class CardIllustrationPainter extends CustomPainter {
  final String element;
  final String cardType; // 'unit' / 'spell' / 'equip'
  final Color baseColor;
  final double opacity;

  CardIllustrationPainter({
    required this.element,
    required this.cardType,
    required this.baseColor,
    this.opacity = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (element.toLowerCase()) {
      case 'fire':    _paintFire(canvas, size); break;
      case 'water':   _paintWater(canvas, size); break;
      case 'wood':   _paintWood(canvas, size); break;
      case 'thunder': _paintThunder(canvas, size); break;
      case 'light':  _paintLight(canvas, size); break;
      case 'dark':   _paintDark(canvas, size); break;
      case 'earth':  _paintEarth(canvas, size); break;
      default:       _paintDefault(canvas, size); break;
    }
  }

  // ── Fire: 上升火焰 + 热浪线条 ────────────────────────────
  void _paintFire(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final paint = Paint()..color = baseColor.withOpacity(opacity * 0.9);
    final glowPaint = Paint()..color = baseColor.withOpacity(opacity * 0.3);

    // 外焰光晕
    canvas.drawCircle(Offset(cx, size.height * 0.55), size.width * 0.35, glowPaint);

    // 底部火焰基底
    final basePath = Path();
    basePath.moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 8) {
      final y = size.height * 0.7 + sin(x * 0.15 + 0) * size.height * 0.06;
      basePath.lineTo(x, y);
    }
    basePath.lineTo(size.width, size.height);
    basePath.close();
    canvas.drawPath(basePath, paint);

    // 主火焰（3层）
    for (int layer = 0; layer < 3; layer++) {
      final layerPaint = Paint()
        ..color = Color.lerp(baseColor, const Color(0xFFFFD700), layer * 0.25)!
            .withOpacity(opacity * (0.95 - layer * 0.15));
      final layerPath = Path();
      final spikes = 5 + layer;
      final startY = size.height * (0.75 - layer * 0.12);

      layerPath.moveTo(size.width * 0.1, size.height);
      for (int i = 0; i <= spikes; i++) {
        final x = size.width * 0.1 + (size.width * 0.8 / spikes) * i;
        final yPeak = startY - size.height * (0.2 - layer * 0.04) * (1 - (i - spikes/2).abs() / (spikes/2));
        if (i == 0) {
          layerPath.lineTo(x, size.height);
        }
        final ctrl1x = x - size.width * 0.05;
        final ctrl2x = x + size.width * 0.05;
        layerPath.quadraticBezierTo(ctrl1x, yPeak * 1.1, x, yPeak);
        layerPath.quadraticBezierTo(ctrl2x, yPeak * 1.1, x, size.height);
      }
      layerPath.close();
      canvas.drawPath(layerPath, layerPaint);
    }

    // 热浪线
    final linePaint = Paint()
      ..color = baseColor.withOpacity(opacity * 0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 4; i++) {
      final x = size.width * (0.25 + i * 0.17);
      final wavePath = Path();
      wavePath.moveTo(x, size.height * 0.3);
      for (double y = size.height * 0.3; y < size.height * 0.65; y += 4) {
        wavePath.lineTo(x + sin((y - size.height * 0.3) * 0.2) * 4, y);
      }
      canvas.drawPath(wavePath, linePaint);
    }

    // 类型装饰
    if (cardType == 'spell') {
      // 法术: 魔法符文圆
      _drawMagicCircle(canvas, size, baseColor, opacity);
    } else if (cardType == 'equip') {
      // 装备: 盾牌纹章
      _drawShieldEmblem(canvas, size, baseColor, opacity);
    } else {
      // 单位: 火焰生物瞳
      _drawCreatureEye(canvas, size, baseColor, opacity);
    }
  }

  // ── Water: 波浪 + 水滴 + 漩涡 ────────────────────────────
  void _paintWater(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final paint = Paint()..color = baseColor.withOpacity(opacity * 0.85);

    // 底部水深
    final bgPath = Path();
    bgPath.moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 6) {
      bgPath.lineTo(x, size.height * 0.55 + sin(x * 0.1) * size.height * 0.08);
    }
    bgPath.lineTo(size.width, size.height);
    bgPath.close();
    canvas.drawPath(bgPath, paint);

    // 波浪层（3层）
    for (int layer = 0; layer < 3; layer++) {
      final layerPaint = Paint()
        ..color = Color.lerp(baseColor, const Color(0xFF87CEEB), layer * 0.2)!
            .withOpacity(opacity * (0.8 - layer * 0.15));
      final wavePath = Path();
      wavePath.moveTo(0, size.height * (0.4 - layer * 0.08));
      for (double x = 0; x <= size.width; x += 4) {
        final y = size.height * (0.4 - layer * 0.08) +
            sin(x * 0.12 + layer * 1.2) * size.height * 0.07 +
            sin(x * 0.05 - layer * 0.8) * size.height * 0.03;
        wavePath.lineTo(x, y);
      }
      wavePath.lineTo(size.width, size.height);
      wavePath.lineTo(0, size.height);
      wavePath.close();
      canvas.drawPath(wavePath, layerPaint);
    }

    // 顶部大水滴
    final dropPath = Path();
    final dropTop = size.height * 0.18;
    final dropCx = cx;
    final dropR = size.width * 0.18;
    dropPath.moveTo(dropCx, dropTop - dropR * 1.3);
    dropPath.quadraticBezierTo(dropCx + dropR * 0.9, dropTop, dropCx + dropR * 0.5, dropTop + dropR * 0.7);
    dropPath.quadraticBezierTo(dropCx + dropR * 0.3, dropTop + dropR * 1.3, dropCx, dropTop + dropR * 1.5);
    dropPath.quadraticBezierTo(dropCx - dropR * 0.3, dropTop + dropR * 1.3, dropCx - dropR * 0.5, dropTop + dropR * 0.7);
    dropPath.quadraticBezierTo(dropCx - dropR * 0.9, dropTop, dropCx, dropTop - dropR * 1.3);
    canvas.drawPath(dropPath, paint);

    // 水滴高光
    final hiLight = Paint()..color = Colors.white.withOpacity(opacity * 0.5);
    canvas.drawCircle(Offset(dropCx - dropR * 0.2, dropTop + dropR * 0.2), dropR * 0.12, hiLight);

    // 漩涡（中心）
    if (cardType == 'spell') {
      _drawMagicCircle(canvas, size, baseColor, opacity);
    } else if (cardType == 'equip') {
      _drawShieldEmblem(canvas, size, baseColor, opacity);
    } else {
      _drawCreatureEye(canvas, size, baseColor, opacity);
    }
  }

  // ── Wood: 树木 + 藤蔓 + 树叶 ────────────────────────────
  void _paintWood(Canvas canvas, Size size) {
    final paint = Paint()..color = baseColor.withOpacity(opacity * 0.9);
    final darkPaint = Paint()..color = Color.lerp(baseColor, Colors.black, 0.3)!.withOpacity(opacity * 0.7);
    final cx = size.width / 2;

    // 树干
    final trunkPath = Path();
    trunkPath.moveTo(cx - size.width * 0.08, size.height);
    trunkPath.quadraticBezierTo(cx - size.width * 0.12, size.height * 0.55, cx, size.height * 0.3);
    trunkPath.quadraticBezierTo(cx + size.width * 0.12, size.height * 0.55, cx + size.width * 0.08, size.height);
    trunkPath.close();
    canvas.drawPath(trunkPath, darkPaint);

    // 树冠（3个圆形叠层）
    for (int i = 0; i < 3; i++) {
      final r = size.width * (0.35 - i * 0.05);
      final y = size.height * (0.28 - i * 0.05);
      final leafPaint = Paint()..color = Color.lerp(baseColor, const Color(0xFF8BC34A), i * 0.15)!.withOpacity(opacity * (0.95 - i * 0.1));
      canvas.drawCircle(Offset(cx, y), r, leafPaint);
    }

    // 树冠光斑
    for (int i = 0; i < 5; i++) {
      final rng = Random(42 + i);
      final px = cx + (rng.nextDouble() - 0.5) * size.width * 0.5;
      final py = size.height * 0.25 + (rng.nextDouble() - 0.5) * size.height * 0.2;
      final pr = size.width * 0.04 + rng.nextDouble() * size.width * 0.06;
      final leafHi = Paint()..color = const Color(0xFF8BC34A).withOpacity(opacity * 0.4);
      canvas.drawCircle(Offset(px, py), pr, leafHi);
    }

    // 藤蔓
    final vinePaint = Paint()
      ..color = darkPaint.color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final vinePath = Path();
    vinePath.moveTo(cx - size.width * 0.08, size.height * 0.7);
    vinePath.quadraticBezierTo(cx - size.width * 0.3, size.height * 0.55, cx - size.width * 0.2, size.height * 0.45);
    vinePath.quadraticBezierTo(cx - size.width * 0.1, size.height * 0.35, cx - size.width * 0.15, size.height * 0.25);
    canvas.drawPath(vinePath, vinePaint);

    if (cardType == 'spell') {
      _drawMagicCircle(canvas, size, baseColor, opacity);
    } else if (cardType == 'equip') {
      _drawShieldEmblem(canvas, size, baseColor, opacity);
    } else {
      _drawCreatureEye(canvas, size, baseColor, opacity);
    }
  }

  // ── Thunder: 闪电 + 电弧 + 光晕 ────────────────────────────
  void _paintThunder(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // 背景光晕
    final glowPaint = Paint()..color = baseColor.withOpacity(opacity * 0.25);
    canvas.drawCircle(Offset(cx, size.height * 0.45), size.width * 0.45, glowPaint);
    canvas.drawCircle(Offset(cx, size.height * 0.45), size.width * 0.3, glowPaint..color = baseColor.withOpacity(opacity * 0.4));

    // 主体闪电
    final boltPaint = Paint()
      ..color = baseColor.withOpacity(opacity)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final boltFillPaint = Paint()..color = baseColor.withOpacity(opacity * 0.3);

    final boltPath = Path();
    boltPath.moveTo(cx - size.width * 0.08, 0);
    boltPath.lineTo(cx - size.width * 0.15, size.height * 0.35);
    boltPath.lineTo(cx - size.width * 0.02, size.height * 0.35);
    boltPath.lineTo(cx + size.width * 0.08, size.height);
    boltPath.lineTo(cx + size.width * 0.0, size.height * 0.58);
    boltPath.lineTo(cx + size.width * 0.1, size.height * 0.58);
    boltPath.close();
    canvas.drawPath(boltPath, boltFillPaint);
    canvas.drawPath(boltPath, boltPaint);

    // 次级电弧
    final arcPaint = Paint()
      ..color = baseColor.withOpacity(opacity * 0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (int side = -1; side <= 1; side += 2) {
      final arcPath = Path();
      final startX = cx + side * size.width * 0.15;
      arcPath.moveTo(startX, size.height * 0.5);
      for (int i = 0; i < 6; i++) {
        final px = startX + side * (i + 1) * size.width * 0.06;
        final py = size.height * 0.5 + (i.isEven ? -1 : 1) * size.height * 0.07;
        arcPath.lineTo(px, py);
      }
      canvas.drawPath(arcPath, arcPaint);
    }

    // 小闪电点缀
    for (int i = 0; i < 3; i++) {
      final rng = Random(17 + i);
      final lx = cx + (rng.nextDouble() - 0.5) * size.width * 0.7;
      final ly = size.height * 0.1 + rng.nextDouble() * size.height * 0.35;
      final smallPaint = Paint()
        ..color = baseColor.withOpacity(opacity * 0.5)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      final sPath = Path();
      sPath.moveTo(lx, ly);
      sPath.lineTo(lx + size.width * 0.04, ly + size.height * 0.08);
      sPath.lineTo(lx - size.width * 0.02, ly + size.height * 0.08);
      sPath.lineTo(lx + size.width * 0.04, ly + size.height * 0.16);
      canvas.drawPath(sPath, smallPaint);
    }

    if (cardType == 'spell') {
      _drawMagicCircle(canvas, size, baseColor, opacity);
    } else if (cardType == 'equip') {
      _drawShieldEmblem(canvas, size, baseColor, opacity);
    } else {
      _drawCreatureEye(canvas, size, baseColor, opacity);
    }
  }

  // ── Light: 太阳光芒 + 光芒万丈 ────────────────────────────
  void _paintLight(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.42;
    final r = size.width * 0.18;

    // 光芒万丈（8条主光线）
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4;
      final rayLen = size.width * (0.35 + (i % 2) * 0.1);
      final rayPaint = Paint()
        ..color = baseColor.withOpacity(opacity * (0.6 - (i % 2) * 0.2))
        ..strokeWidth = 2.5 - (i % 2) * 1.0
        ..strokeCap = StrokeCap.round;
      final innerR = r + 4;
      canvas.drawLine(
        Offset(cx + cos(angle) * innerR, cy + sin(angle) * innerR),
        Offset(cx + cos(angle) * rayLen, cy + sin(angle) * rayLen),
        rayPaint,
      );
    }

    // 太阳外圈
    final outerPaint = Paint()..color = baseColor.withOpacity(opacity * 0.6);
    canvas.drawCircle(Offset(cx, cy), r + 6, outerPaint);

    // 太阳主体
    final sunPaint = Paint()..color = baseColor.withOpacity(opacity);
    canvas.drawCircle(Offset(cx, cy), r, sunPaint);

    // 太阳高光
    final hiLight = Paint()..color = Colors.white.withOpacity(opacity * 0.5);
    canvas.drawCircle(Offset(cx - r * 0.25, cy - r * 0.25), r * 0.35, hiLight);

    // 光芒尖刺（16个小光芒）
    final spikePaint = Paint()..color = baseColor.withOpacity(opacity * 0.8);
    for (int i = 0; i < 16; i++) {
      final angle = i * pi / 8;
      final inner = r + 2;
      final outer = r + 8 + (i % 2) * 6;
      canvas.drawLine(
        Offset(cx + cos(angle) * inner, cy + sin(angle) * inner),
        Offset(cx + cos(angle) * outer, cy + sin(angle) * outer),
        spikePaint,
      );
    }

    if (cardType == 'spell') {
      _drawMagicCircle(canvas, size, baseColor, opacity);
    } else if (cardType == 'equip') {
      _drawShieldEmblem(canvas, size, baseColor, opacity);
    } else {
      _drawCreatureEye(canvas, size, baseColor, opacity);
    }
  }

  // ── Dark: 月亮 + 星空漩涡 + 暗影 ────────────────────────────
  void _paintDark(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final moonR = size.width * 0.22;

    // 星空背景点
    final rng = Random(99);
    for (int i = 0; i < 20; i++) {
      final sx = rng.nextDouble() * size.width;
      final sy = rng.nextDouble() * size.height;
      final sr = 0.5 + rng.nextDouble() * 1.5;
      final starPaint = Paint()..color = Colors.white.withOpacity(opacity * (0.3 + rng.nextDouble() * 0.5));
      canvas.drawCircle(Offset(sx, sy), sr, starPaint);
    }

    // 月亮外晕
    final haloPaint = Paint()..color = const Color(0xFF7B1FA2).withOpacity(opacity * 0.2);
    canvas.drawCircle(Offset(cx, size.height * 0.42), moonR + 14, haloPaint);

    // 月亮主体（带阴影暗示）
    final moonPaint = Paint()..color = const Color(0xFF424242).withOpacity(opacity);
    canvas.drawCircle(Offset(cx, size.height * 0.42), moonR, moonPaint);

    // 月亮亮面
    final lightPaint = Paint()..color = const Color(0xFF9E9E9E).withOpacity(opacity * 0.9);
    canvas.drawCircle(Offset(cx - moonR * 0.2, size.height * 0.38), moonR * 0.85, lightPaint);

    // 月亮阴影（制造3D感）
    final shadowPaint = Paint()..color = const Color(0xFF212121).withOpacity(opacity * 0.7);
    final shadowPath = Path();
    shadowPath.moveTo(cx, size.height * 0.2);
    shadowPath.quadraticBezierTo(cx + moonR * 1.1, size.height * 0.42, cx, size.height * 0.64);
    canvas.drawPath(shadowPath, shadowPaint);

    // 暗影漩涡（装饰弧线）
    final vortexPaint = Paint()
      ..color = const Color(0xFF7B1FA2).withOpacity(opacity * 0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 3; i++) {
      final vortexPath = Path();
      final vr = moonR + 16 + i * 8;
      vortexPath.addArc(
        Rect.fromCircle(center: Offset(cx, size.height * 0.42), radius: vr),
        -pi * 0.4 + i * 0.3,
        pi * 0.8,
      );
      canvas.drawPath(vortexPath, vortexPaint);
    }

    if (cardType == 'spell') {
      _drawMagicCircle(canvas, size, baseColor, opacity);
    } else if (cardType == 'equip') {
      _drawShieldEmblem(canvas, size, baseColor, opacity);
    } else {
      _drawCreatureEye(canvas, size, baseColor, opacity);
    }
  }

  // ── Earth: 岩石 + 晶体 + 地纹 ────────────────────────────
  void _paintEarth(Canvas canvas, Size size) {
    final paint = Paint()..color = baseColor.withOpacity(opacity * 0.9);
    final lightPaint = Paint()..color = Color.lerp(baseColor, const Color(0xFFD7CCC8), 0.3)!.withOpacity(opacity);
    final cx = size.width / 2;

    // 底层岩石
    _drawRock(canvas, size.width * 0.4, size.height * 0.7, size.width * 0.45, size.height * 0.35, paint);
    _drawRock(canvas, size.width * 0.15, size.height * 0.75, size.width * 0.3, size.height * 0.28, lightPaint);
    _drawRock(canvas, size.width * 0.6, size.height * 0.78, size.width * 0.32, size.height * 0.25, lightPaint);

    // 中央大晶体
    _drawCrystal(canvas, cx, size.height * 0.5, size.width * 0.12, size.height * 0.35, baseColor, opacity);

    // 左右辅助晶体
    _drawCrystal(canvas, cx - size.width * 0.22, size.height * 0.6, size.width * 0.07, size.height * 0.22, baseColor, opacity * 0.8);
    _drawCrystal(canvas, cx + size.width * 0.2, size.height * 0.55, size.width * 0.08, size.height * 0.25, baseColor, opacity * 0.85);

    // 地面纹理线
    final linePaint = Paint()
      ..color = baseColor.withOpacity(opacity * 0.5)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 5; i++) {
      final y = size.height * (0.8 + i * 0.04);
      final path = Path();
      path.moveTo(0, y);
      for (double x = 0; x < size.width; x += 10) {
        path.lineTo(x, y + sin(x * 0.15 + i) * 2);
      }
      canvas.drawPath(path, linePaint);
    }

    if (cardType == 'spell') {
      _drawMagicCircle(canvas, size, baseColor, opacity);
    } else if (cardType == 'equip') {
      _drawShieldEmblem(canvas, size, baseColor, opacity);
    } else {
      _drawCreatureEye(canvas, size, baseColor, opacity);
    }
  }

  void _drawRock(Canvas canvas, double cx, double cy, double w, double h, Paint paint) {
    final path = Path();
    path.moveTo(cx - w * 0.5, cy + h * 0.5);
    path.lineTo(cx - w * 0.7, cy);
    path.lineTo(cx - w * 0.3, cy - h * 0.4);
    path.lineTo(cx + w * 0.2, cy - h * 0.5);
    path.lineTo(cx + w * 0.6, cy - h * 0.2);
    path.lineTo(cx + w * 0.5, cy + h * 0.5);
    path.close();
    canvas.drawPath(path, paint);
    // 高光
    final hiPaint = Paint()..color = Colors.white.withOpacity(0.15);
    final hiPath = Path();
    hiPath.moveTo(cx - w * 0.4, cy - h * 0.1);
    hiPath.lineTo(cx - w * 0.2, cy - h * 0.35);
    hiPath.lineTo(cx + w * 0.1, cy - h * 0.25);
    hiPath.lineTo(cx - w * 0.1, cy);
    hiPath.close();
    canvas.drawPath(hiPath, hiPaint);
  }

  void _drawCrystal(Canvas canvas, double cx, double cy, double w, double h, Color color, double op) {
    final paint = Paint()..color = color.withOpacity(op);
    final hiPaint = Paint()..color = Colors.white.withOpacity(op * 0.3);

    // 主晶体
    final path = Path();
    path.moveTo(cx, cy - h);         // 尖端
    path.lineTo(cx + w, cy - h * 0.2);
    path.lineTo(cx + w * 0.5, cy + h * 0.4);
    path.lineTo(cx, cy + h * 0.5);
    path.lineTo(cx - w * 0.5, cy + h * 0.4);
    path.lineTo(cx - w, cy - h * 0.2);
    path.close();
    canvas.drawPath(path, paint);

    // 高光面
    final hPath = Path();
    hPath.moveTo(cx, cy - h);
    hPath.lineTo(cx - w * 0.5, cy - h * 0.3);
    hPath.lineTo(cx - w * 0.3, cy);
    hPath.lineTo(cx, cy - h * 0.4);
    hPath.close();
    canvas.drawPath(hPath, hiPaint);
  }

  // ── Default ─────────────────────────────────────────────
  void _paintDefault(Canvas canvas, Size size) {
    final paint = Paint()..color = baseColor.withOpacity(opacity * 0.7);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width * 0.3, paint);
  }

  // ── 辅助：魔法阵（法术卡装饰）─────────────────────────────
  void _drawMagicCircle(Canvas canvas, Size size, Color color, double op) {
    final cx = size.width / 2;
    final cy = size.height * 0.52;
    final r = size.width * 0.14;
    final circlePaint = Paint()
      ..color = color.withOpacity(op * 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // 外圈
    canvas.drawCircle(Offset(cx, cy), r, circlePaint);
    // 内圈
    canvas.drawCircle(Offset(cx, cy), r * 0.55, circlePaint..color = color.withOpacity(op * 0.5));

    // 魔法符文（4个）
    final runePaint = Paint()
      ..color = color.withOpacity(op)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 4; i++) {
      final angle = i * pi / 2 - pi / 4;
      final rx = cx + cos(angle) * r * 0.75;
      final ry = cy + sin(angle) * r * 0.75;
      canvas.save();
      canvas.translate(rx, ry);
      canvas.rotate(angle + pi / 4);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 5, height: 8), runePaint);
      canvas.restore();
    }
  }

  // ── 辅助：盾牌纹章（装备卡装饰）─────────────────────────────
  void _drawShieldEmblem(Canvas canvas, Size size, Color color, double op) {
    final cx = size.width / 2;
    final shieldPaint = Paint()..color = color.withOpacity(op * 0.8);
    final hiPaint = Paint()..color = Colors.white.withOpacity(op * 0.25);
    final w = size.width * 0.22;
    final h = size.height * 0.28;

    // 盾牌外形
    final shieldPath = Path();
    shieldPath.moveTo(cx - w, size.height * 0.38);
    shieldPath.lineTo(cx + w, size.height * 0.38);
    shieldPath.lineTo(cx + w, size.height * 0.55);
    shieldPath.quadraticBezierTo(cx + w * 0.5, size.height * 0.72, cx, size.height * 0.78);
    shieldPath.quadraticBezierTo(cx - w * 0.5, size.height * 0.72, cx - w, size.height * 0.55);
    shieldPath.close();
    canvas.drawPath(shieldPath, shieldPaint);
    // 高光
    final hiPath = Path();
    hiPath.moveTo(cx - w * 0.7, size.height * 0.4);
    hiPath.lineTo(cx - w * 0.1, size.height * 0.4);
    hiPath.lineTo(cx - w * 0.3, size.height * 0.55);
    hiPath.lineTo(cx - w * 0.7, size.height * 0.5);
    hiPath.close();
    canvas.drawPath(hiPath, hiPaint);
  }

  // ── 辅助：生物瞳孔（单位卡装饰）─────────────────────────────
  void _drawCreatureEye(Canvas canvas, Size size, Color color, double op) {
    final cx = size.width / 2;
    final cy = size.height * 0.52;
    final eyeW = size.width * 0.22;
    final eyeH = eyeW * 0.55;

    // 眼眶
    final outlinePaint = Paint()..color = color.withOpacity(op * 0.8);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: eyeW, height: eyeH), outlinePaint);

    // 虹膜
    final irisPaint = Paint()..color = Color.lerp(color, Colors.black, 0.3)!.withOpacity(op);
    canvas.drawCircle(Offset(cx, cy), eyeW * 0.45, irisPaint);

    // 瞳孔
    final pupilPaint = Paint()..color = Colors.black.withOpacity(op);
    canvas.drawCircle(Offset(cx, cy), eyeW * 0.2, pupilPaint);

    // 高光点
    final hiPaint = Paint()..color = Colors.white.withOpacity(op * 0.9);
    canvas.drawCircle(Offset(cx - eyeW * 0.1, cy - eyeH * 0.15), eyeW * 0.08, hiPaint);

    // 眼眶高光弧
    final arcPaint = Paint()
      ..color = Colors.white.withOpacity(op * 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final arcPath = Path();
    arcPath.addArc(Rect.fromCenter(center: Offset(cx, cy - eyeH * 0.1), width: eyeW * 0.7, height: eyeH * 0.5), -pi, 0);
    canvas.drawPath(arcPath, arcPaint);
  }

  @override
  bool shouldRepaint(covariant CardIllustrationPainter old) =>
      element != old.element ||
      cardType != old.cardType ||
      baseColor != old.baseColor ||
      opacity != old.opacity;
}
