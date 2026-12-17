
import 'package:flutter/material.dart';

class ProgressionCard extends StatelessWidget {
  final int level;
  final int totalExp;

  const ProgressionCard({
    super.key,
    required this.level,
    required this.totalExp,
  });

  // Menghitung total EXP minimum untuk mencapai suatu level.
  int _getLevelThreshold(int targetLevel) {
    final n = targetLevel - 1;

    return 100 * n + 25 * n * (n - 1);
  }

  @override
  Widget build(BuildContext context) {
    final currentLevelExp = _getLevelThreshold(level);
    final nextLevelExp = _getLevelThreshold(level + 1);

    final requiredExp = nextLevelExp - currentLevelExp;
    final earnedExp = (totalExp - currentLevelExp)
        .clamp(0, requiredExp);

    final progress = requiredExp > 0
        ? earnedExp / requiredExp
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF252A3B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFA68AF0).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'YOUR PROGRESSION',
                style: TextStyle(
                  color: Color(0xFFB9B5C9),
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(
                Icons.auto_awesome,
                color: Color(0xFFE5B85C),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'LV. $level',
                style: const TextStyle(
                  color: Color(0xFFA68AF0),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '$totalExp EXP',
                style: const TextStyle(
                  color: Color(0xFFE5B85C),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFF41465A),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFA68AF0),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$earnedExp / $requiredExp EXP',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Color(0xFFA68AF0),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            '${requiredExp - earnedExp} EXP lagi menuju Level ${level + 1}',
            style: const TextStyle(
              color: Color(0xFFB9B5C9),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
