import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/repositories/mock/mock_repositories.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Android locks portrait in AndroidManifest.xml.
  if (defaultTargetPlatform != TargetPlatform.android) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFFFBF6EC),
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
    reviewRepo: MockReviewRepository(),
  )..load();

  runApp(CinemaCrewApp(state: state));
}
