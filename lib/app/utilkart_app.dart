import 'package:material_ui/material_ui.dart';

import 'app_router.dart';
import 'app_theme.dart';

class UtilKartApp extends StatelessWidget {
  const UtilKartApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'UtilKart',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: appRouter,
      );
}
