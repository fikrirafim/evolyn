import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/activity.dart';

class ActivityRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ActivityRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _activitiesRef {
    return _firestore.collection('users').doc(_uid).collection('activities');
  }

  // Membuat Activity baru
  Future<void> createActivity(Activity activity) async {
    final docRef = _activitiesRef.doc();

    final now = Timestamp.now();

    final data = activity.toMap();

    data.remove('createdAt');
    data.remove('updatedAt');

    await docRef.set({...data, 'createdAt': now, 'updatedAt': now});
  }

  // Mengambil seluruh Activity
  Future<List<Activity>> getActivities() async {
    final snapshot = await _activitiesRef
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      return Activity.fromMap(doc.id, doc.data());
    }).toList();
  }

  // Memantau Activity secara realtime
  Stream<List<Activity>> watchActivities() {
    return _activitiesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Activity.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  // Mengubah Activity

  // Mengubah Activity
  Future<void> updateActivity({
    required String activityId,
    required Map<String, dynamic> data,
  }) async {
    final updateData = <String, dynamic>{
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Mengelola waktu deaktivasi.
    if (data.containsKey('isActive')) {
      if (data['isActive'] == true) {
        // Activity diaktifkan kembali.
        updateData['deactivatedAt'] = FieldValue.delete();
      } else if (data['isActive'] == false) {
        // Activity dinonaktifkan.
        updateData['deactivatedAt'] = FieldValue.serverTimestamp();
      }
    }

    await _activitiesRef.doc(activityId).update(updateData);
  }

  // Menonaktifkan Activity
  Future<void> deactivateActivity(String activityId) async {
    await _activitiesRef.doc(activityId).update({
      'isActive': false,
      'deactivatedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
