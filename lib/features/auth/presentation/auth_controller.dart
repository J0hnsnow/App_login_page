import 'package:flutter/foundation.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_exception.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_repository.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required AuthRepository authRepository,
    UserProfileRepository? profileRepository,
  }) : _authRepository = authRepository,
       _profileRepository = profileRepository;

  final AuthRepository _authRepository;
  final UserProfileRepository? _profileRepository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _run(() {
      return _authRepository.signIn(email: email, password: password);
    });
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required UserProfile profile,
  }) async {
    return _run(() async {
      final profileRepository = _profileRepository;
      if (profileRepository == null) {
        throw const AuthException('Profile storage is unavailable.');
      }
      final user = await _authRepository.signUp(
        email: email,
        password: password,
      );
      await profileRepository.save(uid: user.uid, profile: profile);
      await _authRepository.sendEmailVerification();
    });
  }

  Future<bool> sendPasswordReset(String email) async {
    return _run(() => _authRepository.sendPasswordResetEmail(email));
  }

  Future<bool> resendVerificationEmail() async {
    return _run(_authRepository.sendEmailVerification);
  }

  Future<bool> reloadUser() async {
    return _run(_authRepository.reloadCurrentUser);
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _setLoading(true);
    try {
      await action();
      _errorMessage = null;
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
