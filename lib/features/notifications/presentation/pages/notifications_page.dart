import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../core/notifications/notification_deep_link_resolver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/notifications/firebase_push_service.dart';
import '../../../../core/session/app_session.dart';
import '../../../../design_system/lexi_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../data/notification_repository.dart';
import '../../data/notifications_realtime_service.dart';
import '../../domain/entities/notification_entity.dart';
import '../widgets/admin_notification_tile.dart';
import '../widgets/notification_tile.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  bool _isAdmin = false;
  bool _didPromptNotificationPermission = false;
  bool _isMarkingAllRead = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_maybeRequestNotificationPermission());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = ref.read(appSessionProvider);
    if (_isAdmin != session.isAdmin) {
      _isAdmin = session.isAdmin;
      _tabController?.dispose();
      _tabController = TabController(length: _isAdmin ? 2 : 1, vsync: this);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexiColors.neutral100,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 64,
      backgroundColor: LexiColors.brandWhite,
      foregroundColor: LexiColors.brandBlack,
      elevation: 0,
      title: Text(
        context.l10n.notificationsTitle,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      actions: [
        TextButton(
          onPressed: _isMarkingAllRead ? null : _markAllAsRead,
          child: Text(
            _isMarkingAllRead
                ? context.l10n.notificationsUpdating
                : context.l10n.notificationsMarkAllRead,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: LexiColors.brandPrimary),
          ),
        ),
      ],
      bottom: _isAdmin && _tabController != null
          ? TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: context.l10n.notificationsMineTab),
                Tab(text: context.l10n.notificationsAdminTab),
              ],
              labelColor: LexiColors.brandBlack,
              unselectedLabelColor: LexiColors.neutral400,
              indicatorColor: LexiColors.brandPrimary,
              indicatorWeight: 2,
            )
          : PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: LexiColors.neutral200),
            ),
    );
  }

  Widget _buildBody() {
    if (_isAdmin && _tabController != null) {
      return TabBarView(
        controller: _tabController,
        children: const [_CustomerNotificationsTab(), _AdminNotificationsTab()],
      );
    }
    return const _CustomerNotificationsTab();
  }

  Future<void> _maybeRequestNotificationPermission() async {
    if (_didPromptNotificationPermission || !mounted) {
      return;
    }
    _didPromptNotificationPermission = true;

    final pushService = ref.read(firebasePushServiceProvider);
    final alreadyAuthorized = await pushService.areNotificationsAuthorized();
    if (alreadyAuthorized || !mounted) {
      return;
    }

    final shouldRequest = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(dialogContext.l10n.notificationsPermissionTitle),
          content: Text(dialogContext.l10n.notificationsPermissionBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogContext.l10n.notificationsLater),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogContext.l10n.notificationsContinue),
            ),
          ],
        );
      },
    );

    if (shouldRequest != true || !mounted) {
      return;
    }
    await pushService.requestNotificationsPermissionFromUser();
  }

  Future<void> _markAllAsRead() async {
    if (_isMarkingAllRead) {
      return;
    }
    setState(() {
      _isMarkingAllRead = true;
    });

    final service = ref.read(notificationsRealtimeServiceProvider);
    try {
      if (_isAdmin) {
        await Future.wait([
          service.markAllCustomerRead(),
          service.markAllAdminRead(),
        ]);
      } else {
        await service.markAllCustomerRead();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isMarkingAllRead = false;
        });
      }
    }
  }
}

class _CustomerNotificationsTab extends ConsumerWidget {
  const _CustomerNotificationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSnapshot = ref.watch(notificationsStreamProvider);
    final cachedSnapshot = ref
        .read(notificationsRealtimeServiceProvider)
        .snapshot;

