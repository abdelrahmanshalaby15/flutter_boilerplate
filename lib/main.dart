import 'package:flutter/widgets.dart';
import 'package:flutter_boilerplate/app.dart';
import 'package:flutter_boilerplate/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const App());
}
