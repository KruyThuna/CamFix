import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'main.dart' show CamFixTechApp;
import 'services/profile_image.dart';

/// Starts the technician screens with local sample activity, without sign-in.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  await ProfileImage.instance.load();
  runApp(const CamFixTechApp(previewMode: true));
}
