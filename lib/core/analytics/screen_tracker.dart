import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';

/// Reports the visited screens to Google Analytics.
///
/// Only the route's name is sent, never its parameters, so order numbers,
/// phone numbers and search text stay out of the reports.
void trackScreens(GoRouter router) {
  String? last;
  router.routerDelegate.addListener(() {
    final matches = router.routerDelegate.currentConfiguration;
    if (matches.isEmpty || Firebase.apps.isEmpty) {
      return;
    }
    final route = matches.last.route;
    final screen = route.name ?? route.path;
    if (screen == last) {
      return;
    }
    last = screen;
    unawaited(
      FirebaseAnalytics.instance
          .logScreenView(screenName: screen)
          .catchError((Object _) {}),
    );
  });
}
