import 'package:flutter/material.dart';
import 'package:evolyn/features/activities/domain/models/activity_occurrence.dart';

class UpcomingActivities extends StatelessWidget {
  final List<ActivityOccurrence> occurrences;
  final VoidCallback? onSeeAll;

  const UpcomingActivities({
    super.key,
    required this.occurrences,
    this.onSeeAll,
  });

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'learning':
        return Icons.menu_book;
      case 'health':
        return Icons.fitness_center;
      case 'personal growth':
        return Icons.auto_awesome;
      case 'work':
        return Icons.work_outline;
      default:
        return Icons.flag_outlined;
    }
  }

  String _formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return date;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);

    if (target == today) return 'Today';

    return '${parsedDate.day.toString().padLeft(2, '0')}/'
        '${parsedDate.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final todayKey = _dateKey(DateTime.now());

    final upcomingOccurrences =
        occurrences
            .where(
              (occurrence) =>
                  occurrence.isPending &&
                  occurrence.scheduledDate.compareTo(todayKey) >= 0,
            )
            .toList()
          ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));

    final visibleOccurrences = upcomingOccurrences.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Upcoming Activities',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: const Text(
                'See All',
                style: TextStyle(color: Color(0xFFA68AF0)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (visibleOccurrences.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF252A3B),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'You have no upcoming activities. '
              'Enjoy your free time or create a new activity!',
              style: TextStyle(color: Color(0xFFB9B5C9), fontSize: 12),
            ),
          )
        else
          ...visibleOccurrences.map((occurrence) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF252A3B),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFA68AF0).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getCategoryIcon(occurrence.category),
                      color: const Color(0xFFA68AF0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          occurrence.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${occurrence.category} • '
                          '${occurrence.difficulty.toUpperCase()} • '
                          '${occurrence.expReward} EXP',
                          style: const TextStyle(
                            color: Color(0xFFB9B5C9),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.radio_button_unchecked,
                        color: Color(0xFFB9B5C9),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(occurrence.scheduledDate),
                        style: const TextStyle(
                          color: Color(0xFFB9B5C9),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

String _dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');

  return '$year-$month-$day';
}