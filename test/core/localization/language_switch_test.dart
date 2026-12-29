import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lexi_mega_store/core/cache/cache_policy.dart';
import 'package:lexi_mega_store/core/cache/cache_store.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:lexi_mega_store/core/localization/content_language.dart';
import 'package:lexi_mega_store/core/network/dio_client.dart';
import 'package:lexi_mega_store/core/network/network_guard.dart';
import 'package:lexi_mega_store/core/network/request_queue.dart';
import 'package:lexi_mega_store/core/network/retry_policy.dart';
import 'package:lexi_mega_store/core/network/token_manager.dart';
import 'package:lexi_mega_store/core/storage/secure_store.dart';
import 'package:lexi_mega_store/features/product/data/datasources/product_remote_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A request the controlled transport has received.
class _Seen {
  _Seen(this.options);
  final RequestOptions options;
  String? get lang => options.uri.queryParameters['lang'];
  String get path => options.uri.path;
  Map<String, String> get query => options.uri.queryParameters;
}

/// Real Dio transport boundary. Every request is recorded, and the test
/// decides when and how each one answers, so races are deterministic.
class _Transport implements HttpClientAdapter {
  final List<_Seen> seen = <_Seen>[];
  final Map<String, Completer<void>> gates = <String, Completer<void>>{};
  Future<ResponseBody> Function(RequestOptions options)? handler;

  /// Holds back the answer to requests whose key (`<path>?lang=<x>`) matches.
  Completer<void> hold(String key) =>
      gates.putIfAbsent(key, () => Completer<void>());

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(_Seen(options));
    final key =
        '${options.uri.path}?lang=${options.uri.queryParameters['lang']}';
    final gate = gates[key];
    if (gate != null) {
      await gate.future;
    }
    return handler!(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

/// Product in the language that was *asked for*, as WordPress answers.
ResponseBody _product(RequestOptions o, {int id = 7}) {
  final lang = o.uri.queryParameters['lang'];
  return _json(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': id,
      'name': lang == 'en' ? 'Case EN' : 'حافظة AR',
      'price': 1,
      'content_locale': lang,
    },
  });
}

