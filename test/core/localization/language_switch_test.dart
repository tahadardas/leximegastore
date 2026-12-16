import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/cache/cache_store.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:lexi_mega_store/core/network/dio_client.dart';
import 'package:lexi_mega_store/features/home/data/repositories/home_sections_repository_impl.dart';
import 'package:lexi_mega_store/features/home/domain/entities/home_ad_banner_entity.dart';
import 'package:lexi_mega_store/features/home/domain/entities/home_section_entity.dart';
import 'package:lexi_mega_store/features/home/domain/repositories/home_sections_repository.dart';
import 'package:lexi_mega_store/features/home/presentation/controllers/home_ad_banners_controller.dart';
import 'package:lexi_mega_store/features/home/presentation/controllers/home_sections_controller.dart';
import 'package:lexi_mega_store/features/product/data/datasources/product_remote_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sections implements HomeSectionsRepository {
  int sections = 0;
  int banners = 0;

  @override
  Future<List<HomeSectionEntity>> getSections({bool preferCache = true}) async {
    sections++;
    return const <HomeSectionEntity>[];
  }

  @override
  Future<List<HomeAdBannerEntity>> getAdBanners({
    bool preferCache = true,
  }) async {
    banners++;
    return const <HomeAdBannerEntity>[];
  }
}

/// Answers a product in whatever language is selected when it is asked.
class _Client implements DioClient {
  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    final name = AppLocaleController.current.languageCode;
    return Response<dynamic>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{
        'success': true,
        'data': <String, dynamic>{'id': 7, 'name': name, 'price': 1},
      },
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoDisk implements CacheStore {
  @override
  Future<CachedJsonEntry?> readJson(String key) async => null;

  @override
  Future<void> saveJson(String key, dynamic data, DateTime savedAt) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));
  tearDown(() => AppLocaleController.current = const Locale('ar'));

  test('home sections and banners reload when the language changes', () async {
    final repository = _Sections();
    final container = ProviderContainer(
      overrides: [homeSectionsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(homeSectionsControllerProvider, (_, _) {});
    container.listen(homeAdBannersControllerProvider, (_, _) {});
    await container.read(homeSectionsControllerProvider.future);
    await container.read(homeAdBannersControllerProvider.future);

    await container.read(appLocaleProvider.notifier).setLanguageCode('en');
    await container.read(homeSectionsControllerProvider.future);
    await container.read(homeAdBannersControllerProvider.future);

    expect(repository.sections, 2);
    expect(repository.banners, 2);
  });

  test(
    'a cached Arabic product is not served after choosing English',
    () async {
      final source = ProductRemoteDatasource(
        client: _Client(),
        cacheStore: _NoDisk(),
      );

      AppLocaleController.current = const Locale('ar');
      expect((await source.getProductById('7')).name, 'ar');

      AppLocaleController.current = const Locale('en');
      expect((await source.getProductById('7')).name, 'en');
    },
  );
}
