import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/ai/ai_tracker.dart';
import 'package:lexi_mega_store/core/localization/app_locale_controller.dart';
import 'package:lexi_mega_store/core/localization/content_language.dart';
import 'package:lexi_mega_store/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:lexi_mega_store/features/cart/domain/entities/cart_item.dart';
import 'package:lexi_mega_store/features/cart/presentation/controllers/cart_controller.dart';
import 'package:lexi_mega_store/features/product/domain/entities/product_entity.dart';
import 'package:lexi_mega_store/features/product/domain/entities/product_extras.dart';
import 'package:lexi_mega_store/features/product/domain/repositories/product_repository.dart';
import 'package:lexi_mega_store/features/product/presentation/controllers/product_extras_controller.dart';
import 'package:lexi_mega_store/features/product/presentation/controllers/products_controller.dart';
import 'package:lexi_mega_store/features/wishlist/presentation/controllers/wishlist_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Products implements ProductRepository {
  @override
  Future<ProductEntity> getProductById(
    String id, {
    bool preferCache = true,
  }) async {
    final lang = ContentLanguage.capture().languageCode;
    // The server also moves the price; the cart must not follow it.
    return ProductEntity(
      id: int.parse(id),
      name: 'product-$id-$lang',
      price: 999,
      regularPrice: 999,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoTracker implements AITracker {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _NoRemote implements CartRemoteDatasource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Extras implements ProductExtrasApi {
  @override
  Future<ProductDetailsExtras> fetchExtras(
    int productId, {
    bool includeVariations = true,
  }) async {
    final lang = ContentLanguage.capture().languageCode;
    return ProductDetailsExtras(
      variations: [
        ProductVariationOption(
          id: 55,
          label: 'Red-$lang',
          color: '',
          price: 1,
          regularPrice: 1,
          inStock: true,
        ),
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppLocaleController.current = const Locale('ar');
  });
  tearDown(() => AppLocaleController.current = const Locale('ar'));

  ProviderContainer make() {
    final c = ProviderContainer(
      overrides: [
        productRepositoryProvider.overrideWithValue(_Products()),
        productExtrasApiProvider.overrideWithValue(_Extras()),
        cartRemoteDatasourceProvider.overrideWithValue(_NoRemote()),
        aiTrackerProvider.overrideWithValue(_NoTracker()),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('16. cart keeps identity, quantity and price; only names follow the '
      'language', () async {
    final c = make();
    c.listen(cartControllerProvider, (_, _) {});
    await c.read(cartControllerProvider.future);
    final cart = c.read(cartControllerProvider.notifier);
    await cart.addItem(
      const CartItem(
        productId: 7,
        variationId: 55,
        name: 'منتج',
        price: 10,
        variationLabel: 'أحمر',
        qty: 3,
        unitType: 'box',
      ),
    );
    await cart.addItem(
      const CartItem(productId: 8, name: 'آخر', price: 20, qty: 1),
    );

    await c.read(appLocaleProvider.notifier).setLanguageCode('en');
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final items = c.read(cartControllerProvider).value!.items;
    expect(items.map((e) => e.cartKey), ['7_55', '8'], reason: 'identity');
    final first = items.first;
    expect(first.name, 'product-7-en');
    expect(first.variationLabel, 'Red-en');
    expect(first.qty, 3);
    expect(first.price, 10, reason: 'the price is not taken from details');
    expect(first.unitType, 'box');
    expect(items.last.name, 'product-8-en');
    expect(items.last.price, 20);

    // Persisted too, so it survives a restart.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('lexi_cart_items'), contains('product-7-en'));

    // And back to Arabic, again without touching anything else.
    await c.read(appLocaleProvider.notifier).setLanguageCode('ar');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final back = c.read(cartControllerProvider).value!.items;
    expect(back.first.name, 'product-7-ar');
    expect(back.first.qty, 3);
    expect(back.length, 2);
  });

  test('16. the cart is not cleared when the language changes', () async {
    final c = make();
    c.listen(cartControllerProvider, (_, _) {});
    await c.read(cartControllerProvider.future);
    await c
        .read(cartControllerProvider.notifier)
        .addItem(const CartItem(productId: 7, name: 'x', price: 1, qty: 2));

    await c.read(appLocaleProvider.notifier).setLanguageCode('en');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(c.read(cartControllerProvider).value!.totalQty, 2);
  });

  test('16. wishlist keeps its products and order across a switch', () async {
    final c = make();
    c.listen(wishlistControllerProvider, (_, _) {});
    await c.read(wishlistControllerProvider.future);
    final wishlist = c.read(wishlistControllerProvider.notifier);
    await wishlist.toggle(
      3,
      product: const ProductEntity(
        id: 3,
        name: 'ثلاثة',
        price: 5,
        regularPrice: 5,
      ),
    );
    await wishlist.toggle(
      9,
      product: const ProductEntity(
        id: 9,
        name: 'تسعة',
        price: 5,
        regularPrice: 5,
      ),
    );
    final before = c.read(wishlistControllerProvider).value!.map((e) => e.id);

    await c.read(appLocaleProvider.notifier).setLanguageCode('en');
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final after = c.read(wishlistControllerProvider).value!;
    expect(after.map((e) => e.id), before, reason: 'same members and order');
    expect(after.map((e) => e.name), ['product-9-en', 'product-3-en']);
    expect(c.read(wishlistIdsProvider), {3, 9});
  });
}
