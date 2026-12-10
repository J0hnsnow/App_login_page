import 'package:firebase_core/firebase_core.dart';

abstract interface class AppService {
  Future<void> initialize();
}

class FirebaseService implements AppService {
  const FirebaseService._();

  static const instance = FirebaseService._();

  @override
  Future<void> initialize() => Firebase.initializeApp();
}
