import 'package:flutter/widgets.dart';
import 'package:flutter_nduthi/app/app.dart';
import 'package:flutter_nduthi/core/services/firebase_service.dart';
import 'package:flutter_nduthi/core/services/monitoring_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.instance.initialize();
  await MonitoringService.instance.initialize();

  runApp(NduthiApp());
}
