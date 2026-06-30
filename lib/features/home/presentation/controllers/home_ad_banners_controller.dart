import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/home_sections_repository_impl.dart';
import '../../domain/entities/home_ad_banner_entity.dart';

final homeAdBannersControllerProvider =
    AsyncNotifierProvider<HomeAdBannersController, List<HomeAdBannerEntity>>(
      HomeAdBannersController.new,
    );

class HomeAdBannersController extends AsyncNotifier<List<HomeAdBannerEntity>> {
  static const Duration _minimumLoadingDuration = Duration(milliseconds: 450);

  @override
  FutureOr<List<HomeAdBannerEntity>> build() async {
    return _fetchWithMinimumDelay(preferCache: true);
  }

  Future<List<HomeAdBannerEntity>> _fetch({bool preferCache = true}) {
    return ref.read(homeSectionsRepositoryProvider).getAdBanners(preferCache: preferCache);
  }

  Future<List<HomeAdBannerEntity>> _fetchWithMinimumDelay({bool preferCache = true}) async {
    final startedAt = DateTime.now();
    try {
      return await _fetch(preferCache: preferCache);
    } finally {
      final elapsed = DateTime.now().difference(startedAt);
      final remaining = _minimumLoadingDuration - elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchWithMinimumDelay(preferCache: false));
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(
      () => _fetchWithMinimumDelay(preferCache: !forceRefresh),
    );
    final value = result.valueOrNull;
    if (value != null) {
      state = AsyncData(value);
      return;
    }
    if (previous == null) {
      state = result;
    }
  }
}
