import '../../app/router/app_routes.dart';
import '../deeplink/share_links.dart';

class NotificationDeepLinkTarget {
  final String? internalPath;
  final Uri? externalUri;

  const NotificationDeepLinkTarget._({this.internalPath, this.externalUri});

  const NotificationDeepLinkTarget.internal(String path)
    : this._(internalPath: path);

  const NotificationDeepLinkTarget.external(Uri uri) : this._(externalUri: uri);
}

abstract final class NotificationDeepLinkResolver {
  static const Set<String> _storeHosts = {
    'leximega.store',
    'www.leximega.store',
  };

  static NotificationDeepLinkTarget? resolve({
    required String openMode,
    required String deepLink,
  }) {
    final mode = openMode.trim().toLowerCase();
    final value = deepLink.trim();

    switch (mode) {
      case 'home':
        return const NotificationDeepLinkTarget.internal(AppRoutePaths.home);
      case 'notifications':
        return const NotificationDeepLinkTarget.internal(
          AppRoutePaths.notifications,
        );
      case 'deals':
        return const NotificationDeepLinkTarget.internal(AppRoutePaths.deals);
      case 'product':
        final productId = _positiveInt(value);
        if (productId != null) {
          return NotificationDeepLinkTarget.internal('/product/$productId');
        }
        break;
      case 'category':
        final categoryId = _positiveInt(value);
        if (categoryId != null) {
          return NotificationDeepLinkTarget.internal(
            AppRoutePaths.categoryProducts(categoryId),
          );
        }
        break;
    }

    final uri = Uri.tryParse(value);
    if (uri == null) {
      return null;
    }

    if (uri.scheme.isEmpty && value.startsWith('/')) {
      return _resolveStoreUri(uri) ??
          NotificationDeepLinkTarget.internal(value);
    }

    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return null;
    }

    if (_storeHosts.contains(uri.host.toLowerCase())) {
      final storeTarget = _resolveStoreUri(uri);
      if (storeTarget != null) {
        return storeTarget;
      }
    }

    return NotificationDeepLinkTarget.external(uri);
  }

  static NotificationDeepLinkTarget? _resolveStoreUri(Uri uri) {
    final shareTarget = ShareLinks.parseUri(uri);
    if (shareTarget != null) {
      final path = ShareLinks.resolveInAppPath(shareTarget);
      if (path != null && path.isNotEmpty) {
        return NotificationDeepLinkTarget.internal(
          _withQuery(path, uri.queryParameters),
        );
      }
    }

    final productRef = ShareLinks.parseProductSlug(uri);
    if (productRef != null && productRef.isNotEmpty) {
      final path = Uri(
        path:
            '/${ShareLinks.productSegment}/${Uri.encodeComponent(productRef)}',
        queryParameters: uri.queryParameters.isEmpty
            ? null
            : uri.queryParameters,
      ).toString();
      return NotificationDeepLinkTarget.internal(path);
    }

    return null;
  }

  static String _withQuery(String path, Map<String, String> queryParameters) {
    if (queryParameters.isEmpty) {
      return path;
    }
    return Uri(path: path, queryParameters: queryParameters).toString();
  }

  static int? _positiveInt(String value) {
    final parsed = int.tryParse(value);
    return parsed != null && parsed > 0 ? parsed : null;
  }
}
