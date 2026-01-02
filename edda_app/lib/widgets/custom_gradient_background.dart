import 'dart:math';
import 'package:flutter/material.dart';
import 'package:mesh_gradient/mesh_gradient.dart';

class LiquidTopBackground extends StatefulWidget {
  const LiquidTopBackground({super.key, required this.child});
  final Widget child;

  @override
  State<LiquidTopBackground> createState() => _LiquidTopBackgroundState();
}

class _LiquidTopBackgroundState extends State<LiquidTopBackground>
    with TickerProviderStateMixin {
  late final MeshGradientController _mesh;

  @override
  void initState() {
    super.initState();

    _mesh = MeshGradientController(
      vsync: this,
      points: [
        _pt(const Offset(-0.2, -0.25), const Color(0xFFFFC2DE)), // pink
        _pt(const Offset( 1.2, -0.25), const Color(0xFFD8C8FF)), // lavender
        _pt(const Offset( 0.2,  0.05), const Color(0xFFFFEBC7)), // peach
        _pt(const Offset( 0.8,  0.10), const Color(0xFFD8F9FF)), // cyan
      ],
    );

    // very slow perpetual drift
    _animateForever();
  }

  MeshGradientPoint _pt(Offset pos, Color c) => MeshGradientPoint(position: pos, color: c);

  void _animateForever() async {
    final rnd = Random();
    for (;;) {
      await _mesh.animateSequence(
        duration: const Duration(seconds: 20),
        sequences: List.generate(_mesh.points.value.length, (i) {
          return AnimationSequence(
            pointIndex: i,
            newPoint: _pt(
              Offset(rnd.nextDouble() * 1.6 - 0.3, rnd.nextDouble() * 0.4 - 0.3),
              _mesh.points.value[i].color,
            ),
            interval: Interval(i * 0.15, 0.7 + i * 0.05, curve: Curves.easeInOut),
          );
        }),
      );
    }
  }

  @override
  void dispose() {
    _mesh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // top 42 % colourful “liquid”
        Positioned.fill(
          child: ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 0.42,
              child: MeshGradient(
                controller: _mesh,
                options: MeshGradientOptions(
                  blend: 4.0,        // high blur → no hard edges
                  noiseIntensity: .3 // tiny grain so shapes look organic
                ),
              ),
            ),
          ),
        ),

        // soft fade to white
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(0, -1), end: Alignment(0, 0.4),
                colors: [Colors.transparent, Colors.white],
              ),
            ),
          ),
        ),

        widget.child,
      ],
    );
  }
}
