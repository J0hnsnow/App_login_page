import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_nduthi/app/app.dart';
import 'package:flutter_nduthi/features/ride/ride_services.dart';
import 'package:integration_test/integration_test.dart';

import '../test/features/auth/fake_auth_repository.dart';
import '../test/features/auth/fake_user_profile_repository.dart';
import '../test/features/ride/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app opens on a usable login screen', (tester) async {
    final authRepository = FakeAuthRepository();
    final profileRepository = FakeUserProfileRepository();
    final rideRequestRepository = FakeRideRequestRepository();
    addTearDown(() async {
      await authRepository.dispose();
      await rideRequestRepository.dispose();
    });

    await tester.pumpWidget(
      NduthiApp(
        authRepository: authRepository,
        profileRepository: profileRepository,
        rideServices: RideServices(
          rideRequestRepository: rideRequestRepository,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });
}
