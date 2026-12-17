import 'package:cloud_firestore/cloud_firestore.dart';

class Progression {
  final int totalExp;
  final int level;
  final String? rank;
  final double disciplineScore;
  final int currentStreak;
  final int longestStreak;
  final String? lastStreakDate;
  final DateTime? lastEvaluatedAt;

  const Progression({
    required this.totalExp,
    required this.level,
    this.rank,
    required this.disciplineScore,
    required this.currentStreak,
    required this.longestStreak,
    this.lastStreakDate,
    this.lastEvaluatedAt,
  });

  factory Progression.fromMap(Map<String, dynamic> data) {
    return Progression(
      totalExp: (data['totalExp'] as num?)?.toInt() ?? 0,
      level: (data['level'] as num?)?.toInt() ?? 1,
      rank: data['rank'] as String?,
      disciplineScore: (data['disciplineScore'] as num?)?.toDouble() ?? 0.0,
      currentStreak: (data['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (data['longestStreak'] as num?)?.toInt() ?? 0,
      lastStreakDate: data['lastStreakDate'] as String?,
      lastEvaluatedAt: data['lastEvaluatedAt'] is Timestamp
          ? (data['lastEvaluatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalExp': totalExp,
      'level': level,
      'rank': rank,
      'disciplineScore': disciplineScore,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastStreakDate': lastStreakDate,
      'lastEvaluatedAt': lastEvaluatedAt != null
          ? Timestamp.fromDate(lastEvaluatedAt!)
          : null,
    };
  }
}
