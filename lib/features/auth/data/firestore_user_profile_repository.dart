import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_exception.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile_repository.dart';

class FirestoreUserProfileRepository implements UserProfileRepository {
  FirestoreUserProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<void> save({
    required String uid,
    required UserProfile profile,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set(
        profile.toMap(),
        SetOptions(merge: true),
      );
    } on FirebaseException {
      throw AuthException(
        'Your account was created, but the profile could not be saved. '
        'Please try again.',
      );
    }
  }
}
