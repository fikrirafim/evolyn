
import 'package:cloud_firestore/cloud_firestore.dart';

enum GoalStatus {
  active,
  completed,
  archived,
}

class Goal {
  final String id;
  final String title;
  final String description;
  final String category;

  final int targetValue;
  final int currentValue;
  final String unit;

  final DateTime startDate;
  final DateTime? deadline;

  final GoalStatus status;
  final int milestoneCount;

  final List<String> linkedActivityIds;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Goal({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    required this.targetValue,
    this.currentValue = 0,
    required this.unit,
    required this.startDate,
    this.deadline,
    this.status = GoalStatus.active,
    this.milestoneCount = 4,
    this.linkedActivityIds = const [],
    this.createdAt,
    this.updatedAt,
  });

  // Mengubah data Firestore menjadi Goal.
  factory Goal.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return Goal(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      targetValue:
          (data['targetValue'] as num?)?.toInt() ?? 0,
      currentValue:
          (data['currentValue'] as num?)?.toInt() ?? 0,
      unit: data['unit'] ?? '',
      startDate: data['startDate'] is Timestamp
          ? (data['startDate'] as Timestamp).toDate()
          : DateTime.now(),
      deadline: data['deadline'] is Timestamp
          ? (data['deadline'] as Timestamp).toDate()
          : null,
      status: GoalStatus.values.firstWhere(
        (value) => value.name == data['status'],
        orElse: () => GoalStatus.active,
      ),
      milestoneCount:
          (data['milestoneCount'] as num?)?.toInt() ?? 4,
      linkedActivityIds:
          List<String>.from(data['linkedActivityIds'] ?? []),
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: data['updatedAt'] is Timestamp
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Mengubah Goal menjadi data yang dapat disimpan di Firestore.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'unit': unit,
      'startDate': Timestamp.fromDate(startDate),
      'deadline': deadline != null
          ? Timestamp.fromDate(deadline!)
          : null,
      'status': status.name,
      'milestoneCount': milestoneCount,
      'linkedActivityIds': linkedActivityIds,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : null,
      'updatedAt': updatedAt != null
          ? Timestamp.fromDate(updatedAt!)
          : null,
    };
  }

  // Progress Goal dalam persentase.
  double get progressPercentage {
    if (targetValue <= 0) return 0;

    final progress =
        (currentValue / targetValue) * 100;

    return progress.clamp(0.0, 100.0);
  }

  // Memeriksa apakah Goal sudah mencapai target.
  bool get isCompleted {
    return currentValue >= targetValue;
  }

  // Sisa progress yang dibutuhkan.
  int get remainingValue {
    return (targetValue - currentValue).clamp(0, targetValue);
  }
}
