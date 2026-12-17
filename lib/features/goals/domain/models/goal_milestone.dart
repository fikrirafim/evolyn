import 'package:cloud_firestore/cloud_firestore.dart';

class GoalMilestone {
  final String id;
  final String title;
  final String description;
  final int targetValue;
  final bool isCompleted;
  final DateTime? completedAt;
  final bool bonusExpClaimed;
  final DateTime? createdAt;

  const GoalMilestone({
    required this.id,
    required this.title,
    this.description = '',
    required this.targetValue,
    this.isCompleted = false,
    this.completedAt,
    this.bonusExpClaimed = false,
    this.createdAt,
  });

  factory GoalMilestone.fromMap(String id, Map<String, dynamic> data) {
    return GoalMilestone(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      targetValue: (data['targetValue'] as num?)?.toInt() ?? 0,
      isCompleted: data['isCompleted'] == true,
      completedAt: data['completedAt'] is Timestamp
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      bonusExpClaimed: data['bonusExpClaimed'] == true,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}
