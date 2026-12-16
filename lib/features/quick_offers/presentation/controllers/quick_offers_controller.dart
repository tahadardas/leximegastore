import '../../../../core/localization/content_language.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../../data/models/quick_offer_model.dart';
import '../../data/repositories/quick_offers_repository.dart';

final activeQuickOffersProvider =
    FutureProvider.autoDispose<List<QuickOfferModel>>((ref) async {
      final state = await ref
          .watch(quickOffersRepositoryProvider)
          .getActiveQuickOffers(forceRefresh: false);
      _scheduleNextRefresh(ref, state.nextRefreshAt);
      if (state.isStale &&
          DateTime.now().difference(state.fetchedAt) >
              const Duration(seconds: 60)) {
        return const <QuickOfferModel>[];
      }
      return state.data;
    });

/// Provides offer list with stale tracking (isStale, source).
final activeQuickOffersStateProvider =
    FutureProvider.autoDispose<CachedDataState<List<QuickOfferModel>>>((
      ref,
    ) async {
      final state = await ref
          .watch(quickOffersRepositoryProvider)
          .getActiveQuickOffers(forceRefresh: false);
      _scheduleNextRefresh(ref, state.nextRefreshAt);
      return state;
    });

void _scheduleNextRefresh(Ref ref, DateTime? nextRefreshAt) {
  if (nextRefreshAt == null) {
    return;
  }

  final now = DateTime.now().toUtc();
  if (!nextRefreshAt.isAfter(now)) {
    return;
  }

  final delay = nextRefreshAt.difference(now) + const Duration(seconds: 1);
  if (delay > const Duration(hours: 12)) {
    return;
  }

  final timer = Timer(delay, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
}

final adminQuickOffersProvider =
    FutureProvider.autoDispose<List<QuickOfferModel>>((ref) {
      return ref
          .watch(quickOffersRepositoryProvider)
          .getAdminQuickOffersLegacy(forceRefresh: false);
    });

final adminQuickOffersStateProvider =
    FutureProvider.autoDispose<CachedDataState<List<QuickOfferModel>>>((ref) {
      return ref
          .watch(quickOffersRepositoryProvider)
          .getAdminQuickOffers(forceRefresh: false);
    });

final activeQuickOffersRefreshControllerProvider =
    Provider<ActiveQuickOffersRefreshController>(
      ActiveQuickOffersRefreshController.new,
    );

class ActiveQuickOffersRefreshController {
  final Ref _ref;
  final Logger _logger = Logger();

  ActiveQuickOffersRefreshController(this._ref);

  Future<void> refresh({bool forceRefresh = true}) async {
    final repository = _ref.read(quickOffersRepositoryProvider);
    if (forceRefresh) {
      await repository.forceFetchActive();
    } else {
      await repository.forceInvalidateActive();
    }
    _ref.invalidate(activeQuickOffersProvider);
    _ref.invalidate(activeQuickOffersStateProvider);
  }

  Future<void> refreshIfVersionChanged() async {
    try {
      final repository = _ref.read(quickOffersRepositoryProvider);
      if (!await repository.hasActiveVersionChanged()) {
        return;
      }
      await refresh(forceRefresh: true);
    } catch (error, stackTrace) {
      _logger.w(
        '[QuickOffers] Version refresh failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

final quickOffersControllerProvider =
    AsyncNotifierProvider<QuickOffersController, List<QuickOfferModel>>(
      QuickOffersController.new,
    );

class QuickOffersController extends AsyncNotifier<List<QuickOfferModel>> {
  final Logger _logger = Logger();

  @override
  Future<List<QuickOfferModel>> build() {
    ref.watch(contentLanguageProvider);
    return _fetch();
  }

  Future<List<QuickOfferModel>> _fetch({bool forceRefresh = false}) async {
    final result = await ref
        .read(quickOffersRepositoryProvider)
        .getAdminQuickOffers(forceRefresh: forceRefresh);
    return result.data;
  }

  Future<void> refresh({bool forceRefresh = false}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(forceRefresh: forceRefresh));
  }

  /// Refresh active offers with server force fetch (ignores cache).
  Future<void> refreshActive({bool forceRefresh = true}) async {
    await ref
        .read(activeQuickOffersRefreshControllerProvider)
        .refresh(forceRefresh: forceRefresh);
  }

  Future<void> refreshActiveIfVersionChanged() async {
    await ref
        .read(activeQuickOffersRefreshControllerProvider)
        .refreshIfVersionChanged();
  }

  Future<QuickOfferModel> createQuickOffer({
    required int productId,
    required String productName,
    required double regularPrice,
    required double salePrice,
    required DateTime startsAt,
    required DateTime endsAt,
    String imageUrl = '',
    String productSku = '',
    int priority = 0,
    String stockScope = 'all',
  }) async {
    state = const AsyncLoading();
    try {
      final offer = await ref
          .read(quickOffersRepositoryProvider)
          .createQuickOffer(
            productId: productId,
            productName: productName,
            productSku: productSku,
            imageUrl: imageUrl,
            regularPrice: regularPrice,
            salePrice: salePrice,
            discountType: 'fixed',
            discountValue: regularPrice - salePrice,
            startsAt: startsAt,
            endsAt: endsAt,
            priority: priority,
            stockScope: stockScope,
          );

      await _invalidatePublic();
      state = await AsyncValue.guard(_fetch);
      _logger.d('[QuickOffers] Created offer #${offer.id}');
      return offer;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> cancelQuickOffer(int id) async {
    state = const AsyncLoading();
    try {
      await ref.read(quickOffersRepositoryProvider).cancelQuickOffer(id);
      await _invalidatePublic();
      state = await AsyncValue.guard(_fetch);
      _logger.d('[QuickOffers] Cancelled offer #$id');
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> deleteQuickOffer(int id) async {
    state = const AsyncLoading();
    try {
      await ref.read(quickOffersRepositoryProvider).deleteQuickOffer(id);
      await _invalidatePublic();
      state = await AsyncValue.guard(_fetch);
      _logger.d('[QuickOffers] Deleted offer #$id');
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> activateQuickOffer(int id) async {
    state = const AsyncLoading();
    try {
      await ref.read(quickOffersRepositoryProvider).activateQuickOffer(id);
      await _invalidatePublic();
      state = await AsyncValue.guard(_fetch);
      _logger.d('[QuickOffers] Activated offer #$id');
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> _invalidatePublic() async {
    final repository = ref.read(quickOffersRepositoryProvider);
    await repository.invalidateCache();
    await repository.forceFetchActive();
    ref.invalidate(activeQuickOffersProvider);
    ref.invalidate(activeQuickOffersStateProvider);
    ref.invalidate(adminQuickOffersProvider);
    ref.invalidate(adminQuickOffersStateProvider);
  }
}
