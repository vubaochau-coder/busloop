import 'package:flutter/material.dart';

/// A coin icon and an amount.
class CoinLabelWidget extends StatelessWidget {
  const CoinLabelWidget({super.key, required this.coins, this.size = 16});

  final int coins;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.monetization_on, color: const Color(0xFFF2A900), size: size),
        const SizedBox(width: 2),
        Text(
          '$coins',
          style: TextStyle(fontSize: size, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
