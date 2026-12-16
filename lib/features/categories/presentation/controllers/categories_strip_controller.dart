import '../../../../core/localization/content_language.dart';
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
  @override
  Future<CategoriesStripPayload> build() async {
    ref.watch(contentLanguageProvider);
    return _fetch(forceRefresh: false);
  }

  Future<CategoriesStripPayload> _fetch({required bool forceRefresh}) {
    final repository = ref.read(categoryRepositoryProvider);
    return repository.getCategoriesStrip(forceRefresh: forceRefresh);
  }

  /// Reload categories strip (pull-to-refresh).
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetch(forceRefresh: true));
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(
      () => _fetch(forceRefresh: forceRefresh),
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
