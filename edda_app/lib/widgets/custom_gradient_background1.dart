import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';

class FlowingBackground extends StatelessWidget {
  const FlowingBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(seconds: 20),
      control: Control.mirror,
      builder: (_, value, __) => CustomPaint(
        size: Size.infinite,
        painter: _FlowPainter(value),
      ),
    );
  }
}

// ———————————————————————————————————————————————
// Painter: мягкие «облака» + лёгкое движение и перелив цвета
// ———————————————————————————————————————————————
class _FlowPainter extends CustomPainter {
  final double t;    // 0..1 от simple_animations
  _FlowPainter(this.t);

  final _rnd = math.Random();

  // Базовые слегка пастельные тона
  static const _palette = [
    Color(0xFFFFC8B0), // персиковый
    Color(0xFFD7C5FF), // сиреневый
    Color(0xFFFFE4C4), // бледно‑оранжевый
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // 1) нежный вертикальный градиент, чтобы фон был чуть‑чуть окрашен
    // final bg = Paint()
    //   ..shader = const LinearGradient(
    //     begin: Alignment.topCenter,
    //     end: Alignment.bottomCenter,
    //     colors: [Color(0xFFFFF3EC), Color(0xFFEFE9FD)],
    //   ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    // canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bg);

    // 2) «облака»
    const cloudCount = 4;
    for (var i = 0; i < cloudCount; i++) {
      final baseColor = _palette[i % _palette.length];
      // Цвет мягко перетекает туда‑обратно
      final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi + i);
      final cloudColor = Color.lerp(baseColor, Colors.white, pulse)!;

      _drawCloud(
        canvas,
        size,
        color: cloudColor.withAlpha((0.70 * 255).round()),
        // Центры в верхних 40 % экрана
        baseX: (0.15 + 0.2 * i) % 1.0,
        baseY: 0.10 + 0.20 * (i.isEven ? 1 : 0),
        phase: i * 1.3,
      );
    }
  }

  // Рисуем «органический» размазанный контур
  void _drawCloud(
    Canvas canvas,
    Size size, {
    required Color color,
    required double baseX,
    required double baseY,
    required double phase,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);

    final center = Offset(
      size.width * (baseX + 0.02 * math.sin(phase + t * 2 * math.pi)),
      size.height * (baseY + 0.02 * math.cos(phase + t * 2 * math.pi)),
    );

    final radius = size.width * 0.50; // очень большая «подушка»

    // Нечёткая форма: 12 точек со случайным «вздутием»
    const points = 12;
    final path = Path()..moveTo(center.dx + radius, center.dy);
    for (var i = 1; i <= points; i++) {
      final angle = 2 * math.pi * i / points;
      final jitter = 0.90 + 0.12 * math.sin(angle * 3 + phase + t * 4 * math.pi);
      final r = radius * jitter;
      path.lineTo(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FlowPainter old) => old.t != t;
}
