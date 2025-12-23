import 'dart:math';
import 'package:flutter/material.dart';

class FallingLeavesBackground extends StatefulWidget {
  const FallingLeavesBackground({super.key});

  @override
  State<FallingLeavesBackground> createState() =>
      _FallingLeavesBackgroundState();
}

class _FallingLeavesBackgroundState extends State<FallingLeavesBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _rand = Random();

  // 🍂 Local transparent autumn leaf assets
  final List<String> leafAssets = [
    "assets/autumn/leaf1.png",
    "assets/autumn/leaf2.png",
    "assets/autumn/leaf3.png",
    "assets/autumn/leaf4.png",
    "assets/autumn/leaf5.png",
  ];

  final List<double> leafSizes = [30, 45, 60];
  final List<_Leaf> _leaves = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60), // smoother animation
    )..repeat();

    for (int i = 0; i < 15; i++) {
      _leaves.add(
        _Leaf(
          asset: leafAssets[i % leafAssets.length],
          x: _rand.nextDouble(),
          y: _rand.nextDouble(),
          size: leafSizes[i % leafSizes.length],
          speed: 0.2 + _rand.nextDouble() * 0.2, // 🌿 slow fall
          drift: (_rand.nextDouble() - 0.5) * 0.001, // 🌿 gentle drift
          rotation: _rand.nextDouble() * 2 * pi,
          rotationSpeed: (_rand.nextDouble() - 0.5) * 0.002, // 🌿 slow spin
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    if (width == 0 || height == 0) {
      return const SizedBox(); // 🛡️ safety: avoid divide-by-zero
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Stack(
          children: _leaves.map((leaf) {
            // update motion
            leaf.y += leaf.speed * 0.005;
            leaf.x += leaf.drift;
            leaf.rotation += leaf.rotationSpeed;

            // reset leaf when out of screen
            if (leaf.y * height > height) {
              leaf.y = -leaf.size / height;
              leaf.x = _rand.nextDouble();
            }

            return Positioned(
              left: (leaf.x * width).clamp(0.0, width - leaf.size),
              top: leaf.y * height,
              child: Transform.rotate(
                angle: leaf.rotation,
                child: Image.asset(
                  leaf.asset,
                  width: leaf.size,
                  height: leaf.size,
                  colorBlendMode: BlendMode.multiply,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _Leaf {
  String asset;
  double x;
  double y;
  double size;
  double speed;
  double drift;
  double rotation;
  double rotationSpeed;

  _Leaf({
    required this.asset,
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.drift,
    required this.rotation,
    required this.rotationSpeed,
  });
}
