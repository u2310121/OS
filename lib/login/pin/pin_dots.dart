import 'package:flutter/material.dart';

class PinDotIndicator extends StatelessWidget {
  final int currentLength;
  final int pinLength;
  final Color color;

  const PinDotIndicator({
    super.key,
    required this.currentLength,
    this.pinLength = 4,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pinLength, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: index < currentLength ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}