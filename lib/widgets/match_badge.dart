import 'package:flutter/material.dart';

class MatchBadge extends StatelessWidget {
  final int score;
  final bool large;
  const MatchBadge({super.key, required this.score, this.large = false});

  static Color colorFor(int score) {
    if (score >= 75) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final c = colorFor(score);
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: large ? 16 : 10, vertical: large ? 8 : 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$score %',
        style: TextStyle(
          color: c,
          fontWeight: FontWeight.w800,
          fontSize: large ? 20 : 13,
        ),
      ),
    );
  }
}