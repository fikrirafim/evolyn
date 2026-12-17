import 'package:cloud_firestore/cloud_firestore.dart';

enum OccurrenceStatus { pending, completed }

class ActivityOccurrence {
  final String id;
  final String activityId;
  final String title;
  final String description;
  final String category;
  final String difficulty;
  final int expReward;
  final String scheduledDate;
  final OccurrenceStatus status;
  final List<String> linkedGoalIds;

  // Snapshot kontribusi Activity terhadap masing-masing Goal.
  final Map<String, int> goalContributions;

  final DateTime? createdAt;
  final DateTime? completedAt;

  const ActivityOccurrence({
    required this.id,
    required this.activityId,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.expReward,
    required this.scheduledDate,
    required this.status,
    required this.linkedGoalIds,
    this.goalContributions = const {},
    this.createdAt,
    this.completedAt,
  });

  factory ActivityOccurrence.fromMap(String id, Map<String, dynamic> data) {
    final rawContributions = Map<String, dynamic>.from(
      data['goalContributions'] ?? {},
    );

    return ActivityOccurrence(
      id: id,
      activityId: data['activityId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      difficulty: data['difficulty'] ?? '',
      expReward: (data['expReward'] as num?)?.toInt() ?? 0,
      scheduledDate: data['scheduledDate'] ?? '',
      status: data['status'] == 'completed'
          ? OccurrenceStatus.completed
          : OccurrenceStatus.pending,
      linkedGoalIds: List<String>.from(data['linkedGoalIds'] ?? []),
      goalContributions: rawContributions.map(
        (key, value) => MapEntry(key, (value as num).toInt()),
      ),
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] is Timestamp
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  bool get isCompleted => status == OccurrenceStatus.completed;

  bool get isPending => status == OccurrenceStatus.pending;
}
