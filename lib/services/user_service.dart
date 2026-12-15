import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:money_mate/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  UserService({
    required FirebaseFirestore? firestore,
    required this._firebaseAuth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> createUserProfile(UserModel user) async {
    try {
      await _firestore.collection("users").doc(user.uid).set(user.toMap());
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? 'Failed to save user profile');
    }
  }

  Stream<UserModel?> watchUserProfile() {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) return Stream.value(null);

    return _firestore.collection("users").doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;

      // return UserModel(
      //   uid: doc.id,
      //   email: data['email'],
      //   fullName: data['fullName'],
      //   createdAt:
      //       (data['createdAt'] as Timestamp?)?.toDate() ??
      //       _firebaseAuth.currentUser?.metadata.creationTime ??
      //       DateTime.now(),
      // );
      return UserModel.fromFirestore(doc);
    });
  }

  Future<void> updateFullName(String newName) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) throw Exception("User not authenticated");

    final trimmed = newName.trim();
    if (trimmed.isEmpty) throw Exception('Name cannot be empty');

    await _firestore.collection("users").doc(user.uid).update({
      'fullName': trimmed,
    });
    await user.updateDisplayName(trimmed);
  }
}
