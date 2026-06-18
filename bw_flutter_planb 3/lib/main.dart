import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/di/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
  ));
  runApp(buildProviderTree(const BusinessWorldApp()));
}

class BusinessWorldApp extends StatefulWidget {
  const BusinessWorldApp({super.key});
  @override
  State<BusinessWorldApp> createState() => _BusinessWorldAppState();
}

class _BusinessWorldAppState extends State<BusinessWorldApp> {
  late final router = buildRouter(context);

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp.router(
      title: 'Business World',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: AppTheme.day,
      darkTheme: AppTheme.night,
      routerConfig: router,
    );
  }
}
