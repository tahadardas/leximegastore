import '../../../../core/localization/content_language.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/home_sections_repository_impl.dart';
import '../../domain/entities/home_ad_banner_entity.dart';

final homeAdBannersControllerProvider =
    AsyncNotifierProvider<HomeAdBannersController, List<HomeAdBannerEntity>>(
      HomeAdBannersController.new,
    );

class HomeAdBannersController extends AsyncNotifier<List<HomeAdBannerEntity>> {
  @override
  FutureOr<List<HomeAdBannerEntity>> build() async {
    ref.watch(contentLanguageProvider);
    return _fetch(preferCache: true);
  }

  Future<List<HomeAdBannerEntity>> _fetch({bool preferCache = true}) {
    return ref
        .read(homeSectionsRepositoryProvider)
        .getAdBanners(preferCache: preferCache);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(preferCache: false));
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(
      () => _fetch(preferCache: !forceRefresh),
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
