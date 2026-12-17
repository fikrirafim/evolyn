
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/progression.dart';

class DashboardRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DashboardRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    return user.uid;
  }

  // Mengambil data progression satu kali.
  Future<Progression?> getProgression() async {
    final snapshot = await _firestore
        .collection('users')
        .doc(_uid)
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    final data = snapshot.data()!;
    final progressionData =
        data['progression'] as Map<String, dynamic>?;

    if (progressionData == null) {
      return null;
    }

    return Progression.fromMap(progressionData);
  }

  // Memantau perubahan progression secara realtime.
  Stream<Progression?> watchProgression() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      final data = snapshot.data()!;
      final progressionData =
          data['progression'] as Map<String, dynamic>?;

      if (progressionData == null) {
        return null;
      }

      return Progression.fromMap(progressionData);
    });
  }
}
