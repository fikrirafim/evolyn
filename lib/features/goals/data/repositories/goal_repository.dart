import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/goal.dart';
import '../../domain/models/goal_milestone.dart';

class GoalRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  GoalRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _goalsRef =>
      _firestore.collection('users').doc(_userId).collection('goals');

  // Memantau milestone sebuah Goal secara realtime.
  Stream<List<GoalMilestone>> watchMilestones(String goalId) {
    return _goalsRef
        .doc(goalId)
        .collection('milestones')
        .orderBy('targetValue')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => GoalMilestone.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // Membuat Goal beserta milestone otomatis.
  Future<String> createGoal(Goal goal) async {
    if (goal.targetValue <= 0) {
      throw Exception('Target Goal harus lebih dari 0.');
    }

    if (goal.milestoneCount < 1 || goal.milestoneCount > 10) {
      throw Exception('Jumlah milestone harus antara 1 sampai 10.');
    }

    if (goal.deadline != null && goal.deadline!.isBefore(goal.startDate)) {
      throw Exception('Deadline tidak boleh sebelum tanggal mulai.');
    }

    final goalRef = _goalsRef.doc();
    final batch = _firestore.batch();

    final goalData = goal.toMap()
      ..['createdAt'] = FieldValue.serverTimestamp()
      ..['updatedAt'] = FieldValue.serverTimestamp()
      ..['currentValue'] = 0
      ..['status'] = GoalStatus.active.name;

    batch.set(goalRef, goalData);

    // Membuat milestone berdasarkan target Goal.
    for (int i = 1; i <= goal.milestoneCount; i++) {
      final milestoneId = 'milestone_$i';

      final milestoneTarget = (goal.targetValue * i / goal.milestoneCount)
          .ceil();

      final milestoneRef = goalRef.collection('milestones').doc(milestoneId);

      batch.set(milestoneRef, {
        'title': 'Milestone $i',
        'description': '',
        'targetValue': milestoneTarget,
        'isCompleted': false,
        'completedAt': null,
        'bonusExpClaimed': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();

    return goalRef.id;
  }

  // Mengambil seluruh Goal milik user.
  Future<List<Goal>> getGoals() async {
    final snapshot = await _goalsRef
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Goal.fromMap(doc.id, doc.data()))
        .toList();
  }

  // Memantau perubahan Goal secara realtime.
  Stream<List<Goal>> watchGoals() {
    return _goalsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Goal.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // Mengambil detail satu Goal.
  Future<Goal?> getGoal(String goalId) async {
    final doc = await _goalsRef.doc(goalId).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return Goal.fromMap(doc.id, doc.data()!);
  }

  // Memperbarui informasi Goal.

  // Memperbarui informasi Goal tanpa mengubah progress dan milestone.

  Future<void> updateGoal(Goal goal) async {
    final goalRef = _goalsRef.doc(goal.id);
    final existingDoc = await goalRef.get();

    if (!existingDoc.exists || existingDoc.data() == null) {
      throw Exception('Goal tidak ditemukan.');
    }

    final existingData = existingDoc.data()!;
    final startDateValue = existingData['startDate'];

    final startDate = startDateValue is Timestamp
        ? startDateValue.toDate()
        : goal.startDate;

    if (goal.deadline != null) {
      final startDay = DateTime(startDate.year, startDate.month, startDate.day);

      final deadlineDay = DateTime(
        goal.deadline!.year,
        goal.deadline!.month,
        goal.deadline!.day,
      );

      if (deadlineDay.isBefore(startDay)) {
        throw Exception('Deadline tidak boleh sebelum tanggal mulai.');
      }
    }

    final goalData = goal.toMap();

    await goalRef.update({
      'title': goalData['title'],
      'description': goalData['description'],
      'category': goalData['category'],
      'unit': goalData['unit'],
      'deadline': goalData['deadline'],
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unarchiveGoal(String goalId) async {
    final goalRef = _goalsRef.doc(goalId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(goalRef);

      if (!snapshot.exists || snapshot.data() == null) {
        throw Exception('Goal tidak ditemukan.');
      }

      final currentStatus = snapshot.data()!['status'];

      if (currentStatus != GoalStatus.archived.name) {
        throw Exception('Hanya Goal yang diarsipkan yang dapat dipulihkan.');
      }

      transaction.update(goalRef, {
        'status': GoalStatus.active.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Mengarsipkan Goal tanpa menghapus datanya.
  Future<void> archiveGoal(String goalId) async {
    await _goalsRef.doc(goalId).update({
      'status': GoalStatus.archived.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
