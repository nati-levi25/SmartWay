import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartway/app.dart';
import 'package:smartway/core/di/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await configureDependencies();

  runApp(const NaviSmartApp());
}
