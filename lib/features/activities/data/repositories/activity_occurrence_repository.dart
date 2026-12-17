
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/activity_occurrence.dart';

class ActivityOccurrenceRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ActivityOccurrenceRepository({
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

  CollectionReference<Map<String, dynamic>>
      get _occurrencesRef {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('activity_occurrences');
  }

  // Memantau seluruh occurrence secara realtime.
  Stream<List<ActivityOccurrence>> watchOccurrences() {
    return _occurrencesRef
        .orderBy('scheduledDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ActivityOccurrence.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // Mengambil occurrence berdasarkan tanggal.
  Stream<List<ActivityOccurrence>> watchOccurrencesByDate(
    String date,
  ) {
    return _occurrencesRef
        .where('scheduledDate', isEqualTo: date)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ActivityOccurrence.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }
}
