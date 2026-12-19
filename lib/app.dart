import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

class CinemaCrewApp extends StatelessWidget {
  const CinemaCrewApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
        state: state,
        child: MaterialApp(
          title: 'CinemaCinema',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.light(),
          themeMode: ThemeMode.light,
          home: const SplashScreen(),
          builder: (context, child) {
            // Keep the cinematic type scale intact while still honouring
            // accessibility text scaling within a sensible range.
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.2)),
              child: child!,
            );
          },
        ),
      );
}
