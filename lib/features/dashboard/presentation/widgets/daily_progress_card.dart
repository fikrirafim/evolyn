
import 'package:flutter/material.dart';

class DailyProgressCard extends StatelessWidget {
  final int completedCount;
  final int totalCount;

  const DailyProgressCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    // Pastikan nilai tidak melebihi batas.
    final safeTotal = totalCount < 0 ? 0 : totalCount;
    final safeCompleted = completedCount
        .clamp(0, safeTotal);

    final progress = safeTotal == 0
        ? 0.0
        : safeCompleted / safeTotal;

    final percentage = (progress * 100).toStringAsFixed(0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF252A3B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Progress",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(
                Icons.calendar_today_outlined,
                color: Color(0xFFA68AF0),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$safeCompleted',
                style: const TextStyle(
                  color: Color(0xFFA68AF0),
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  ' / $safeTotal activities completed',
                  style: const TextStyle(
                    color: Color(0xFFB9B5C9),
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: Color(0xFFE5B85C),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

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

          const SizedBox(height: 12),

          Text(
            safeTotal == 0
                ? 'No activities scheduled for today.'
                : safeCompleted == safeTotal
                    ? 'Great job! All activities completed.'
                    : 'Keep going! You still have '
                        '${safeTotal - safeCompleted} activities left.',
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
