import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/logging/app_logger.dart';
import '../../data/repositories/home_sections_repository_impl.dart';
import '../../domain/entities/home_section_entity.dart';

final homeSectionsControllerProvider =
    AsyncNotifierProvider<HomeSectionsController, List<HomeSectionEntity>>(
      HomeSectionsController.new,
    );

class HomeSectionsController extends AsyncNotifier<List<HomeSectionEntity>> {
  static const Duration _minimumLoadingDuration = Duration(milliseconds: 280);
  bool _isSilentRefreshRunning = false;

  @override
  FutureOr<List<HomeSectionEntity>> build() async {
    final sections = await _fetchWithMinimumDelay(preferCache: true);

    // Home merchandising is time-sensitive because flash deals can start while
    // a customer still has an older cached home payload.
    unawaited(_refreshAfterCachedBuild());
    return sections;
  }

  Future<List<HomeSectionEntity>> _fetch({required bool preferCache}) {
    return ref
        .read(homeSectionsRepositoryProvider)
        .getSections(preferCache: preferCache);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _fetchWithMinimumDelay(preferCache: false),
    );
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    if (_isSilentRefreshRunning) {
      return;
    }

    _isSilentRefreshRunning = true;
    final hadValue = state.valueOrNull != null;
    try {
      final result = await AsyncValue.guard(() => _fetch(preferCache: !forceRefresh));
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

  Future<void> _refreshAfterCachedBuild() async {
    await Future<void>.delayed(Duration.zero);
    await refreshSilently();
  }

  Future<List<HomeSectionEntity>> _fetchWithMinimumDelay({
    required bool preferCache,
  }) async {
    final startedAt = DateTime.now();
    try {
      return await _fetch(preferCache: preferCache);
    } catch (error, stackTrace) {
      AppLogger.warn(
        'تعذر تحديث أقسام الصفحة الرئيسية',
        extra: {'error': error.toString()},
      );
      AppLogger.error('فشل تحميل أقسام الصفحة الرئيسية', error, stackTrace);
      rethrow;
    } finally {
      final elapsed = DateTime.now().difference(startedAt);
      final remaining = _minimumLoadingDuration - elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
    }
  }
}
