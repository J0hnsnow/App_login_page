import 'dart:async';

import 'package:flutter_nduthi/features/auth/domain/auth_exception.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_repository.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_user.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initialUser}) : _user = initialUser;

  final _authStateController = StreamController<AuthUser?>.broadcast();
  AuthUser? _user;

  int signInCalls = 0;
  int signUpCalls = 0;
  int passwordResetCalls = 0;
  int verificationEmailCalls = 0;
  int reloadCalls = 0;
  int signOutCalls = 0;

  AuthException? signInError;
  AuthException? signUpError;
  AuthException? passwordResetError;
  AuthException? verificationError;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _user;
    yield* _authStateController.stream;
  }

  @override
  Future<AuthUser?> currentUser() async => _user;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    final error = signInError;
    if (error != null) {
      throw error;
    }

    final user = AuthUser(
      uid: 'user-1',
      email: email,
      emailVerified: true,
    );
    _user = user;
    _authStateController.add(user);
    return user;
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) async {
    signUpCalls++;
    final error = signUpError;
    if (error != null) {
      throw error;
    }

    final user = AuthUser(
      uid: 'user-1',
      email: email,
      emailVerified: false,
    );
    _user = user;
    _authStateController.add(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    passwordResetCalls++;
    final error = passwordResetError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    verificationEmailCalls++;
    final error = verificationError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> reloadCurrentUser() async {
    reloadCalls++;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _user = null;
    _authStateController.add(null);
  }

  void setUser(AuthUser? user) {
    _user = user;
    _authStateController.add(user);
  }

  Future<void> dispose() => _authStateController.close();
}
