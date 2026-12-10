import 'package:flutter/material.dart';
import 'package:flutter_nduthi/features/auth/data/firebase_auth_repository.dart';
import 'package:flutter_nduthi/features/auth/data/firestore_user_profile_repository.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_repository.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile_repository.dart';
import 'package:flutter_nduthi/features/auth/presentation/auth_gate.dart';
import 'package:flutter_nduthi/features/ride/ride_services.dart';

class NduthiApp extends StatelessWidget {
  NduthiApp({
    super.key,
    AuthRepository? authRepository,
    UserProfileRepository? profileRepository,
    RideServices? rideServices,
  }) : authRepository = authRepository ?? FirebaseAuthRepository(),
       profileRepository =
           profileRepository ?? FirestoreUserProfileRepository(),
       rideServices = rideServices ?? RideServices();

  final AuthRepository authRepository;
  final UserProfileRepository profileRepository;
  final RideServices rideServices;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(
        authRepository: authRepository,
        profileRepository: profileRepository,
        rideServices: rideServices,
      ),
    );
  }
}
