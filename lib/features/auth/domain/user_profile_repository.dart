import 'package:flutter_nduthi/features/auth/domain/user_profile.dart';

abstract interface class UserProfileRepository {
  Future<void> save({
    required String uid,
    required UserProfile profile,
  });
}