    // Force prime the service when entering the tab
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationsRealtimeServiceProvider).prime();
    });

    return RefreshIndicator(
      onRefresh: () => ref
          .read(notificationsRealtimeServiceProvider)
          .refreshNow(soft: false),
      child: asyncSnapshot.when(
        loading: () {
          if (cachedSnapshot.customerItems.isNotEmpty) {
            return _NotificationsList(
              items: cachedSnapshot.customerItems,
              isStale: true,
              onTap: (item) {
                unawaited(
                  ref
                      .read(notificationsRealtimeServiceProvider)
                      .markCustomerRead(item.id),
                );
                _openNotificationAction(context, item, isAdmin: false);
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
        error: (error, _) => _ErrorBody(
          message: context.l10n.notificationsLoadFailed,
          onRetry: () => ref
              .read(notificationsRealtimeServiceProvider)
              .refreshNow(soft: false),
        ),
        data: (snapshot) => _NotificationsList(
          items: snapshot.customerItems,
          isStale: snapshot.isStale,
          onTap: (item) {
            unawaited(
              ref
                  .read(notificationsRealtimeServiceProvider)
                  .markCustomerRead(item.id),
            );
            _openNotificationAction(context, item, isAdmin: false);
          },
        ),
      ),
    );
  }
}

class _AdminNotificationsTab extends ConsumerWidget {
  const _AdminNotificationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSnapshot = ref.watch(notificationsStreamProvider);
    final cachedSnapshot = ref
        .read(notificationsRealtimeServiceProvider)
        .snapshot;

    return RefreshIndicator(
      onRefresh: () => ref
          .read(notificationsRealtimeServiceProvider)
          .refreshNow(soft: false),
      child: asyncSnapshot.when(
        loading: () {
          if (cachedSnapshot.adminItems.isNotEmpty) {
            return _AdminNotificationsList(
              items: cachedSnapshot.adminItems,
              isStale: true,
              onTap: (item) {
                unawaited(
                  ref
                      .read(notificationsRealtimeServiceProvider)
                      .markAdminRead(item.id),
                );
                _openNotificationAction(context, item, isAdmin: true);
              },
              onDecision: (item, decision, note) =>
                  _makeDecision(context, ref, item, decision, note),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
        error: (error, _) => _ErrorBody(
          message: context.l10n.notificationsLoadFailed,
          onRetry: () => ref
              .read(notificationsRealtimeServiceProvider)
              .refreshNow(soft: false),
        ),
        data: (snapshot) {
          return _AdminNotificationsList(
            items: snapshot.adminItems,
            isStale: snapshot.isStale,
            onTap: (item) {
              unawaited(
                ref
                    .read(notificationsRealtimeServiceProvider)
                    .markAdminRead(item.id),
              );
              _openNotificationAction(context, item, isAdmin: true);
            },
            onDecision: (item, decision, note) =>
                _makeDecision(context, ref, item, decision, note),
          );
        },
      ),
    );
  }

  Future<bool> _makeDecision(
    BuildContext context,
    WidgetRef ref,
    NotificationEntity item,
    String decision,
    String? note,
  ) async {
    final orderId = item.orderId;
    if (orderId == null || orderId <= 0) {
      _showDecisionMessage(
        context,
        context.l10n.notificationsDecisionInvalidOrder,
        isError: true,
      );
      return false;
    }

    try {
      final result = await ref
          .read(notificationRepositoryProvider)
          .adminOrderDecision(orderId: orderId, decision: decision, note: note);

      if (!context.mounted) {
        return result['success'] == true;
      }

      if (result['success'] != true) {
        _showDecisionMessage(
          context,
          context.l10n.notificationsDecisionFailed,
          isError: true,
        );
        return false;
      }

      unawaited(
        ref.read(notificationsRealtimeServiceProvider).refreshNow(soft: false),
      );
      _showDecisionMessage(
        context,
        decision == 'approve'
            ? context.l10n.notificationsApproved
            : context.l10n.notificationsRejected,
      );
      return true;
    } catch (error) {
      if (context.mounted) {
        _showDecisionMessage(
          context,
          _decisionErrorMessage(context, error),
          isError: true,
        );
      }
      return false;
    }
  }

  String _decisionErrorMessage(BuildContext context, Object error) {
    if (error is! AppException) {
      return context.l10n.notificationsDecisionFailed;
    }

    final code = (error.data ?? '').toString().trim().toLowerCase();
    if (code == 'no_proof') {
      return context.l10n.notificationsDecisionNoProof;
    }
    if (error.statusCode == 401 || error.statusCode == 403) {
      return context.l10n.notificationsDecisionUnauthorized;
    }
    if (error.statusCode == 422) {
      return context.l10n.notificationsDecisionValidationFailed;
    }
    if ((error.statusCode ?? 0) >= 500) {
      return context.l10n.notificationsDecisionServerUnavailable;
    }
    return context.l10n.notificationsDecisionFailed;
  }

  void _showDecisionMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? LexiColors.error : LexiColors.success,
        ),
      );
  }
}

class _NotificationsList extends StatelessWidget {
  final List<NotificationEntity> items;
  final bool isStale;
  final ValueChanged<NotificationEntity> onTap;

  const _NotificationsList({
    required this.items,
    required this.isStale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _EmptyBody(message: context.l10n.notificationsEmpty);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: LexiSpacing.sm),
      itemCount: items.length + (isStale ? 1 : 0),
      itemBuilder: (context, index) {
        if (isStale && index == 0) {
          return const _StaleBanner();
        }

        final item = items[isStale ? index - 1 : index];
        return NotificationTile(notification: item, onTap: () => onTap(item));
      },
    );
  }
}

