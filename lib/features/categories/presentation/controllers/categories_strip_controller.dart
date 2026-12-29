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
    final ctx = ContentLanguage.capture();
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() => _fetch(forceRefresh: true));
    if (!ctx.isCurrent) return;
    state = result;
  }

  Future<void> refreshSilently({bool forceRefresh = false}) async {
    final ctx = ContentLanguage.capture();
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(
      () => _fetch(forceRefresh: forceRefresh),
    );
    if (!ctx.isCurrent) return;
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
