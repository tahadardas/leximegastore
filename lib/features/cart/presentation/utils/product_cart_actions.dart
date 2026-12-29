import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_routes.dart';
import '../../../product/domain/entities/product_entity.dart';
import '../../domain/entities/cart_item.dart';
import '../controllers/cart_controller.dart';

Future<void> handleProductCardAddToCart({
  required BuildContext context,
  required WidgetRef ref,
  required ProductEntity product,
}) async {
  if (product.requiresOptionSelection) {
    await context.pushNamedIfNotCurrent(
      AppRouteNames.product,
      pathParameters: {'id': '${product.id}'},
    );
    return;
  }

  final item = CartItem(
    productId: product.id,
    name: product.name,
    price: product.effectivePrice,
    regularPrice: product.regularPrice > product.effectivePrice
        ? product.regularPrice
        : null,
    image: product.primaryImageUrl ?? product.primaryImage,
    qty: 1,
  );

  await ref.read(cartControllerProvider.notifier).addItem(item);
}
