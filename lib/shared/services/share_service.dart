import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/env/app_environment.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/deeplink/share_links.dart';
import '../../features/orders/domain/entities/order.dart';
import '../../features/product/domain/entities/product_entity.dart';
import '../../features/support/domain/entities/support_ticket.dart';
import '../../core/localization/app_locale_controller.dart';
import '../../l10n/app_localizations.dart';

class ShareEntity {
  final String type;
  final String id;
  final String? title;
  final String? summary;
  final String? priceText;

  const ShareEntity({
    required this.type,
    required this.id,
    this.title,
    this.summary,
    this.priceText,
  });
}

enum ShareActionStatus { shared, dismissed, copiedToClipboard }

class ShareActionResult {
  final ShareActionStatus status;

  const ShareActionResult(this.status);

  bool get copiedToClipboard => status == ShareActionStatus.copiedToClipboard;
}

typedef ShareTextInvoker =
    Future<ShareResult> Function(String text, {String? subject});
typedef ClipboardWriter = Future<void> Function(String text);

class ShareService {
  final ShareTextInvoker _shareText;
  final ClipboardWriter _clipboardWriter;

  ShareService({ShareTextInvoker? shareText, ClipboardWriter? clipboardWriter})
    : _shareText =
          shareText ??
          ((text, {subject}) => Share.share(text, subject: subject)),
      _clipboardWriter =
          clipboardWriter ??
          ((text) => Clipboard.setData(ClipboardData(text: text)));

  static final ShareService instance = ShareService();

  AppLocalizations get _l10n =>
      lookupAppLocalizations(AppLocaleController.current);

  Uri buildCanonicalUri({required String type, required String id}) {
    return ShareLinks.buildCanonical(
      baseUrl: AppEnvironment.baseUrl,
      type: type,
      id: id,
    );
  }

  Uri buildProductUri({required String productRef}) {
    return ShareLinks.buildProductUri(
      baseUrl: AppEnvironment.baseUrl,
      productRef: productRef,
    );
  }

  String buildCanonicalUrl({required String type, required String id}) {
    return buildCanonicalUri(type: type, id: id).toString();
  }

  String buildProductUrl({required String productRef}) {
    return buildProductUri(productRef: productRef).toString();
  }

  Future<ShareActionResult> shareEntity(
    ShareEntity entity, {
    String? subject,
  }) async {
    final normalizedType = entity.type.trim().toLowerCase();
    final normalizedId = entity.id.trim();
    final url = normalizedType == ShareLinkTypes.product
        ? buildProductUrl(productRef: normalizedId)
        : buildCanonicalUrl(type: normalizedType, id: normalizedId);

    final text = _buildEntityText(
      type: normalizedType,
      title: entity.title?.trim() ?? '',
      summary: entity.summary?.trim() ?? '',
      priceText: entity.priceText?.trim() ?? '',
      url: url,
    );

    try {
      final result = await _shareText(text, subject: subject);
      if (result.status == ShareResultStatus.unavailable) {
        await _clipboardWriter(text);
        return const ShareActionResult(ShareActionStatus.copiedToClipboard);
      }
      if (result.status == ShareResultStatus.dismissed) {
        return const ShareActionResult(ShareActionStatus.dismissed);
      }
      return const ShareActionResult(ShareActionStatus.shared);
    } on PlatformException {
      await _clipboardWriter(text);
      return const ShareActionResult(ShareActionStatus.copiedToClipboard);
    } on MissingPluginException {
      await _clipboardWriter(text);
      return const ShareActionResult(ShareActionStatus.copiedToClipboard);
    }
  }

  /// Share link for a home "discovery" tab (e.g. seasonal offers). The title and
  /// key travel in the query so the page opens with the right heading.
  Uri buildDiscoveryTabUri({
    required int tabId,
    required String title,
    String key = '',
  }) {
    final base = buildCanonicalUri(
      type: ShareLinkTypes.discovery,
      id: tabId.toString(),
    );
    final query = <String, String>{
      if (title.trim().isNotEmpty) 'title': title.trim(),
      if (key.trim().isNotEmpty) 'key': key.trim(),
    };
    return query.isEmpty ? base : base.replace(queryParameters: query);
  }

