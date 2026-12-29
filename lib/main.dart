import 'package:kinline/app/firebase_setup.dart';
import 'package:kinline/app/kinline_app.dart';
import 'package:kinline/core/theme/theme_preference.dart';
import 'package:kinline/features/intro/data/intro_preference.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (services, theme, intro) = await (
    setUpFirebase(),
    ThemePreference.load(),
    IntroPreference.load(),
  ).wait;
  runApp(KinlineApp(services: services, theme: theme, intro: intro));
}
