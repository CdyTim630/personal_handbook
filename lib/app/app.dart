import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/app_services.dart';
import '../core/theme/app_theme.dart';
import '../features/onboarding/onboarding_page.dart';

class CityFragmentsApp extends StatefulWidget {
  const CityFragmentsApp({super.key});

  @override
  State<CityFragmentsApp> createState() => _CityFragmentsAppState();
}

class _CityFragmentsAppState extends State<CityFragmentsApp> {
  late final AppServices _services = AppServices.mock();

  @override
  Widget build(BuildContext context) {
    return AppServicesScope(
      services: _services,
      child: CupertinoApp(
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
      ),
    );
  }
}
