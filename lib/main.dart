import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'features/onboarding/onboarding_page.dart';

void main() {
  runApp(const CityFragmentsApp());
}

class CityFragmentsApp extends StatelessWidget {
  const CityFragmentsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      title: '城市碎片',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.cupertino(),
      home: const OnboardingPage(),
      localizationsDelegates: const [
        GlobalCupertinoLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh', 'TW'),
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
    );
  }
}
