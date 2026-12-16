import '../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/notifications/category_link_resolver.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../categories/presentation/controllers/categories_controller.dart';
import '../controllers/admin_notification_controller.dart';

class AdminNotificationSenderPage extends ConsumerStatefulWidget {
  const AdminNotificationSenderPage({super.key});

  @override
  ConsumerState<AdminNotificationSenderPage> createState() =>
      _AdminNotificationSenderPageState();
}

class _AdminNotificationSenderPageState
    extends ConsumerState<AdminNotificationSenderPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _titleEnController = TextEditingController();
  final _bodyEnController = TextEditingController();
  final _deepLinkController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _userIdController = TextEditingController();
  final _deviceIdController = TextEditingController();

  final _fcmProjectIdController = TextEditingController();
  final _fcmServiceAccountPathController = TextEditingController();
  final _defaultImageController = TextEditingController();
  final _ttlController = TextEditingController(text: '3600');

  String _target = 'broadcast';
  String _audience = 'customer';
  String _type = 'offer';
  String _defaultOpenMode = 'home';
  String _campaignOpenMode = 'home';
  bool _sendPush = true;
  bool _pushEnabled = false;
  bool _settingsHydrated = false;
  bool _cooldownActive = false;
  int? _selectedCategoryId;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _titleEnController.dispose();
    _bodyEnController.dispose();
    _deepLinkController.dispose();
    _imageUrlController.dispose();
    _userIdController.dispose();
    _deviceIdController.dispose();
    _fcmProjectIdController.dispose();
    _fcmServiceAccountPathController.dispose();
    _defaultImageController.dispose();
    _ttlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminNotificationControllerProvider);

    ref.listen(adminNotificationControllerProvider, (prev, next) {
      final previousError = prev?.error;
      if (next.error != null && next.error != previousError && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    _hydrateSettings(state.firebaseSettings);

    return Scaffold(
      body: state.isLoading && state.firebaseSettings == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => ref
                  .read(adminNotificationControllerProvider.notifier)
                  .loadInitial(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildFirebaseSettingsCard(state),
                  const SizedBox(height: 16),
                  _buildComposeCard(state),
                  if (state.lastCampaignResult != null) ...[
                    const SizedBox(height: 16),
                    _buildLastResultCard(state.lastCampaignResult!),
                  ],
                  const SizedBox(height: 16),
                  _buildCampaignsHistory(state.campaigns),
                ],
              ),
            ),
    );
  }

  void _hydrateSettings(Map<String, dynamic>? settings) {
    if (_settingsHydrated || settings == null) {
      return;
    }

    _settingsHydrated = true;
    _pushEnabled = (settings['enabled'] == 1 || settings['enabled'] == true);
    _defaultImageController.text = (settings['default_image_url'] ?? '')
        .toString();
    _ttlController.text = (settings['ttl_seconds'] ?? 3600).toString();
    _defaultOpenMode = (settings['default_open_mode'] ?? 'home').toString();
    _campaignOpenMode = _defaultOpenMode;
    _fcmProjectIdController.text = (settings['fcm_project_id'] ?? '')
        .toString();
    final maskedPath =
        (settings['fcm_service_account_path'] ??
                settings['fcm_service_account_path_masked'] ??
                '')
            .toString();
    _fcmServiceAccountPathController.text = maskedPath;
  }

  Widget _buildFirebaseSettingsCard(AdminNotificationUiState state) {
    final settings = state.firebaseSettings ?? const <String, dynamic>{};
    final configWarning = (settings['config_warning'] ?? '').toString().trim();
    final effectiveProjectId = (settings['effective_project_id'] ?? '')
        .toString()
        .trim();
    final serviceAccountProjectId =
        (settings['service_account_project_id'] ?? '').toString().trim();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.firebaseSettings,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            if (configWarning.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  context.l10n.fcmSettingsWarning(configWarning),
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ),
            ],
            if (effectiveProjectId.isNotEmpty ||
                serviceAccountProjectId.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.activeProjectServiceAccount(
                  effectiveProjectId.isEmpty ? '-' : effectiveProjectId,
                  serviceAccountProjectId.isEmpty
                      ? '-'
                      : serviceAccountProjectId,
                ),
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.enableSendingThroughFcm),
              subtitle: Text(context.l10n.whenOffNotificationsAreOnlySaved),
              value: _pushEnabled,
              onChanged: (value) => setState(() => _pushEnabled = value),
            ),
            TextField(
              controller: _fcmProjectIdController,
              decoration: InputDecoration(
                labelText: 'FCM Project ID',
                hintText: context.l10n.exampleLeximegastore25c4d,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _fcmServiceAccountPathController,
              decoration: InputDecoration(
                labelText: 'FCM Service Account JSON Path',
                hintText: context.l10n.serverPathToTheFirebaseKey,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _defaultImageController,
              decoration: InputDecoration(
                labelText: context.l10n.defaultImageUrlOptional,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _defaultOpenMode,
                    decoration: InputDecoration(
                      labelText: context.l10n.defaultOpenMode,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'home',
                        child: Text(context.l10n.homePage),
                      ),
                      DropdownMenuItem(
                        value: 'notifications',
                        child: Text(context.l10n.notificationsPage),
                      ),
                      DropdownMenuItem(
                        value: 'in_app',
                        child: Text(context.l10n.insideTheApp),
                      ),
                      DropdownMenuItem(
                        value: 'external',
                        child: Text(context.l10n.externalLink),
                      ),
                      DropdownMenuItem(
                        value: 'product',
                        child: Text(context.l10n.productPage),
                      ),
                      DropdownMenuItem(
                        value: 'category',
                        child: Text(context.l10n.categoryPage),
                      ),
                      DropdownMenuItem(
                        value: 'deals',
                        child: Text(context.l10n.offersPage),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _defaultOpenMode = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _ttlController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.notificationLifetimeSeconds,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: state.isSavingSettings ? null : _saveFirebaseSettings,
              icon: state.isSavingSettings
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                state.isSavingSettings
                    ? context.l10n.saving2
                    : context.l10n.saveFirebaseSettings,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComposeCard(AdminNotificationUiState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.sendNotificationOffer,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _target,
                decoration: InputDecoration(labelText: context.l10n.targeting),
                items: [
                  DropdownMenuItem(
                    value: 'broadcast',
                    child: Text(context.l10n.allCustomers),
                  ),
                  DropdownMenuItem(
                    value: 'all_admins',
                    child: Text(context.l10n.allManagers),
                  ),
                  DropdownMenuItem(
                    value: 'specific_user',
                    child: Text(context.l10n.specificUserUserId),
                  ),
                  DropdownMenuItem(
                    value: 'specific_device',
                    child: Text(context.l10n.specificDeviceDeviceId),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _target = value;
                      if (_target == 'all_admins') {
                        _audience = 'admin';
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _audience,
                decoration: InputDecoration(labelText: context.l10n.audience),
                items: [
                  DropdownMenuItem(
                    value: 'customer',
                    child: Text(context.l10n.customers),
                  ),
                  DropdownMenuItem(
                    value: 'admin',
                    child: Text(context.l10n.management),
                  ),
                ],
                onChanged: _target == 'all_admins'
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _audience = value);
                        }
                      },
              ),
              if (_target == 'specific_user') ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _userIdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'User ID'),
                  validator: (value) {
                    if (_target != 'specific_user') return null;
                    final id = int.tryParse((value ?? '').trim());
                    if (id == null || id <= 0) {
                      return context.l10n.enterAValidUserId;
                    }
                    return null;
                  },
                ),
              ],
              if (_target == 'specific_device') ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _deviceIdController,
                  decoration: const InputDecoration(labelText: 'Device ID'),
                  validator: (value) {
                    if (_target != 'specific_device') return null;
                    if ((value ?? '').trim().isEmpty) {
                      return context.l10n.enterTheDeviceId;
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: InputDecoration(
                  labelText: context.l10n.messageType,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'offer',
                    child: Text(context.l10n.homeOfferBadge),
                  ),
                  DropdownMenuItem(
                    value: 'manual',
                    child: Text(context.l10n.manualAlert),
                  ),
                  DropdownMenuItem(
                    value: 'announcement',
                    child: Text(context.l10n.announcementWord),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _type = value);
                  }
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: context.l10n.title),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return context.l10n.theTitleIsRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _bodyController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: context.l10n.notificationText,
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return context.l10n.theNotificationTextIsRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _titleEnController,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: context.l10n.notificationTitleEnglish,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _bodyEnController,
                textDirection: TextDirection.ltr,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.notificationTextEnglish,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _campaignOpenMode,
                decoration: InputDecoration(labelText: context.l10n.openMethod),
                items: [
                  DropdownMenuItem(
                    value: 'home',
                    child: Text(context.l10n.homePage),
                  ),
                  DropdownMenuItem(
                    value: 'notifications',
                    child: Text(context.l10n.notificationsPage),
                  ),
                  DropdownMenuItem(
                    value: 'in_app',
                    child: Text(context.l10n.insideTheApp),
                  ),
                  DropdownMenuItem(
                    value: 'external',
                    child: Text(context.l10n.externalLink),
                  ),
                  DropdownMenuItem(
                    value: 'product',
                    child: Text(context.l10n.productEnterId),
                  ),
                  DropdownMenuItem(
                    value: 'category',
                    child: Text(context.l10n.categoryChooseOrPasteItsLink),
                  ),
                  DropdownMenuItem(
                    value: 'deals',
                    child: Text(context.l10n.offers2),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _campaignOpenMode = value);
                  }
                },
              ),
              const SizedBox(height: 10),
              if (_campaignOpenMode == 'category') ...[
                _buildCategoryPicker(),
                const SizedBox(height: 10),
              ],
              TextFormField(
                controller: _deepLinkController,
                onChanged: _campaignOpenMode == 'category'
                    ? _onCategoryLinkChanged
                    : null,
                decoration: InputDecoration(
                  labelText: _campaignOpenMode == 'product'
                      ? context.l10n.identifierId
                      : _campaignOpenMode == 'category'
                      ? context.l10n.orPasteTheCategoryLinkNumber
                      : context.l10n.internalExternalLink,
                  hintText: _campaignOpenMode == 'product'
                      ? context.l10n.example123
                      : _campaignOpenMode == 'category'
                      ? context.l10n.exampleHttpsLeximegaStoreSC
                      : context.l10n.exampleDealsOrHttps,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _imageUrlController,
                decoration: InputDecoration(
                  labelText: context.l10n.imageUrlToShowInThe,
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.sendPushThroughFirebase),
                value: _sendPush,
                onChanged: (value) => setState(() => _sendPush = value),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: (state.isLoading || _cooldownActive)
                    ? null
                    : _submitCampaign,
                icon: (state.isLoading || _cooldownActive)
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  _cooldownActive
                      ? context.l10n.pleaseWait
                      : (state.isLoading
                            ? context.l10n.sending
                            : context.l10n.sendNow),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLastResultCard(Map<String, dynamic> campaign) {
    final targeted = (campaign['targeted_count'] ?? 0).toString();
    final success = (campaign['push_success'] ?? 0).toString();
    final failed = (campaign['push_failed'] ?? 0).toString();
    final stored = (campaign['stored_count'] ?? 0).toString();
    final status = (campaign['provider_status'] ?? '').toString();

    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.lastSendResult,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(context.l10n.savedToTheNotificationInbox(stored)),
            Text(context.l10n.targetDevicesPush(targeted)),
            Text(context.l10n.sent(success)),
            Text(context.l10n.failed2(failed)),
            Text(context.l10n.providerStatus(status)),
            if ((campaign['provider_error'] ?? '').toString().trim().isNotEmpty)
              Text(
                context.l10n.details2(campaign['provider_error']),
                style: const TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignsHistory(List<Map<String, dynamic>> campaigns) {
    if (campaigns.isEmpty) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(context.l10n.noCampaignsYet),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.recentCampaigns,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 10),
            ...campaigns.take(10).map((item) {
              final title = (item['title_ar'] ?? '').toString();
              final date = (item['created_at'] ?? '').toString();
              final targeted = (item['targeted_count'] ?? 0).toString();
              final success = (item['push_success'] ?? 0).toString();
              final failed = (item['push_failed'] ?? 0).toString();
              final status = (item['provider_status'] ?? '').toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(context.l10n.time(date)),
                    Text(
                      context.l10n.targetedSentFailed(
                        targeted,
                        success,
                        failed,
                      ),
                    ),
                    Text(context.l10n.ticketStatusLine(status)),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _saveFirebaseSettings() async {
    final ttl = int.tryParse(_ttlController.text.trim()) ?? 3600;

    await ref
        .read(adminNotificationControllerProvider.notifier)
        .saveFirebaseSettings(
          enabled: _pushEnabled,
          fcmProjectId: _fcmProjectIdController.text,
          fcmServiceAccountPath: _fcmServiceAccountPathController.text,
          defaultImageUrl: _defaultImageController.text,
          defaultOpenMode: _defaultOpenMode,
          ttlSeconds: ttl,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.firebaseSettingsSaved)));
  }

  Widget _buildCategoryPicker() {
    final categoriesAsync = ref.watch(categoriesControllerProvider);
    return categoriesAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(),
      ),
      error: (_, _) => Text(context.l10n.couldNotLoadTheCategoriesYou),
      data: (categories) {
        final ordered = _orderedCategories(categories);
        final selected =
            ordered.any((c) => c.category.id == _selectedCategoryId)
            ? _selectedCategoryId
            : null;
        return DropdownButtonFormField<int>(
          key: ValueKey('category-$selected-${ordered.length}'),
          initialValue: selected,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.chooseACategory2),
          items: [
            for (final entry in ordered)
              DropdownMenuItem<int>(
                value: entry.category.id,
                child: Text(
                  '${entry.isChild ? '↳ ' : ''}${entry.category.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedCategoryId = value;
              _deepLinkController.text = value?.toString() ?? '';
            });
          },
        );
      },
    );
  }

  /// Parents first, each followed by its children.
  List<({CategoryEntity category, bool isChild})> _orderedCategories(
    List<CategoryEntity> categories,
  ) {
    final ids = categories.map((c) => c.id).toSet();
    final roots = categories
        .where((c) => c.parentId <= 0 || !ids.contains(c.parentId))
        .toList();
    final result = <({CategoryEntity category, bool isChild})>[];
    for (final root in roots) {
      result.add((category: root, isChild: false));
      for (final child in categories.where((c) => c.parentId == root.id)) {
        result.add((category: child, isChild: true));
      }
    }
    return result;
  }

  void _onCategoryLinkChanged(String value) {
    final categories =
        ref.read(categoriesControllerProvider).valueOrNull ??
        const <CategoryEntity>[];
    final id = CategoryLinkResolver.resolve(value, categories);
    setState(() => _selectedCategoryId = id);
  }

  Future<void> _submitCampaign() async {
    if (_cooldownActive) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    String finalOpenMode = _campaignOpenMode;
    String finalDeepLink = _deepLinkController.text.trim();

    if (finalOpenMode == 'category') {
      final categories =
          ref.read(categoriesControllerProvider).valueOrNull ??
          const <CategoryEntity>[];
      final categoryId =
          _selectedCategoryId ??
          CategoryLinkResolver.resolve(finalDeepLink, categories);
      if (categoryId == null || categoryId <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.chooseACategoryFromTheList)),
        );
        return;
      }
      finalDeepLink = categoryId.toString();
    } else if (finalOpenMode == 'product') {
      final parsedId = int.tryParse(finalDeepLink);
      if (parsedId == null || parsedId <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.forAProductEnterAValid)),
        );
        return;
      }
    } else if (finalOpenMode == 'external') {
      if (!finalDeepLink.startsWith('http://') &&
          !finalDeepLink.startsWith('https://')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.forAnExternalLinkEnterA)),
        );
        return;
      }
    } else if (finalOpenMode == 'in_app') {
      if (finalDeepLink.isEmpty) {
        finalOpenMode = 'home';
        finalDeepLink = '/';
      }
    } else if (finalOpenMode == 'home') {
      finalDeepLink = '/';
    } else if (finalOpenMode == 'notifications') {
      finalDeepLink = '/notifications';
    } else if (finalOpenMode == 'deals') {
      finalDeepLink = '/deals';
    }

    // Confirmation dialog before sending broadcast campaigns
    if (_target == 'broadcast' ||
        _target == 'everyone' ||
        _target == 'all_admins') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(context.l10n.confirmBulkSend),
          content: Text(context.l10n.thisNotificationWillBeSentTo),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(context.l10n.commonCancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(context.l10n.yesSend),
            ),
          ],
        ),
      );
      if (confirmed != true) {
        return;
      }
    }

    setState(() => _cooldownActive = true);

    try {
      await ref
          .read(adminNotificationControllerProvider.notifier)
          .sendNotification(
            target: _target,
            audience: _audience,
            titleAr: _titleController.text,
            bodyAr: _bodyController.text,
            titleEn: _titleEnController.text,
            bodyEn: _bodyEnController.text,
            type: _type,
            openMode: finalOpenMode,
            sendPush: _sendPush,
            deepLink: finalDeepLink,
            imageUrl: _imageUrlController.text,
            userId: int.tryParse(_userIdController.text.trim()),
            deviceId: _deviceIdController.text,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.notificationSentAndCampaignRecorded),
        ),
      );

      // Start a 5-second cooldown
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() => _cooldownActive = false);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _cooldownActive = false);
      }
    }
  }
}
