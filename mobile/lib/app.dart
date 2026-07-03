import 'package:flutter/material.dart';
import 'package:smartway/core/router/app_router.dart';
import 'package:smartway/core/theme/app_theme.dart';

class NaviSmartApp extends StatelessWidget {
  const NaviSmartApp({super.key});

  @override
  Widget build(final BuildContext context) => MaterialApp.router(
    title: 'NaviSmart',
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: ThemeMode.system,
    routerConfig: AppRouter.router,
  );
}
