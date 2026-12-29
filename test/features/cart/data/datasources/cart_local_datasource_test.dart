import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:lexi_mega_store/features/cart/domain/entities/cart_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'serializes concurrent cart mutations without losing quantity',
    () async {
      final datasource = CartLocalDatasource();

      await Future.wait(
        List<Future<List<CartItem>>>.generate(40, (_) {
          return datasource.mutateItems((items) {
            if (items.isEmpty) {
              return <CartItem>[
                const CartItem(productId: 17, name: 'منتج', price: 100),
              ];
            }

            return <CartItem>[items.single.copyWith(qty: items.single.qty + 1)];
          });
        }),
      );

      final items = await datasource.getItems();
      expect(items, hasLength(1));
      expect(items.single.qty, 40);
    },
  );
}
