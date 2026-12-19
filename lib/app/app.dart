import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../design_system/lexi_theme.dart';
import 'app_keys.dart';
import 'router/app_router.dart';
import '../core/deeplink/share_deep_link_service.dart';
import '../core/network/polling_manager.dart';
import '../core/network/network_status_monitor.dart';
import '../core/notifications/firebase_push_service.dart';
import '../core/auth/auth_session_controller.dart';
import '../core/services/courier_location_tracker.dart';
import '../features/notifications/data/notifications_realtime_service.dart';
import '../core/security/app_lifecycle_observer.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/theme/theme_mode_controller.dart';
import '../l10n/app_localizations.dart';
import '../features/legal/data/legal_consent_service.dart';

class LexiMegaStoreApp extends ConsumerWidget {
  const LexiMegaStoreApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final legalConsent = ref.watch(legalConsentServiceProvider);
    final locale = ref.watch(appLocaleProvider);
    final dark = ref.watch(darkModeProvider);
    final icons = dark ? Brightness.light : Brightness.dark;
    ref.watch(pollingManagerBootstrapProvider);
    ref.watch(appLifecycleObserverProvider); // registers lifecycle observer
    ref.watch(shareDeepLinkBootstrapProvider);
    if (legalConsent.hasAcceptedCurrentVersion) {
      ref.watch(firebasePushBootstrapProvider);
      ref.watch(courierLocationTrackerProvider);
      ref.watch(notificationsRealtimeBootstrapProvider);
    }
    ref.listen<AuthSessionState>(
      authSessionControllerProvider.select((controller) => controller.state),
      (previous, next) {
        final becameAuthenticated =
            next.status == AuthSessionStatus.authenticated &&
            previous?.status != AuthSessionStatus.authenticated;
        if (!becameAuthenticated) {
          return;
        }
        if (!ref.read(legalConsentServiceProvider).hasAcceptedCurrentVersion) {
          return;
        }

        unawaited(
          ref.read(firebasePushServiceProvider).syncTokenRegistration(),
        );
      },
    );

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: LexiTheme.light,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      locale: locale,
      builder: (context, child) {
        if (child == null) {
          return const SizedBox.shrink();
        }

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: icons,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: icons,
            systemStatusBarContrastEnforced: false,
            systemNavigationBarContrastEnforced: false,
          ),
          child: ColoredBox(
            color: LexiTheme.light.scaffoldBackgroundColor,
            child: NetworkStatusSnackbarListener(child: child),
          ),
        );
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
