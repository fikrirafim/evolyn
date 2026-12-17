import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityDifficulty { easy, medium, hard }

enum ActivityScheduleType { once, weekly }

class Activity {
  final String id;
  final String title;
  final String description;
  final String category;
  final ActivityDifficulty difficulty;
  final ActivityScheduleType scheduleType;

  final DateTime? scheduledDate;
  final List<int> weekdays;
  final DateTime startDate;
  final DateTime? endDate;

  final List<String> linkedGoalIds;

  // Goal ID dan jumlah kontribusi Activity terhadap Goal tersebut.
  final Map<String, int> goalContributions;

  final bool isActive;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.scheduleType,
    this.scheduledDate,
    this.weekdays = const [],
    required this.startDate,
    this.endDate,
    this.linkedGoalIds = const [],
    this.goalContributions = const {},
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Activity.fromMap(String id, Map<String, dynamic> data) {
    DateTime? parseDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      }

      if (value is DateTime) {
        return value;
      }

      return null;
    }

    final rawContributions = Map<String, dynamic>.from(
      data['goalContributions'] ?? {},
    );

    return Activity(
      id: id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? '',
      difficulty: ActivityDifficulty.values.firstWhere(
        (value) => value.name == data['difficulty'],
        orElse: () => ActivityDifficulty.easy,
      ),
      scheduleType: ActivityScheduleType.values.firstWhere(
        (value) => value.name == data['scheduleType'],
        orElse: () => ActivityScheduleType.once,
      ),
      scheduledDate: parseDate(data['scheduledDate']),
      weekdays: (data['weekdays'] as List<dynamic>? ?? [])
          .map((value) => (value as num).toInt())
          .toList(),
      startDate: parseDate(data['startDate']) ?? DateTime.now(),
      endDate: parseDate(data['endDate']),
      linkedGoalIds: List<String>.from(data['linkedGoalIds'] ?? []),
      goalContributions: rawContributions.map(
        (key, value) => MapEntry(key, (value as num).toInt()),
      ),
      isActive: data['isActive'] as bool? ?? true,
      createdAt: parseDate(data['createdAt']),
      updatedAt: parseDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty.name,
      'scheduleType': scheduleType.name,
      'scheduledDate': scheduledDate != null
          ? Timestamp.fromDate(scheduledDate!)
          : null,
      'weekdays': weekdays,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'linkedGoalIds': linkedGoalIds,
      'goalContributions': goalContributions,
      'isActive': isActive,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