  Future<ShareActionResult> shareDiscoveryTab({
    required int tabId,
    required String title,
    String key = '',
  }) async {
    final url = buildDiscoveryTabUri(
      tabId: tabId,
      title: title,
      key: key,
    ).toString();
    final text = <String>[
      if (title.trim().isNotEmpty) title.trim(),
      url,
    ].join(String.fromCharCode(10));

    try {
      final result = await _shareText(
        text,
        subject: title.trim().isEmpty ? null : title.trim(),
      );
      if (result.status == ShareResultStatus.unavailable) {
        await _clipboardWriter(text);
        return const ShareActionResult(ShareActionStatus.copiedToClipboard);
      }
      if (result.status == ShareResultStatus.dismissed) {
        return const ShareActionResult(ShareActionStatus.dismissed);
      }
      return const ShareActionResult(ShareActionStatus.shared);
    } on PlatformException {
      await _clipboardWriter(text);
      return const ShareActionResult(ShareActionStatus.copiedToClipboard);
    } on MissingPluginException {
      await _clipboardWriter(text);
      return const ShareActionResult(ShareActionStatus.copiedToClipboard);
    }
  }

  Future<ShareActionResult> shareProduct(
    ProductEntity product, {
    String? priceText,
    String? subject,
  }) async {
    return shareEntity(
      ShareEntity(
        type: ShareLinkTypes.product,
        id: product.id.toString(),
        title: product.name.trim(),
        priceText: (priceText ?? '').trim(),
      ),
      subject: subject ?? product.name.trim(),
    );
  }

  Future<ShareActionResult> shareProductById({
    required int productId,
    required String name,
    String? priceText,
    String? subject,
  }) async {
    return shareEntity(
      ShareEntity(
        type: ShareLinkTypes.product,
        id: productId.toString(),
        title: name.trim(),
        priceText: (priceText ?? '').trim(),
      ),
      subject: subject ?? name.trim(),
    );
  }

  Future<void> shareOrder(Order order, {String? subject}) async {
    await shareOrderById(orderId: order.id, subject: subject);
  }

  Future<void> shareOrderDetails({
    required Order order,
    String? subject,
    int maxItems = 8,
  }) async {
    final orderNumber = _resolveOrderDisplayNumber(order);
    final dateLabel = DateFormat(
      'yyyy-MM-dd HH:mm',
      AppLocaleController.current.languageCode,
    ).format(order.date.toLocal());

    final limitedItems = order.items.take(maxItems).toList(growable: false);
    final extraItemsCount = order.items.length - limitedItems.length;

    final lines = <String>[
      _l10n.orderDetailsTitleNumber(orderNumber),
      _l10n.orderShareStatus(_orderStatusLabel(order.status)),
      _l10n.orderShareDate(dateLabel),
      _l10n.orderShareItemCount(order.resolvedItemCount),
      _l10n.orderShareSubtotal(CurrencyFormatter.formatAmount(order.subtotal)),
      _l10n.orderShareShipping(
        CurrencyFormatter.formatAmount(order.shippingCost),
      ),
      _l10n.orderShareTotal(CurrencyFormatter.formatAmount(order.total)),
      '',
      _l10n.orderShareProducts,
      if (limitedItems.isEmpty) _l10n.orderShareNoProducts,
      ...limitedItems.map((item) {
        final name = item.name.trim().isEmpty
            ? _l10n.commonProduct
            : item.name.trim();
        return '- $name × ${item.qty} = ${CurrencyFormatter.formatAmount(item.lineTotal)}';
      }),
      if (extraItemsCount > 0) _l10n.orderShareMoreItems(extraItemsCount),
    ];

    await Share.share(
      lines.join('\n'),
      subject: subject ?? _l10n.orderDetailsTitleNumber(orderNumber),
    );
  }

