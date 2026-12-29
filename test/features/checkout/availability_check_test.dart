import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/network/dio_client.dart';
import 'package:lexi_mega_store/features/cart/domain/entities/cart_item.dart';
import 'package:lexi_mega_store/features/cart/presentation/controllers/cart_controller.dart';
import 'package:lexi_mega_store/features/checkout/presentation/controllers/checkout_controller.dart';
import 'package:lexi_mega_store/features/checkout/presentation/widgets/unavailable_items_notice.dart';
import 'package:lexi_mega_store/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers /products/{id} like the store: 404 for removed products, and only
/// published variations in the list. Product 4 cannot be reached.
class _Store implements DioClient {
  final posts = <Invocation>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #get) {
      posts.add(invocation);
      throw UnimplementedError();
    }
    final path = invocation.positionalArguments.first as String;
    final id = int.parse(path.split('/').last);
    final request = RequestOptions(path: path);
    DioException failure(int? status, String code) => DioException(
      requestOptions: request,
      response: status == null
          ? null
          : Response<dynamic>(
              requestOptions: request,
              statusCode: status,
              data: {
                'success': false,
                'error': {'code': code},
              },
            ),
    );
    if (id == 2) {
      return Future<Response<dynamic>>.error(failure(404, 'product_not_found'));
    }
    if (id == 4) return Future<Response<dynamic>>.error(failure(null, ''));
    return Future<Response<dynamic>>.value(
      Response<dynamic>(
        requestOptions: request,
        statusCode: 200,
        data: {
          'success': true,
          'data': {
            'id': id,
            'variations': id == 3
                ? [
                    {'id': 32},
                  ]
                : <dynamic>[],
          },
        },
      ),
    );
  }
}

const _cart = [
  CartItem(productId: 1, name: 'Kept', price: 10),
  CartItem(productId: 2, name: 'Deleted', price: 10),
  CartItem(productId: 3, variationId: 31, name: 'Old colour', price: 10),
  CartItem(productId: 3, variationId: 32, name: 'Kept colour', price: 10),
  CartItem(productId: 4, name: 'Offline', price: 10),
];

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({
      'lexi_cart_items': CartItem.encodeList(_cart),
    }),
  );

  test('removed lines are found without placing an order', () async {
    final store = _Store();
    final container = ProviderContainer(
      overrides: [dioClientProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    final found = await container
        .read(checkoutControllerProvider.notifier)
        .checkAvailability();

    expect(found.map((e) => e.name), ['Deleted', 'Old colour']);
    expect(container.read(unavailableCartItemsProvider), found);
    expect(store.posts, isEmpty);
    expect(
      container.read(cartControllerProvider).requireValue.items,
      hasLength(5),
    );
  });

  testWidgets('opening the screen already names them', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioClientProvider.overrideWithValue(_Store())],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: UnavailableItemsNotice()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Deleted'), findsOneWidget);
    expect(find.text('Old colour'), findsOneWidget);
    expect(find.text('Offline'), findsNothing);
  });
}
