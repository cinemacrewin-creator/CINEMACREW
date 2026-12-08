import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/repositories/mock/mock_repositories.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFFFFFFFF),
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // Swap these mock repositories for Firebase/REST implementations later —
  // nothing else in the app needs to change.
  final state = AppState(
    professionalRepo: MockProfessionalRepository(),
    categoryRepo: MockCategoryRepository(),
    authRepo: MockAuthRepository(),
    notificationRepo: MockNotificationRepository(),
    opportunityRepo: MockOpportunityRepository(),
    reelRepo: MockReelRepository(),
  )..load();

  runApp(CinemaCrewApp(state: state));
}
