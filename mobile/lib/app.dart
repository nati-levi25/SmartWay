import 'package:flutter/material.dart';
import 'package:smartway/core/router/app_router.dart';
import 'package:smartway/core/theme/app_theme.dart';

class SmartWayApp extends StatelessWidget {
  const SmartWayApp({super.key});

  @override
  Widget build(final BuildContext context) => MaterialApp.router(
    title: 'SmartWay',
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.system,
    routerConfig: AppRouter.router,
  );
}