class _AdminNotificationsList extends StatelessWidget {
  final List<NotificationEntity> items;
  final bool isStale;
  final ValueChanged<NotificationEntity> onTap;
  final Future<bool> Function(
    NotificationEntity item,
    String decision,
    String? note,
  )
  onDecision;

  const _AdminNotificationsList({
    required this.items,
    required this.isStale,
    required this.onTap,
    required this.onDecision,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _EmptyBody(message: context.l10n.notificationsAdminEmpty);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: LexiSpacing.sm),
      itemCount: items.length + (isStale ? 1 : 0),
      itemBuilder: (context, index) {
        if (isStale && index == 0) {
          return const _StaleBanner();
        }

        final item = items[isStale ? index - 1 : index];
        return AdminNotificationTile(
          notification: item,
          onTap: () => onTap(item),
          onDecision: (decision, note) => onDecision(item, decision, note),
        );
      },
    );
  }
}

class _StaleBanner extends StatelessWidget {
  const _StaleBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: LexiSpacing.md,
        vertical: LexiSpacing.sm,
      ),
      padding: const EdgeInsets.all(LexiSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.shade700),
      ),
      child: Text(
        context.l10n.notificationsCachedHint,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Colors.amber.shade900,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorBody({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: LexiColors.error),
          const SizedBox(height: LexiSpacing.md),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: LexiSpacing.sm),
          TextButton(
            onPressed: () {
              unawaited(onRetry());
            },
            child: Text(context.l10n.commonRetry),
          ),
        ],
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  final String message;

  const _EmptyBody({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: LexiColors.neutral400.withValues(alpha: 0.5),
          ),
          const SizedBox(height: LexiSpacing.md),
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: LexiColors.neutral500),
          ),
        ],
      ),
    );
  }
}

Future<void> _openNotificationAction(
  BuildContext context,
  NotificationEntity notification, {
  required bool isAdmin,
}) async {
  final data = notification.data ?? const <String, dynamic>{};
  final openMode = (data['open_mode'] ?? 'in_app').toString().trim();
  final deepLink = (data['deep_link'] ?? '').toString().trim();

  if (openMode == 'home') {
    context.push('/');
    return;
  }

  if (openMode == 'notifications') {
    context.push('/notifications');
    return;
  }

  if (openMode == 'deals') {
    context.push('/deals');
    return;
  }

  if (openMode == 'product') {
    final id = int.tryParse(deepLink);
    if (id != null && id > 0) {
      context.push('/product/$id');
      return;
    }
  }

  if (openMode == 'category') {
    final id = int.tryParse(deepLink);
    if (id != null && id > 0) {
      context.push('/categories/$id/products');
      return;
    }
  }

  // Links that point to this store (share links, product or category URLs)
  // open inside the app instead of the browser.
  final resolved = NotificationDeepLinkResolver.resolve(
    openMode: openMode,
    deepLink: deepLink,
  );
  final internalPath = resolved?.internalPath;
  if (deepLink.isNotEmpty && internalPath != null && internalPath.isNotEmpty) {
    context.push(internalPath);
    return;
  }

  if (openMode == 'external' && deepLink.isNotEmpty) {
    final uri = Uri.tryParse(deepLink);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
  }

  if (deepLink.startsWith('/')) {
    context.push(deepLink);
    return;
  }

  if (deepLink.startsWith('http://') || deepLink.startsWith('https://')) {
    final uri = Uri.tryParse(deepLink);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
  }

  if (notification.orderId != null) {
    if (isAdmin) {
      context.push('/admin/orders/${notification.orderId}');
      return;
    }
    context.push('/orders');
  }
}
