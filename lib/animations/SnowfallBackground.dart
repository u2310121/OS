import 'dart:math';
import 'package:flutter/material.dart';

class FallingSnowBackground extends StatefulWidget {
  const FallingSnowBackground({super.key});

  @override
  State<FallingSnowBackground> createState() => _FallingSnowBackgroundState();
}

class _FallingSnowBackgroundState extends State<FallingSnowBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _rand = Random();

  // ❄️ Local snowflake assets

  final List<String> snowAssets = [
    "assets/winter/snow1.png",
    "assets/winter/snow2.png",
    "assets/winter/snow3.png",
    "assets/winter/snow4.png",
    "assets/winter/snow5.png",
    "assets/winter/snow6.png",
  ];

  final List<double> snowSizes = [10, 15, 20]; // smaller than leaves
  final List<_Snowflake> _snowflakes = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();

    for (int i = 0; i < 30; i++) {
      _snowflakes.add(
        _Snowflake(
          asset: snowAssets[i % snowAssets.length],
          x: _rand.nextDouble(),
          y: _rand.nextDouble(),
          size: snowSizes[i % snowSizes.length],
          speed: 0.05 + _rand.nextDouble() * 0.1, // slow fall
          drift: (_rand.nextDouble() - 0.5) * 0.002, // gentle sway
          rotation: _rand.nextDouble() * 2 * pi,
          rotationSpeed: (_rand.nextDouble() - 0.5) * 0.001, // tiny spin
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
      return const SizedBox();
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Stack(
          children: _snowflakes.map((flake) {
            // update motion
            flake.y += flake.speed * 0.005;
            flake.x += flake.drift;
            flake.rotation += flake.rotationSpeed;

            // reset flake when out of screen
            if (flake.y * height > height) {
              flake.y = -flake.size / height;
              flake.x = _rand.nextDouble();
            }

            return Positioned(
              left: (flake.x * width).clamp(0.0, width - flake.size),
              top: flake.y * height,
              child: Transform.rotate(
                angle: flake.rotation,
                child: Image.asset(
                  flake.asset,
                  width: flake.size,
                  height: flake.size,
                  colorBlendMode: BlendMode.screen,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _Snowflake {
  String asset;
  double x;
  double y;
  double size;
  double speed;
  double drift;
  double rotation;
  double rotationSpeed;

  _Snowflake({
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
