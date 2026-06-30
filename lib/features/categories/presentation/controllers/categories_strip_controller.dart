import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/categories_strip_payload.dart';
import 'categories_controller.dart';

final categoriesStripControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      CategoriesStripController,
      CategoriesStripPayload
    >(CategoriesStripController.new);

class CategoriesStripController
    extends AutoDisposeAsyncNotifier<CategoriesStripPayload> {
  static const Duration _minimumLoadingDuration = Duration(milliseconds: 250);

  @override
  Future<CategoriesStripPayload> build() async {
    return _fetchWithMinimumDelay(forceRefresh: false);
  }

  Future<CategoriesStripPayload> _fetch({required bool forceRefresh}) {
    final repository = ref.read(categoryRepositoryProvider);
    return repository.getCategoriesStrip(forceRefresh: forceRefresh);
  }

  /// Reload categories strip (pull-to-refresh).
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _fetchWithMinimumDelay(forceRefresh: true),
    );
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(
      () => _fetchWithMinimumDelay(forceRefresh: forceRefresh),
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

  Future<CategoriesStripPayload> _fetchWithMinimumDelay({
    required bool forceRefresh,
  }) async {
    final startedAt = DateTime.now();
    try {
      return await _fetch(forceRefresh: forceRefresh);
    } finally {
      final elapsed = DateTime.now().difference(startedAt);
      final remaining = _minimumLoadingDuration - elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
    }
  }
}
