import '../../../../core/localization/content_language.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_store.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/category_remote_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/get_categories.dart';

// ?"??"? Datasource ?"??"?
final categoryRemoteDatasourceProvider = Provider<CategoryRemoteDatasource>((
  ref,
) {
  return CategoryRemoteDatasource(
    client: ref.watch(dioClientProvider),
    cacheStore: ref.watch(cacheStoreProvider),
  );
});

// ?"??"? Repository ?"??"?
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  ref.watch(contentLanguageProvider);
  return CategoryRepositoryImpl(
    datasource: ref.watch(categoryRemoteDatasourceProvider),
  );
});

// ?"??"? Use cases ?"??"?
final getCategoriesUseCaseProvider = Provider<GetCategories>((ref) {
  return GetCategories(repository: ref.watch(categoryRepositoryProvider));
});

// ?"??"? Controller ?"??"?

/// Controller for the categories list with loading/error states.
///
/// Usage in widgets:
/// ```dart
/// final categoriesAsync = ref.watch(categoriesControllerProvider);
/// categoriesAsync.when(
///   data: (categories) => ...,
///   loading: () => ...,
///   error: (e, st) => ...,
/// );
/// ```
final categoriesControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      CategoriesController,
      List<CategoryEntity>
    >(CategoriesController.new);

class CategoriesController
    extends AutoDisposeAsyncNotifier<List<CategoryEntity>> {
  int _generation = 0;

  @override
  Future<List<CategoryEntity>> build() async {
    // Reload automatically when the content language changes, and make any
    // refresh still running for the previous language unable to publish.
    ref.watch(contentLanguageProvider);
    _generation++;
    return _fetch(preferCache: true);
  }

  Future<List<CategoryEntity>> _fetch({required bool preferCache}) {
    final getCategories = ref.read(getCategoriesUseCaseProvider);
    return getCategories(preferCache: preferCache);
  }

  /// Reload categories (pull-to-refresh).
  Future<void> refresh() async {
    final generation = _generation;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => _fetch(preferCache: false));
    if (generation != _generation) return;
    state = result;
  }

  Future<void> refreshSilently() async {
    final generation = _generation;
    final previous = state.valueOrNull;
    final result = await AsyncValue.guard(() => _fetch(preferCache: false));
    if (generation != _generation) return;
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
