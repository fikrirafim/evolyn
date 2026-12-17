
import 'package:flutter/material.dart';

class StatsCard extends StatelessWidget {
  final String rank;
  final double disciplineScore;
  final int currentStreak;

  const StatsCard({
    super.key,
    required this.rank,
    required this.disciplineScore,
    required this.currentStreak,
  });

  Widget _buildStat({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF252A3B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFFB9B5C9),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStat(
          icon: Icons.military_tech,
          title: 'Rank',
          value: rank,
          subtitle: 'Current rank',
          color: const Color(0xFFE5B85C),
        ),
        const SizedBox(width: 10),
        _buildStat(
          icon: Icons.track_changes,
          title: 'Discipline',
          value: '${disciplineScore.toStringAsFixed(0)}%',
          subtitle: 'Discipline score',
          color: const Color(0xFFA68AF0),
        ),
        const SizedBox(width: 10),
        _buildStat(
          icon: Icons.local_fire_department,
          title: 'Streak',
          value: '$currentStreak',
          subtitle: 'Days active',
          color: const Color(0xFFFF9B71),
        ),
      ],
    );
  }
}
