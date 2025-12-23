import 'package:flutter/material.dart';

class PinKeyboard extends StatelessWidget {
  final Function(String) onPressed;
  final bool showFingerprint;
  final VoidCallback? onFingerprint;
  final Color color;

  const PinKeyboard({
    super.key,
    required this.onPressed,
    required this.color,
    this.showFingerprint = false,
    this.onFingerprint,
  });

  @override
  Widget build(BuildContext context) {
    final keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      'finger', '0', 'del'
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: GridView.builder(
        shrinkWrap: true,
        itemCount: keys.length,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (_, index) {
          final key = keys[index];

          if (key == 'finger') {
            return showFingerprint
                ? IconButton(
                    onPressed: onFingerprint,
                    icon: Icon(Icons.fingerprint, color: color, size: 24),
                  )
                : const SizedBox.shrink();
          } else if (key == 'del') {
            return IconButton(
              onPressed: () => onPressed('del'),
              icon: Icon(Icons.backspace, color: color),
            );
          } else {
            return ElevatedButton(
              onPressed: () => onPressed(key),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: color,
                textStyle: const TextStyle(fontSize: 22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(key),
            );
          }
        },
      ),
    );
  }
}