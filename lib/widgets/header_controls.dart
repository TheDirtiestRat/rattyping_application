import 'package:flutter/material.dart';

class HeaderControls extends StatelessWidget {
  final int timeLeft;
  final Color accentColor;

  const HeaderControls({
    super.key,
    required this.timeLeft,           //EC5B38
    this.accentColor = const Color(0xFF547A95),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'RatTyping',
          style: TextStyle(
            color: accentColor,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          '$timeLeft',
          style: TextStyle(
            color: accentColor,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}