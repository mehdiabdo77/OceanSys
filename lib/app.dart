import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/config/app_theme.dart';
import 'package:ocean_sys/view/splash_screen.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';

/// پوستهٔ اصلی برنامه؛ تم، زبان فارسی و صفحهٔ شروع را تنظیم می‌کند.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        // Standard Flutter Material widgets used by third-party packages.
        // ignore: deprecated_member_use
        flutter_localizations.GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: appScaffoldMessengerKey,
      theme: AppTheme.light,
      home: const SplashScreen(),
    );
  }
}
