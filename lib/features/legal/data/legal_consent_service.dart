import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LegalConsentState {
  final bool isLoaded;
  final bool hasAcceptedCurrentVersion;
  final String version;
  final DateTime? acceptedAt;

  const LegalConsentState({
    required this.isLoaded,
    required this.hasAcceptedCurrentVersion,
    required this.version,
    this.acceptedAt,
  });

  const LegalConsentState.loading()
    : this(
        isLoaded: false,
        hasAcceptedCurrentVersion: false,
        version: LegalConsentService.currentVersion,
      );
}

class LegalConsentService extends ChangeNotifier {
  static const currentVersion = '1.0.0';
  static const acceptedKey = 'legal_consent_v1_accepted';
  static const acceptedAtKey = 'legal_consent_v1_accepted_at';
  static const versionKey = 'legal_consent_version';

  LegalConsentState _state = const LegalConsentState.loading();

  LegalConsentState get state => _state;

  bool get isLoaded => _state.isLoaded;

  bool get hasAcceptedCurrentVersion => _state.hasAcceptedCurrentVersion;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final accepted = prefs.getBool(acceptedKey) ?? false;
    final version = (prefs.getString(versionKey) ?? '').trim();
    final acceptedAtRaw = (prefs.getString(acceptedAtKey) ?? '').trim();
    final acceptedAt = acceptedAtRaw.isEmpty
        ? null
        : DateTime.tryParse(acceptedAtRaw);

    _state = LegalConsentState(
      isLoaded: true,
      hasAcceptedCurrentVersion:
          accepted && version == LegalConsentService.currentVersion,
      version: version.isEmpty ? LegalConsentService.currentVersion : version,
      acceptedAt: acceptedAt,
    );
    notifyListeners();
  }

  Future<void> acceptCurrentVersion() async {
    final now = DateTime.now().toUtc();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(acceptedKey, true);
    await prefs.setString(versionKey, LegalConsentService.currentVersion);
    await prefs.setString(acceptedAtKey, now.toIso8601String());

    _state = LegalConsentState(
      isLoaded: true,
      hasAcceptedCurrentVersion: true,
      version: LegalConsentService.currentVersion,
      acceptedAt: now,
    );
    notifyListeners();
  }
}

final legalConsentServiceProvider = ChangeNotifierProvider<LegalConsentService>(
  (ref) {
    final service = LegalConsentService();
    unawaited(service.load());
    return service;
  },
);



