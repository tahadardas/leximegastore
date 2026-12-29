import '../../../../l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../design_system/lexi_tokens.dart';
import '../../../../design_system/lexi_typography.dart';
import '../../data/realtime/courier_location_realtime_service.dart';
import '../../domain/entities/admin_courier_assignment.dart';
import '../../domain/entities/admin_courier_report.dart';
import '../controllers/admin_courier_reports_controller.dart';

class AdminCourierReportsPage extends ConsumerStatefulWidget {
  const AdminCourierReportsPage({super.key});

  @override
  ConsumerState<AdminCourierReportsPage> createState() =>
      _AdminCourierReportsPageState();
}

class _AdminCourierReportsPageState
    extends ConsumerState<AdminCourierReportsPage> {
  DateTime _selectedDate = DateTime.now();
  int? _selectedCourierId;

  String _friendlyError(Object? error) {
    final raw = (error ?? '').toString().toLowerCase();
    if (raw.contains('401') ||
        raw.contains('forbidden') ||
        raw.contains('unauthorized') ||
        raw.contains('rest_forbidden')) {
      return context.l10n.theAdminSessionHasEndedPlease;
    }
    if (raw.contains('connection') ||
        raw.contains('socketexception') ||
        raw.contains('xmlhttprequest') ||
        raw.contains('timeout')) {
      return context.l10n.couldNotReachTheServerCheck2;
    }
    return context.l10n.couldNotLoadTheCourierReports;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: context.l10n.chooseDay,
    );
    if (picked == null) {
      return;
    }

    final normalized = DateTime(picked.year, picked.month, picked.day);
    if (!mounted) {
      return;
    }

    setState(() {
      _selectedDate = normalized;
    });
    await ref
        .read(adminCourierReportsControllerProvider.notifier)
        .setDate(normalized);
  }

  Future<void> _setCourier(int? courierId) async {
    setState(() {
      _selectedCourierId = courierId;
    });
    await ref
        .read(adminCourierReportsControllerProvider.notifier)
        .setCourierId(courierId);
  }

  Future<void> _findCourier(AdminCourierReport courier) async {
    if (!mounted) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, _) {
            final asyncSnapshot = ref.watch(
              courierLocationStreamProvider(courier.id),
            );

            return SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxHeight = constraints.maxHeight * 0.9;
                  final insets = MediaQuery.viewInsetsOf(context).bottom;
                  return ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxHeight),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        LexiSpacing.lg,
                        LexiSpacing.lg,
                        LexiSpacing.lg,
                        LexiSpacing.lg + insets,
                      ),
                      child: asyncSnapshot.when(
                        loading: () => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: 12),
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text(context.l10n.loadingTheCourierLocation),
                          ],
                        ),
                        error: (error, _) => Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.courierLocation,
                              style: LexiTypography.h3.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: LexiSpacing.sm),
                            Text(
                              _friendlyError(error),
                              style: LexiTypography.bodyMd,
                            ),
                            const SizedBox(height: LexiSpacing.md),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => ref
                                    .read(
                                      courierLocationRealtimeServiceProvider,
                                    )
                                    .refreshNow(courier.id, soft: false),
                                icon: const Icon(Icons.refresh),
                                label: Text(context.l10n.retry),
                              ),
                            ),
                          ],
                        ),
                        data: (snapshot) {
                          final location = snapshot.location;
                          if (location == null) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.courierLocation,
                                  style: LexiTypography.h3.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: LexiSpacing.sm),
                                Text(
                                  context.l10n.noLocationRecordedForThisCourier,
                                ),
                                const SizedBox(height: LexiSpacing.md),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () => ref
                                        .read(
                                          courierLocationRealtimeServiceProvider,
                                        )
                                        .refreshNow(courier.id, soft: false),
                                    icon: const Icon(Icons.refresh),
                                    label: Text(context.l10n.retry),
                                  ),
                                ),
                              ],
                            );
                          }

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      context.l10n.courierLocation2(
                                        courier.displayName.isEmpty
                                            ? context.l10n.courierNumber(
                                                courier.id,
                                              )
                                            : courier.displayName,
                                      ),
                                      style: LexiTypography.h3.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (location.isOutdated || snapshot.isStale)
                                    _TinyBadge(
                                      text: context.l10n.locationIsOutOfDate,
                                      color: Colors.redAccent,
                                    ),
                                ],
                              ),
                              const SizedBox(height: LexiSpacing.sm),
                              Text(
                                context.l10n.lastUpdate(
                                  location.updatedAtLocal.isEmpty
                                      ? location.updatedAt
                                      : location.updatedAtLocal,
                                ),
                                style: LexiTypography.bodyMd,
                              ),
                              if (location.ageMinutes != null)
                                Text(
                                  context.l10n.minutesAgo(
                                    location.ageMinutes ?? 0,
                                  ),
                                  style: LexiTypography.bodySm,
                                ),
                              const SizedBox(height: LexiSpacing.sm),
                              Text(
                                context.l10n.coordinates(
                                  location.lat.toStringAsFixed(6),
                                  location.lng.toStringAsFixed(6),
                                ),
                                style: LexiTypography.bodyMd.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (location.accuracyM != null)
                                Text(
                                  context.l10n.accuracyM(
                                    location.accuracyM!.toStringAsFixed(0),
                                  ),
                                  style: LexiTypography.bodySm,
                                ),
                              const SizedBox(height: LexiSpacing.md),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed:
                                      location.mapsNavigateUrl.trim().isEmpty
                                      ? null
                                      : () => _openExternal(
                                          location.mapsNavigateUrl,
                                        ),
                                  icon: const Icon(Icons.navigation_rounded),
                                  label: Text(context.l10n.startNavigation),
                                ),
                              ),
                              const SizedBox(height: LexiSpacing.xs),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: location.mapsOpenUrl.trim().isEmpty
                                      ? null
                                      : () =>
                                            _openExternal(location.mapsOpenUrl),
                                  icon: const Icon(Icons.map_outlined),
                                  label: Text(context.l10n.openMap),
                                ),
                              ),
                              const SizedBox(height: LexiSpacing.xs),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => ref
                                      .read(
                                        courierLocationRealtimeServiceProvider,
                                      )
                                      .refreshNow(courier.id, soft: false),
                                  icon: const Icon(Icons.refresh),
                                  label: Text(context.l10n.refreshNow),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openExternal(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) {
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _settleAccount(AdminCourierReport courier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.settleCourierAccount),
        content: Text(
          context.l10n.settleAllUncollectedCodAmountsFor(
            courier.displayName,
            courier.codCollectedSum.toStringAsFixed(2),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.confirmSettlement),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final total = await ref
          .read(adminCourierReportsControllerProvider.notifier)
          .settleAccount(courier.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.settled(total))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.settlementFailed(_friendlyError(e))),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportAsync = ref.watch(adminCourierReportsControllerProvider);
    final couriersAsync = ref.watch(adminCouriersListForReportProvider);
    final report = reportAsync.valueOrNull;

    if (report == null && reportAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (report == null && reportAsync.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(LexiSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 42, color: Colors.red),
              const SizedBox(height: LexiSpacing.sm),
              Text(
                _friendlyError(reportAsync.error),
                textAlign: TextAlign.center,
                style: LexiTypography.bodyMd,
              ),
              const SizedBox(height: LexiSpacing.md),
              OutlinedButton.icon(
                onPressed: () => ref
                    .read(adminCourierReportsControllerProvider.notifier)
                    .refresh(),
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    final data = report!;
    final dateText = DateFormat('yyyy-MM-dd').format(_selectedDate);

    return Scaffold(
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'couriers_report_refresh',
        onPressed: () =>
            ref.read(adminCourierReportsControllerProvider.notifier).refresh(),
        child: const Icon(Icons.refresh),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(adminCourierReportsControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.all(LexiSpacing.lg),
          children: [
            _FiltersCard(
              dateText: dateText,
              selectedCourierId: _selectedCourierId,
              couriersAsync: couriersAsync,
              onPickDate: _pickDate,
              onCourierChanged: _setCourier,
            ),
            if (reportAsync.isLoading) ...[
              const SizedBox(height: LexiSpacing.sm),
              const LinearProgressIndicator(minHeight: 3),
            ],
            const SizedBox(height: LexiSpacing.md),
            _SummaryCards(summary: data.summary),
            const SizedBox(height: LexiSpacing.md),
            Text(
              context.l10n.courierPerformanceDetails,
              style: LexiTypography.h3.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: LexiSpacing.sm),
            if (data.items.isEmpty)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(LexiSpacing.lg),
                  child: Center(
                    child: Text(context.l10n.noCourierDataForTheCurrent),
                  ),
                ),
              )
            else
              ...data.items.map(
                (courier) => _CourierReportCard(
                  courier,
                  onFindCourier: _findCourier,
                  onSettleAccount: _settleAccount,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FiltersCard extends StatelessWidget {
  final String dateText;
  final int? selectedCourierId;
  final AsyncValue<List<AdminCourier>> couriersAsync;
  final Future<void> Function() onPickDate;
  final Future<void> Function(int?) onCourierChanged;

  const _FiltersCard({
    required this.dateText,
    required this.selectedCourierId,
    required this.couriersAsync,
    required this.onPickDate,
    required this.onCourierChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LexiSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.reportFilters,
              style: LexiTypography.labelLg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: LexiSpacing.sm),
            Wrap(
              spacing: LexiSpacing.sm,
              runSpacing: LexiSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: onPickDate,
                  icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: Text(context.l10n.day(dateText)),
                ),
                SizedBox(
                  width: 280,
                  child: couriersAsync.when(
                    loading: () => const LinearProgressIndicator(minHeight: 2),
                    error: (error, stackTrace) =>
                        Text(context.l10n.couldNotLoadTheCourierList),
                    data: (couriers) {
                      return DropdownButtonFormField<int?>(
                        initialValue: selectedCourierId,
                        decoration: InputDecoration(
                          labelText: context.l10n.courier,
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          DropdownMenuItem<int?>(
                            value: null,
                            child: Text(context.l10n.allCouriers),
                          ),
                          ...couriers.whereType<AdminCourier>().map((item) {
                            return DropdownMenuItem<int?>(
                              value: item.id,
                              child: Text(item.displayName),
                            );
                          }),
                        ],
                        onChanged: (value) => onCourierChanged(value),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  final AdminCouriersReportSummary summary;

  const _SummaryCards({required this.summary});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: LexiSpacing.sm,
      mainAxisSpacing: LexiSpacing.sm,
      childAspectRatio: 1.35,
      children: [
        _MetricCard(
          title: context.l10n.couriers,
          value: summary.couriersCount.toString(),
          icon: Icons.group_rounded,
        ),
        _MetricCard(
          title: context.l10n.assignments,
          value: summary.assignedTotal.toString(),
          icon: Icons.assignment_ind_rounded,
        ),
        _MetricCard(
          title: context.l10n.accepted,
          value: summary.acceptedTotal.toString(),
          icon: Icons.check_circle_outline_rounded,
        ),
        _MetricCard(
          title: context.l10n.rejected,
          value: summary.rejectedTotal.toString(),
          icon: Icons.block_rounded,
        ),
        _MetricCard(
          title: context.l10n.delivered,
          value: summary.deliveredTotal.toString(),
          icon: Icons.local_shipping_rounded,
        ),
        _MetricCard(
          title: context.l10n.failedReturned,
          value: summary.failedTotal.toString(),
          icon: Icons.assignment_late_rounded,
        ),
        _MetricCard(
          title: context.l10n.codCollected,
          value: summary.codCollectedTotal.toStringAsFixed(2),
          icon: Icons.payments_rounded,
        ),
        _MetricCard(
          title: context.l10n.averageDeliveryMinutes,
          value: summary.averageDeliveryMinutes.toStringAsFixed(1),
          icon: Icons.timer_rounded,
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LexiSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: LexiColors.textPrimary),
            const SizedBox(height: LexiSpacing.xs),
            Text(
              value,
              style: LexiTypography.h3.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: LexiTypography.bodySm,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CourierReportCard extends StatelessWidget {
  final AdminCourierReport courier;
  final Future<void> Function(AdminCourierReport courier) onFindCourier;
  final Future<void> Function(AdminCourierReport courier) onSettleAccount;

  const _CourierReportCard(
    this.courier, {
    required this.onFindCourier,
    required this.onSettleAccount,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = courier.isAvailable ? Colors.green : Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: LexiSpacing.sm),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: LexiSpacing.md,
          vertical: LexiSpacing.xs,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          LexiSpacing.md,
          0,
          LexiSpacing.md,
          LexiSpacing.md,
        ),
        title: Text(
          courier.displayName.isEmpty
              ? context.l10n.courier2(courier.id)
              : courier.displayName,
          style: LexiTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: LexiSpacing.sm,
            runSpacing: 4,
            children: [
              _TinyBadge(
                text: courier.isAvailable
                    ? context.l10n.available
                    : context.l10n.unavailable,
                color: statusColor,
              ),
              _TinyBadge(
                text: context.l10n.active2(courier.activeOrdersCount),
                color: Colors.blueGrey,
              ),
              _TinyBadge(
                text: context.l10n.assigned(courier.assignedCount),
                color: Colors.indigo,
              ),
              _TinyBadge(
                text: context.l10n.accepted2(courier.acceptedCount),
                color: Colors.teal,
              ),
              _TinyBadge(
                text: context.l10n.delivered2(courier.deliveredCount),
                color: Colors.blue,
              ),
              _TinyBadge(
                text: context.l10n.failedReturned2(courier.failedCount),
                color: Colors.redAccent,
              ),
              _TinyBadge(
                text: 'COD: ${courier.codCollectedSum.toStringAsFixed(2)}',
                color: Colors.green,
              ),
              _TinyBadge(
                text: context.l10n.averageMin(
                  courier.avgDeliveryMinutes.toStringAsFixed(1),
                ),
                color: Colors.orange,
              ),
            ],
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: LexiSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: courier.codCollectedSum <= 0
                      ? null
                      : () => onSettleAccount(courier),
                  icon: const Icon(Icons.payments_rounded, size: 18),
                  label: Text(context.l10n.settleAccount),
                ),
                const SizedBox(width: LexiSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => onFindCourier(courier),
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(context.l10n.findCourier),
                ),
              ],
            ),
          ),
          if (courier.deliveriesToday.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: LexiSpacing.sm),
              child: Text(context.l10n.noDeliveriesRecordedInTheSelected),
            )
          else
            ...courier.deliveriesToday.map(
              (entry) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.receipt_long_rounded, size: 20),
                title: Text(
                  context.l10n.order(
                    entry.orderNumber.isEmpty
                        ? entry.orderId
                        : entry.orderNumber,
                  ),
                  style: LexiTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  context.l10n.startDelivered(
                    entry.startedAt.isEmpty ? '--' : entry.startedAt,
                    entry.deliveredAt.isEmpty ? '--' : entry.deliveredAt,
                  ),
                ),
                trailing: Text(
                  entry.durationMinutes == null
                      ? '--'
                      : context.l10n.min(
                          entry.durationMinutes!.toStringAsFixed(1),
                        ),
                  style: LexiTypography.labelMd.copyWith(
                    color: LexiColors.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TinyBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _TinyBadge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: LexiTypography.caption.copyWith(
          color: color.withValues(alpha: 0.95),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
