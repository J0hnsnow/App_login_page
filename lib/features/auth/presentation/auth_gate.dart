import 'package:flutter/material.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_repository.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_user.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile_repository.dart';
import 'package:flutter_nduthi/features/auth/presentation/auth_page.dart';
import 'package:flutter_nduthi/features/auth/presentation/email_verification_page.dart';
import 'package:flutter_nduthi/features/ride/presentation/ride_request_page.dart';
import 'package:flutter_nduthi/features/ride/ride_services.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.authRepository,
    required this.profileRepository,
    required this.rideServices,
  });

  final AuthRepository authRepository;
  final UserProfileRepository profileRepository;
  final RideServices rideServices;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  AuthUser? _refreshedUser;
  String? _refreshedUserUid;

  Future<void> _refreshUser() async {
    final user = await widget.authRepository.currentUser();
    if (!mounted) {
      return;
    }
    setState(() {
      _refreshedUser = user;
      _refreshedUserUid = user?.uid;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthUser?>(
      stream: widget.authRepository.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final streamUser = snapshot.data;
        final user =
            streamUser?.uid == _refreshedUserUid
                ? _refreshedUser
                : streamUser;
        if (user == null) {
          return AuthPage(
            authRepository: widget.authRepository,
            profileRepository: widget.profileRepository,
          );
        }

        if (!user.emailVerified) {
          return EmailVerificationPage(
            authRepository: widget.authRepository,
            onVerified: _refreshUser,
          );
        }

        return RideRequestPage(services: widget.rideServices);
      },
    );
  }
}
