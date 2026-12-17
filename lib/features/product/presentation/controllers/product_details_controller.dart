import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/content_language.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_product.dart';
import 'products_controller.dart'; // To access productRepositoryProvider

// Use Case Provider
final getProductUseCaseProvider = Provider<GetProduct>((ref) {
  return GetProduct(repository: ref.watch(productRepositoryProvider));
});

// Controller Family
final productDetailsControllerProvider = FutureProvider.family
    .autoDispose<ProductEntity, String>((ref, id) {
      final link = ref.keepAlive();
      final timer = Timer(const Duration(minutes: 3), link.close);
      ref.onDispose(timer.cancel);
      // A product opened before a language switch is fetched again in the
      // new language instead of staying in the old one.
      ref.watch(contentLanguageProvider);
      final getProduct = ref.watch(getProductUseCaseProvider);
      return getProduct(id, preferCache: false);
    });
