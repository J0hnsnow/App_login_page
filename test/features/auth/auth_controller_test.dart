import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_exception.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile.dart';
import 'package:flutter_nduthi/features/auth/presentation/auth_controller.dart';

import 'fake_auth_repository.dart';
import 'fake_user_profile_repository.dart';

void main() {
  late FakeAuthRepository authRepository;
  late FakeUserProfileRepository profileRepository;
  late AuthController controller;

  setUp(() {
    authRepository = FakeAuthRepository();
    profileRepository = FakeUserProfileRepository();
    controller = AuthController(
      authRepository: authRepository,
      profileRepository: profileRepository,
    );
  });

  tearDown(() async {
    controller.dispose();
    await authRepository.dispose();
  });

  test('signs up, saves the profile, and sends verification', () async {
    const profile = UserProfile(
      name: 'Amina',
      phone: '+254700000000',
      nationalId: '12345678',
      saccoName: 'Test Sacco',
      saccoRegistrationNumber: 'SACCO-1',
    );

    final success = await controller.signUp(
      email: 'amina@example.com',
      password: 'secure-password',
      profile: profile,
    );

    expect(success, isTrue);
    expect(authRepository.signUpCalls, 1);
    expect(profileRepository.saveCalls, 1);
    expect(profileRepository.savedUid, 'user-1');
    expect(profileRepository.savedProfile, same(profile));
    expect(authRepository.verificationEmailCalls, 1);
    expect(controller.errorMessage, isNull);
  });

  test('shows a Firebase auth error without saving a profile', () async {
    authRepository.signInError = const AuthException(
      'The email or password is incorrect.',
    );

    final success = await controller.signIn(
      email: 'amina@example.com',
      password: 'wrong-password',
    );

    expect(success, isFalse);
    expect(authRepository.signInCalls, 1);
    expect(profileRepository.saveCalls, 0);
    expect(
      controller.errorMessage,
      'The email or password is incorrect.',
    );
  });

  test('reports a profile failure after account creation', () async {
    profileRepository.saveError = const AuthException(
      'Your account was created, but the profile could not be saved.',
    );

    final success = await controller.signUp(
      email: 'amina@example.com',
      password: 'secure-password',
      profile: const UserProfile(
        name: 'Amina',
        phone: '+254700000000',
        nationalId: '12345678',
        saccoName: 'Test Sacco',
        saccoRegistrationNumber: 'SACCO-1',
      ),
    );

    expect(success, isFalse);
    expect(authRepository.signUpCalls, 1);
    expect(profileRepository.saveCalls, 1);
    expect(authRepository.verificationEmailCalls, 0);
    expect(controller.errorMessage, contains('profile could not be saved'));
  });
}
