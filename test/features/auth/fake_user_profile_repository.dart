import 'package:flutter_nduthi/features/auth/domain/auth_exception.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile_repository.dart';

class FakeUserProfileRepository implements UserProfileRepository {
  int saveCalls = 0;
  String? savedUid;
  UserProfile? savedProfile;
  AuthException? saveError;

  @override
  Future<void> save({
    required String uid,
    required UserProfile profile,
  }) async {
    saveCalls++;
    final error = saveError;
    if (error != null) {
      throw error;
    }
    savedUid = uid;
    savedProfile = profile;
  }
}
