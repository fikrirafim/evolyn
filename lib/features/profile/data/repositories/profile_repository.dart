import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/user_profile.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ProfileRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // Mendapatkan UID pengguna yang sedang login
  String get _uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User belum login.');
    }

    return user.uid;
  }

  // Mengambil data profil pengguna
  Future<UserProfile?> getProfile() async {
    final snapshot = await _firestore
        .collection('users')
        .doc(_uid)
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return UserProfile.fromMap(snapshot.data()!);
  }

  // Memantau perubahan profil secara real-time
  Stream<UserProfile?> watchProfile() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      return UserProfile.fromMap(snapshot.data()!);
    });
  }

  // Memperbarui profil pengguna
  Future<void> updateProfile({
    required String displayName,
    String? bio,
  }) async {
    await _firestore.collection('users').doc(_uid).update({
      'displayName': displayName.trim(),
      if (bio != null) 'profile.bio': bio.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}