class _FakeStore implements SecureStore {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeTokens implements TokenManager {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

DioClient _client(_Transport transport) {
  final client = DioClient(
    secureStore: _FakeStore(),
    tokenManager: _FakeTokens(),
    networkGuard: NetworkGuard.instance,
    requestQueue: RequestQueue(),
    retryPolicy: const RetryPolicy(maxAttempts: 0),
  );
  client.dio.interceptors.clear();
  client.dio.options.baseUrl = 'https://shop.test';
  client.dio.httpClientAdapter = transport;
  return client;
}

/// Switch the app language the way the app does.
Future<void> _switchTo(ProviderContainer container, String code) =>
    container.read(appLocaleProvider.notifier).setLanguageCode(code);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late _Transport transport;
  late ProviderContainer container;
  late ProductRemoteDatasource source;
  final store = CacheStore.instance;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lexi_cache_test');
    Hive.init(dir.path);
    await store.resetForTest();
    ProductRemoteDatasource.clearMemoryForTest();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppLocaleController.current = const Locale('ar');
    transport = _Transport()..handler = (o) async => _product(o);
    container = ProviderContainer();
    source = ProductRemoteDatasource(
      client: _client(transport),
      cacheStore: store,
    );
  });

  tearDown(() async {
    container.dispose();
    await store.resetForTest();
    await Hive.close();
    AppLocaleController.current = const Locale('ar');
    await dir.delete(recursive: true);
  });

  String key(String lang) =>
      CachePolicy.key(CacheKey.productDetails, language: lang, suffix: 'id_7');

  test('1. Arabic cache filled before switching to English', () async {
    expect((await source.getProductById('7')).name, 'حافظة AR');
    expect(transport.seen.single.lang, 'ar');

    await _switchTo(container, 'en');
    expect((await source.getProductById('7')).name, 'Case EN');

    expect(transport.seen.last.lang, 'en');
    final ar = await store.readJson(key('ar'));
    final en = await store.readJson(key('en'));
    expect((ar!.data['payload'] as Map)['data']['name'], 'حافظة AR');
    expect((en!.data['payload'] as Map)['data']['name'], 'Case EN');
    expect(en.locale, 'en');
  });

  test('2. English cache filled before switching to Arabic', () async {
    await _switchTo(container, 'en');
    expect((await source.getProductById('7')).name, 'Case EN');

    await _switchTo(container, 'ar');
    expect((await source.getProductById('7')).name, 'حافظة AR');
    expect(transport.seen.last.lang, 'ar');
    expect((await store.readJson(key('en')))!.locale, 'en');
    expect((await store.readJson(key('ar')))!.locale, 'ar');
  });

  test(
    '3. a contaminated legacy cache is quarantined, other data kept',
    () async {
      // Entries written by the old layout, one of them poisoned: Arabic text
      // under the English suffix.
      final box = await Hive.openBox<dynamic>('lexi_cache_box_v1');
      Map<String, dynamic> entry(String name) => <String, dynamic>{
        'data': <String, dynamic>{
          'payload': <String, dynamic>{
            'data': <String, dynamic>{'id': 7, 'name': name, 'price': 1},
          },
        },
        'saved_at': DateTime.now().toIso8601String(),
      };
      await box.put('productDetails:id_7@en2', entry('حافظة AR'));
      await box.put('productDetails:id_7', entry('حافظة AR'));
      await box.put('homeProducts', entry('x'));
      await box.put('unrelated_setting', 'keep me');
      await box.close();

      await store.resetForTest();
      await store.init();

      expect(await store.readJson('productDetails:id_7@en2'), isNull);
      expect(await store.readJson('productDetails:id_7'), isNull);
      expect(await store.readJson('homeProducts'), isNull);

      final reopened = await Hive.openBox<dynamic>('lexi_cache_box_v1');
      expect(reopened.get('unrelated_setting'), 'keep me');

      // The poisoned entry is not served as English: English is fetched.
      await _switchTo(container, 'en');
      expect((await source.getProductById('7')).name, 'Case EN');
      expect(transport.seen.single.lang, 'en');
    },
  );

  test(
    '3b. an entry whose stored locale disagrees with its key is rejected',
    () async {
      await store.saveJsonWithMeta(
        key('en'),
        <String, dynamic>{
          'payload': <String, dynamic>{
            'data': <String, dynamic>{'id': 7, 'name': 'حافظة AR', 'price': 1},
          },
        },
        savedAt: DateTime.now(),
        locale: 'ar',
      );
      expect(await store.readJson(key('en')), isNull);
    },
  );

  test('4. language changes while the Arabic response is pending', () async {
    final gate = transport.hold('/wp-json/lexi/v1/products/7?lang=ar');
    final pendingArabic = source
        .getProductById('7')
        .then<String>((m) => m.name, onError: (_) => 'dropped');
    await Future<void>.delayed(Duration.zero);

    await _switchTo(container, 'en');
    final english = await source.getProductById('7');
    expect(english.name, 'Case EN');

    gate.complete();
    // The late Arabic answer is dropped; it is never published or cached.
    expect(await pendingArabic, 'dropped');
    expect(await store.readJson(key('ar')), isNull);
    final en = await store.readJson(key('en'));
    expect((en!.data['payload'] as Map)['data']['name'], 'Case EN');
  });

  test('5. language changes while the cache write is pending', () async {
    final gated = _GatedStore(store);
    final gatedSource = ProductRemoteDatasource(
      client: _client(transport),
      cacheStore: gated,
    );

    final arabic = gatedSource.getProductById('7');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(gated.writing, isNotNull, reason: 'the write is in flight');

    await _switchTo(container, 'en');
    final english = await gatedSource.getProductById('7');
    gated.release();
    expect((await arabic).name, 'حافظة AR');
    expect(english.name, 'Case EN');

    // Each result landed under the language it was requested in.
    expect(
      ((await store.readJson(key('ar')))!.data['payload']
          as Map)['data']['name'],
      'حافظة AR',
    );
    expect(
      ((await store.readJson(key('en')))!.data['payload']
          as Map)['data']['name'],
      'Case EN',
    );
  });

  test('6. rapid ar -> en -> ar: the first generation never wins', () async {
    final arGate = transport.hold('/wp-json/lexi/v1/products/7?lang=ar');
    final first = source.getProductById('7', preferCache: false);
    await Future<void>.delayed(Duration.zero);

    await _switchTo(container, 'en');
    await _switchTo(container, 'ar');
    // Same language as the first request, newer generation. Its own
    // in-flight key is shared, so it joins the first request; both must
    // agree on Arabic, never on a stale generation's data for English.
    final third = ContentLanguage.capture();
    expect(third.languageCode, 'ar');

    arGate.complete();
    final results = await Future.wait<Object?>(<Future<Object?>>[
      first.then<Object?>((m) => m.name).catchError((_) => 'dropped'),
      source
          .getProductById('7', preferCache: false)
          .then<Object?>((m) => m.name)
          .catchError((_) => 'dropped'),
    ]);

    expect(results, everyElement(anyOf('حافظة AR', 'dropped')));
    expect(await store.readJson(key('en')), isNull);
    final ar = await store.readJson(key('ar'));
    expect(ar == null || ar.locale == 'ar', isTrue);
  });

  test(
    '7. startup with a stored English preference asks English first',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'app_locale_v1': 'en',
      });
      AppLocaleController.current = const Locale('ar');
      await AppLocaleController.restoreBeforeStartup();
      expect(AppLocaleController.current.languageCode, 'en');

      expect((await source.getProductById('7')).name, 'Case EN');
      expect(transport.seen.map((r) => r.lang), everyElement('en'));
      expect(transport.seen, hasLength(1), reason: 'no Arabic request first');
    },
  );

  test('8. English details load from the English cache, not Arabic', () async {
    await store.saveJsonWithMeta(
      key('en'),
      <String, dynamic>{
        'payload': <String, dynamic>{
          'data': <String, dynamic>{'id': 7, 'name': 'Cached EN', 'price': 1},
        },
      },
      savedAt: DateTime.now(),
      locale: 'en',
    );
    await store.saveJsonWithMeta(
      key('ar'),
      <String, dynamic>{
        'payload': <String, dynamic>{
          'data': <String, dynamic>{'id': 7, 'name': 'مخزن', 'price': 1},
        },
      },
      savedAt: DateTime.now(),
      locale: 'ar',
    );
    await _switchTo(container, 'en');

    expect((await source.getProductById('7')).name, 'Cached EN');
  });

  test(
    '9. the background refresh stores fresh content for its language',
    () async {
      await store.saveJsonWithMeta(
        key('en'),
        <String, dynamic>{
          'payload': <String, dynamic>{
            'data': <String, dynamic>{'id': 7, 'name': 'Old EN', 'price': 1},
          },
        },
        savedAt: DateTime.now(),
        locale: 'en',
      );
      await _switchTo(container, 'en');

      expect((await source.getProductById('7')).name, 'Old EN');
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(transport.seen.single.lang, 'en');
      final fresh = await store.readJson(key('en'));
      expect((fresh!.data['payload'] as Map)['data']['name'], 'Case EN');
      // A second read now serves the refreshed copy from memory/disk.
      expect((await source.getProductById('7')).name, 'Case EN');
    },
  );

  test('13. an untranslated English field keeps its Arabic fallback', () async {
    transport.handler = (o) async => _json(<String, dynamic>{
      'success': true,
      'data': <String, dynamic>{
        'id': 7,
        'name': 'حافظة بلا ترجمة',
        'price': 1,
        'content_locale': 'en',
      },
    });
    await _switchTo(container, 'en');

    expect((await source.getProductById('7')).name, 'حافظة بلا ترجمة');
    final en = await store.readJson(key('en'));
    expect(en, isNotNull, reason: 'the provider said this is English');
    expect(en!.locale, 'en');
  });

  test('14. lang survives the rest_route fallback', () async {
    transport.handler = (o) async {
      // The primary rest_route request fails; the raw wp-json one answers.
      if (o.uri.queryParameters.containsKey('rest_route')) {
        return _json(<String, dynamic>{'message': 'nope'}, status: 404);
      }
      return _product(o);
    };
    await _switchTo(container, 'en');
    final client = _client(transport);
    transport.handler = (o) async {
      // The primary rest_route request fails; the raw wp-json one answers.
      if (o.uri.queryParameters.containsKey('rest_route')) {
        return _json(<String, dynamic>{'message': 'nope'}, status: 404);
      }
      return _product(o);
    };
    await client.get('/wp-json/lexi/v1/products/7');

    expect(
      transport.seen.length,
      greaterThanOrEqualTo(2),
      reason: transport.seen.map((r) => r.options.uri.toString()).join(' | '),
    );
    for (final request in transport.seen) {
      expect(request.lang, 'en', reason: request.options.uri.toString());
    }
    expect(
      transport.seen.any((r) => r.query.containsKey('rest_route')) &&
          transport.seen.any((r) => r.path.startsWith('/wp-json')),
      isTrue,
      reason: 'both routes were attempted',
    );

    transport.seen.clear();
    await _switchTo(container, 'ar');
    await client.get('/wp-json/lexi/v1/products/7');
    for (final request in transport.seen) {
      expect(request.lang, 'ar');
    }
  });

  test('14b. checkout and payment requests get no lang', () async {
    final client = _client(transport);
    await _switchTo(container, 'en');
    transport.handler = (o) async => _json(<String, dynamic>{'ok': true});
    await client.get('/wp-json/lexi/v1/orders/5');
    await client.get('/wp-json/lexi/v1/payments/shamcash/status');
    expect(transport.seen.map((r) => r.lang), everyElement(isNull));
  });

  test('15. the generic Store API cannot poison the English cache', () async {
    transport.handler = (o) async {
      if (o.uri.path.contains('/wc/store/v1/')) {
        return _json(<String, dynamic>{
          'id': 7,
          'name': 'حافظة عامة',
          'prices': {'price': '1'},
        });
      }
      return _json(<String, dynamic>{'message': 'gone'}, status: 404);
    };
    await _switchTo(container, 'en');

    await source.getProductById('7').catchError((_) => throw 'unreachable');
    expect(await store.readJson(key('en')), isNull);
    expect(await store.readJson(key('ar')), isNull);
  });

  test('16-20. a language switch leaves cart, wishlist, auth, pending '
      'payments and theme untouched', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'cart_v1': '{"items":[1]}',
      'wishlist_v1': '[7]',
      'pending_payments_v1': '[{"id":"p1"}]',
      'guest_verify_token': 'tok',
      'theme_mode': 'dark',
    });
    final box = await Hive.openBox<dynamic>('auth_box');
    await box.put('session', 'abc');

    await _switchTo(container, 'en');
    await source.getProductById('7');
    await _switchTo(container, 'ar');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('cart_v1'), '{"items":[1]}');
    expect(prefs.getString('wishlist_v1'), '[7]');
    expect(prefs.getString('pending_payments_v1'), '[{"id":"p1"}]');
    expect(prefs.getString('guest_verify_token'), 'tok');
    expect(prefs.getString('theme_mode'), 'dark');
    expect(prefs.getString('app_locale_v1'), 'ar');
    expect(box.get('session'), 'abc');
    // No manual cache clearing was needed to get the right language.
    expect((await source.getProductById('7')).name, 'حافظة AR');
  });
}

