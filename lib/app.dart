import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/clinic_scope.dart';
import 'data/clinic_services.dart';
import 'screens/shell.dart';
import 'theme/app_theme.dart';

class ElFekyClinicApp extends StatelessWidget {
  const ElFekyClinicApp({super.key, required this.services});

  final ClinicServices services;

  @override
  Widget build(BuildContext context) {
    return ClinicScope(
      services: services,
      child: MaterialApp(
        title: 'عيادة الفقى',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Arabic locale makes the whole app (and date/time pickers) RTL.
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const ClinicShell(),
      ),
    );
  }
}
