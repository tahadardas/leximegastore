import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lexi_mega_store/app/router/app_routes.dart';
import 'package:lexi_mega_store/core/network/dio_client.dart';
import 'package:lexi_mega_store/features/search/search_api.dart';
import 'package:lexi_mega_store/features/search/search_results_screen.dart';
import 'package:lexi_mega_store/features/search/search_screen.dart';
import 'package:lexi_mega_store/l10n/app_localizations.dart';
import 'package:lexi_mega_store/shared/widgets/lexi_ui/lexi_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Two server pages: 40 weaker matches first, then 10 stronger ones, so that
/// local ranking has something to reorder when the second page arrives.
class _Store implements DioClient {
  /// Products the server matched on something other than their name, such as
  /// a description or a translation.
  final bool Function(int id) unnamed;

  _Store({this.unnamed = _none});

  static bool _none(int id) => false;

  String _name(int id, String name) => unnamed(id) ? 'purse $id' : name;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #get) throw UnimplementedError();
    final path = invocation.positionalArguments.first as String;
    final params =
        invocation.namedArguments[#queryParameters] as Map<String, dynamic>? ??
        const {};
    Object data = {'success': true, 'data': <String, dynamic>{}};
    if (path.endsWith('/search/products')) {
      final page = params['page'] as int;
      data = {
        'items': [
          if (page == 1)
            for (var id = 1; id <= 40; id++)
              {'id': id, 'name': _name(id, 'red bag $id')}
          else
            for (var id = 41; id <= 50; id++)
              {'id': id, 'name': _name(id, 'bag $id')},
        ],
        'page': page,
        'limit': 40,
        'total': 50,
        'total_pages': 2,
        'next_page': page == 1 ? 2 : null,
      };
    } else if (path.endsWith('/search/suggestions')) {
      data = {
        'suggestions': <String>[],
        'categories': <dynamic>[],
        'products': [
          for (var id = 1; id <= 6; id++) {'id': id, 'name': 'bag $id'},
        ],
      };
    }
    // A later page takes a moment, so that its placeholders can be seen.
    return Future<Response<dynamic>>.delayed(
      Duration(milliseconds: params['page'] == 2 ? 100 : 0),
      () => Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: data,
      ),
    );
  }
}

Widget _app(GoRouter router) => ProviderScope(
  overrides: [dioClientProvider.overrideWithValue(_Store())],
  child: MaterialApp.router(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('paging through the results reaches every product once', () async {
    final api = SearchApi(_Store());
    final seen = <int>[];
    int? page = 1;
    while (page != null) {
      final result = await api.search(query: 'bag', page: page);
      seen.addAll(result.items.map((item) => item.id));
      page = result.nextPage;
    }

    expect(seen.toSet(), {for (var id = 1; id <= 50; id++) id});
    expect(seen, hasLength(50));
  });

  test('products matched by something else than the name come last', () async {
    final api = SearchApi(_Store(unnamed: (id) => id.isOdd));
    final seen = <int>[];
    int? page = 1;
    while (page != null) {
      final result = await api.search(query: 'bag', page: page);
      seen.addAll(result.items.map((item) => item.id));
      page = result.nextPage;
    }

    expect(seen, hasLength(50));
    expect(seen.toSet(), {for (var id = 1; id <= 50; id++) id});
    expect(seen.take(25).where((id) => id.isOdd), isEmpty);
    // In the order the server gave them.
    expect(seen.skip(25), [for (var id = 1; id <= 49; id += 2) id]);
  });

  test('results with no name match at all are still shown', () async {
    final api = SearchApi(_Store(unnamed: (id) => true));
    final result = await api.search(query: 'bag');

    expect(result.items.map((item) => item.id), [
      for (var id = 1; id <= 20; id++) id,
    ]);
  });

  testWidgets('results load more from a button, with a skeleton', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const SearchResultsScreen(initialQuery: 'bag'),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    final list = find.byType(Scrollable).last;
    Future<void> loadMore() async {
      await tester.scrollUntilVisible(
        find.text('Load more'),
        300,
        scrollable: list,
      );
      await tester.tap(find.text('Load more'));
      await tester.pump();
    }

    // The second page is already in hand; the third has to be asked for.
    await loadMore();
    await loadMore();
    expect(find.byType(LexiSkeleton), findsWidgets);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.scrollUntilVisible(find.text('bag 41'), 300, scrollable: list);
    expect(find.text('Load more'), findsNothing);
  });

  testWidgets('suggested products lead to all the results', (tester) async {
    String? opened;
    await tester.pumpWidget(
      _app(
        GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const SearchScreen(initialQuery: 'bag'),
            ),
            GoRoute(
              path: '/results',
              name: AppRouteNames.searchResults,
              builder: (_, state) {
                opened = state.uri.queryParameters['q'];
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Show all results'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Show all results'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(opened, 'bag');
  });
}