/// Delegates to the real store but holds back the first content write.
class _GatedStore implements CacheStore {
  _GatedStore(this._inner);
  final CacheStore _inner;
  Completer<void>? writing;
  bool _held = false;

  void release() => writing?.complete();

  @override
  Future<void> saveJsonWithMeta(
    String key,
    Map<String, dynamic> data, {
    required DateTime savedAt,
    String version = '',
    DateTime? serverTime,
    int? ttlSeconds,
    String source = 'server',
    String? locale,
  }) async {
    if (!_held) {
      _held = true;
      writing = Completer<void>();
      await writing!.future;
    }
    await _inner.saveJsonWithMeta(
      key,
      data,
      savedAt: savedAt,
      version: version,
      serverTime: serverTime,
      ttlSeconds: ttlSeconds,
      source: source,
      locale: locale,
    );
  }

  @override
  Future<void> init() => _inner.init();

  @override
  Future<CachedJsonEntry?> readJson(String key) => _inner.readJson(key);

  @override
  Future<CachedJsonEntry?> readJsonWithMeta(String key) =>
      _inner.readJsonWithMeta(key);

  @override
  Future<void> saveJson(String key, Map<String, dynamic> data, DateTime at) =>
      _inner.saveJson(key, data, at);

  @override
  Future<void> delete(String key) => _inner.delete(key);

  @override
  Future<void> deleteAll(Iterable<String> keys) => _inner.deleteAll(keys);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
