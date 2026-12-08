import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Lightweight dependency injection + rebuild-on-change for [AppState].
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  /// Subscribes the caller to changes.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Reads without subscribing (use in callbacks).
  static AppState read(BuildContext context) =>
      (context.getElementForInheritedWidgetOfExactType<AppScope>()!.widget as AppScope).notifier!;
}

extension AppStateContext on BuildContext {
  AppState get watchState => AppScope.of(this);
  AppState get readState => AppScope.read(this);
}
