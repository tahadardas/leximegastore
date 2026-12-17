import 'app_routes.dart';

abstract final class RouteAccessPolicy {
  static bool requiresAdmin(String path) {
    return path.startsWith('/admin') || path == AppRoutePaths.debugApi;
  }

  /// Public catalogue routes must remain reachable while the persisted auth
  /// session is still being restored. Cold-start deep links arrive before
  /// that asynchronous restore completes.
  static bool canOpenWhileAuthInitializing(String path) {
    final normalized = Uri.tryParse(path)?.path.trim() ?? '';
    if (normalized.isEmpty) {
      return false;
    }

    if (normalized == AppRoutePaths.home ||
        normalized == AppRoutePaths.products ||
        normalized == AppRoutePaths.categories ||
        normalized == AppRoutePaths.deals ||
        normalized == AppRoutePaths.search ||
        normalized == AppRoutePaths.searchResults) {
      return true;
    }

    return normalized.startsWith('/product/') ||
        normalized.startsWith('/categories/') ||
        normalized.startsWith('/brands/') ||
        normalized.startsWith('/discovery-tabs/') ||
        normalized.startsWith('/s/');
  }
}
