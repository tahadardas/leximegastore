import '../../../../core/localization/content_language.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/home_sections_repository_impl.dart';
import '../../domain/entities/home_section_entity.dart';

final homeSectionsControllerProvider =
    AsyncNotifierProvider<HomeSectionsController, List<HomeSectionEntity>>(
      HomeSectionsController.new,
    );

class HomeSectionsController extends AsyncNotifier<List<HomeSectionEntity>> {
  bool _isSilentRefreshRunning = false;

  @override
  FutureOr<List<HomeSectionEntity>> build() async {
    ref.watch(contentLanguageProvider);
    return _fetch(preferCache: true);
  }

  Future<List<HomeSectionEntity>> _fetch({required bool preferCache}) {
    return ref
        .read(homeSectionsRepositoryProvider)
        .getSections(preferCache: preferCache);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(preferCache: false));
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    if (_isSilentRefreshRunning) {
      return;
    }

    _isSilentRefreshRunning = true;
    final hadValue = state.valueOrNull != null;
    try {
      final result = await AsyncValue.guard(
        () => _fetch(preferCache: !forceRefresh),
      );
      final value = result.valueOrNull;
      if (value != null) {
        state = AsyncData(value);
        return;
      }

      if (!hadValue) {
        state = result;
      }
    } finally {
      _isSilentRefreshRunning = false;
    }
  }
}