  Future<void> shareOrderToWhatsApp(Order order) async {
    final orderNumber = _resolveOrderDisplayNumber(order);
    final dateLabel = DateFormat(
      'yyyy-MM-dd HH:mm',
      AppLocaleController.current.languageCode,
    ).format(order.date.toLocal());

    final lines = <String>[
      _l10n.orderDetailsTitleNumber(orderNumber),
      _l10n.orderShareStatus(_orderStatusLabel(order.status)),
      _l10n.orderShareDate(dateLabel),
      _l10n.orderShareItemCount(order.resolvedItemCount),
      _l10n.orderShareSubtotal(CurrencyFormatter.formatAmount(order.subtotal)),
      _l10n.orderShareShipping(
        CurrencyFormatter.formatAmount(order.shippingCost),
      ),
      _l10n.orderShareTotal(CurrencyFormatter.formatAmount(order.total)),
      '',
      _l10n.orderShareProducts,
      ...order.items.map((item) {
        final name = item.name.trim().isEmpty
            ? _l10n.commonProduct
            : item.name.trim();
        return '- $name × ${item.qty} = ${CurrencyFormatter.formatAmount(item.lineTotal)}';
      }),
    ];

    final text = lines.join('\n');
    final encodedText = Uri.encodeComponent(text);
    final whatsappUrl = Uri.parse("https://wa.me/?text=$encodedText");

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      await Share.share(text);
    }
  }

  Future<void> shareOrderById({
    required String orderId,
    String? subject,
  }) async {
    final normalizedId = orderId.trim();
    final url = buildCanonicalUrl(type: ShareLinkTypes.order, id: normalizedId);
    await Share.share(
      _l10n.orderShareTrackText(url),
      subject: subject ?? _l10n.orderShareTrackSubject(normalizedId),
    );
  }

  Future<void> shareInvoice({
    required String orderId,
    String? filePath,
    Uint8List? bytes,
    String? fileName,
    String? subject,
    String? text,
  }) async {
    final normalizedOrderId = orderId.trim();
    final normalizedPath = (filePath ?? '').trim();
    final hasPath = normalizedPath.isNotEmpty;
    final hasBytes = bytes != null && bytes.isNotEmpty;

    if (!hasPath && !hasBytes) {
      throw ArgumentError(
        'shareInvoice requires either a filePath or non-empty bytes.',
      );
    }

    final resolvedFileName = (fileName ?? '').trim().isNotEmpty
        ? fileName!.trim()
        : 'invoice_$normalizedOrderId.pdf';

    final files = <XFile>[];
    if (hasPath) {
      files.add(XFile(normalizedPath, mimeType: 'application/pdf'));
    } else if (bytes != null) {
      files.add(
        XFile.fromData(
          bytes,
          mimeType: 'application/pdf',
          name: resolvedFileName,
        ),
      );
    }

    final url = buildCanonicalUrl(
      type: ShareLinkTypes.invoice,
      id: normalizedOrderId,
    );
    final shareText = (text ?? '').trim().isNotEmpty
        ? '${text!.trim()}\n$url'
        : _l10n.invoiceShareText(url);

    await Share.shareXFiles(
      files,
      text: shareText,
      subject: subject ?? _l10n.invoiceShareSubject(normalizedOrderId),
    );
  }

  Future<void> shareTicket(SupportTicket ticket, {String? subject}) async {
    await shareTicketById(ticketId: ticket.id, subject: subject);
  }

  Future<void> shareTicketById({required int ticketId, String? subject}) async {
    final url = buildCanonicalUrl(
      type: ShareLinkTypes.ticket,
      id: ticketId.toString(),
    );
    await Share.share(
      _l10n.ticketShareText(url),
      subject: subject ?? _l10n.ticketShareSubject(ticketId),
    );
  }

  Future<void> shareTextOnly({
    required String title,
    required String message,
    String? url,
    String? subject,
  }) async {
    final lines = <String>[
      title.trim(),
      message.trim(),
      if ((url ?? '').trim().isNotEmpty) url!.trim(),
    ].where((line) => line.isNotEmpty).toList(growable: false);

    await Share.share(lines.join('\n'), subject: subject);
  }

  String _buildEntityText({
    required String type,
    required String title,
    required String summary,
    required String priceText,
    required String url,
  }) {
    switch (type) {
      case ShareLinkTypes.product:
        return <String>[
          title,
          if (priceText.isNotEmpty) priceText,
          url,
        ].where((line) => line.trim().isNotEmpty).join('\n');
      case ShareLinkTypes.order:
        return _l10n.orderShareTrackText(url);
      case ShareLinkTypes.invoice:
        return _l10n.invoiceShareText(url);
      case ShareLinkTypes.ticket:
        return _l10n.ticketShareText(url);
      default:
        return <String>[
          if (title.isNotEmpty) title,
          if (summary.isNotEmpty) summary,
          url,
        ].where((line) => line.trim().isNotEmpty).join('\n');
    }
  }

  String _resolveOrderDisplayNumber(Order order) {
    final orderNumber = order.orderNumber.trim();
    if (orderNumber.isNotEmpty) {
      return orderNumber;
    }

    final id = order.id.trim();
    if (id.isNotEmpty) {
      return id;
    }

    return _l10n.commonUnknown;
  }

  String _orderStatusLabel(String rawStatus) {
    switch (rawStatus.trim().toLowerCase()) {
      case 'pending-verification':
      case 'on-hold':
        return _l10n.orderStatusAwaitingPayment;
      case 'pending':
        return _l10n.orderStatusPending;
      case 'processing':
        return _l10n.orderStatusProcessing;
      case 'shipped':
        return _l10n.orderStatusShipped;
      case 'out-for-delivery':
        return _l10n.orderStatusOutForDelivery;
      case 'delivered':
        return _l10n.orderStatusDelivered;
      case 'completed':
        return _l10n.orderStatusCompleted;
      case 'cancelled':
        return _l10n.orderStatusCancelled;
      case 'failed':
        return _l10n.orderStatusFailed;
      case 'refunded':
        return _l10n.orderStatusRefunded;
      default:
        final fallback = rawStatus.trim();
        return fallback.isEmpty ? _l10n.commonUnknown : fallback;
    }
  }
}
