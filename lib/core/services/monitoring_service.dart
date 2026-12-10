import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

abstract interface class Monitoring {
  Future<void> initialize();

  Future<void> recordError(Object error, StackTrace stackTrace);
}

class MonitoringService implements Monitoring {
  const MonitoringService._();

  static const instance = MonitoringService._();

  @override
  Future<void> initialize() async {
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(kReleaseMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stackTrace) {
      crashlytics.recordError(error, stackTrace, fatal: true);
      return true;
    };
    await FirebaseAnalytics.instance.logAppOpen();
  }

  @override
  Future<void> recordError(Object error, StackTrace stackTrace) {
    return FirebaseCrashlytics.instance.recordError(error, stackTrace);
  }
}
