import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_nduthi/app/app.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_user.dart';
import 'package:flutter_nduthi/features/ride/ride_services.dart';

import 'features/auth/fake_auth_repository.dart';
import 'features/auth/fake_user_profile_repository.dart';
import 'features/ride/fakes.dart';

void main() {
  late FakeAuthRepository authRepository;
  late FakeUserProfileRepository profileRepository;
  late FakeRideRequestRepository rideRequestRepository;
  late RideServices rideServices;

  setUp(() {
    authRepository = FakeAuthRepository();
    profileRepository = FakeUserProfileRepository();
    rideRequestRepository = FakeRideRequestRepository();
    rideServices = RideServices(
      rideRequestRepository: rideRequestRepository,
    );
  });

  tearDown(() async {
    await authRepository.dispose();
    await rideRequestRepository.dispose();
  });

  testWidgets('shows the login screen at startup', (tester) async {
    await tester.pumpWidget(
      NduthiApp(
        authRepository: authRepository,
        profileRepository: profileRepository,
        rideServices: rideServices,
      ),
    );
    await tester.pump();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('blocks invalid login and shows field errors', (tester) async {
    await tester.pumpWidget(
      NduthiApp(
        authRepository: authRepository,
        profileRepository: profileRepository,
        rideServices: rideServices,
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(authRepository.signInCalls, 0);
  });

  testWidgets('requests password reset for a valid email', (tester) async {
    await tester.pumpWidget(
      NduthiApp(
        authRepository: authRepository,
        profileRepository: profileRepository,
        rideServices: rideServices,
      ),
    );
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Email',
      ),
      'amina@example.com',
    );
    await tester.tap(find.text('Forgot password?'));
    await tester.pump();

    expect(authRepository.passwordResetCalls, 1);
    expect(find.text('Password reset email sent.'), findsOneWidget);
  });

  testWidgets('blocks signup when passwords do not match', (tester) async {
    await tester.pumpWidget(
      NduthiApp(
        authRepository: authRepository,
        profileRepository: profileRepository,
        rideServices: rideServices,
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Create an account'));
    await tester.pump();

    await tester.enterText(find.widgetWithText(TextFormField, 'Full name'), 'Amina');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'amina@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secure-password',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm password'),
      'different-password',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '+254700000000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'National ID'),
      '12345678',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sacco'),
      'Test Sacco',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sacco registration number'),
      'SACCO-1',
    );

    final createAccountButton = find.widgetWithText(
      FilledButton,
      'Create account',
    );
    await tester.ensureVisible(createAccountButton);
    await tester.tap(createAccountButton);
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(authRepository.signUpCalls, 0);
    expect(profileRepository.saveCalls, 0);
  });

  testWidgets('routes an unverified user to email verification', (
    tester,
  ) async {
    authRepository.setUser(
      const AuthUser(
        uid: 'user-1',
        email: 'amina@example.com',
        emailVerified: false,
      ),
    );

    await tester.pumpWidget(
      NduthiApp(
        authRepository: authRepository,
        profileRepository: profileRepository,
        rideServices: rideServices,
      ),
    );
    await tester.pump();

    expect(find.text('Verify your email'), findsOneWidget);

    await tester.tap(find.text('Resend verification email'));
    await tester.pump();

    expect(authRepository.verificationEmailCalls, 1);
  });
}
