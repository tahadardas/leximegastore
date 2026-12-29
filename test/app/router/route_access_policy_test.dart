import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/app/router/app_routes.dart';
import 'package:lexi_mega_store/app/router/route_access_policy.dart';

void main() {
  test('protects admin routes and the API diagnostic page', () {
    expect(RouteAccessPolicy.requiresAdmin(AppRoutePaths.adminDashboard), true);
    expect(RouteAccessPolicy.requiresAdmin(AppRoutePaths.debugApi), true);
  });

  test('keeps customer routes outside the admin guard', () {
    expect(RouteAccessPolicy.requiresAdmin(AppRoutePaths.home), false);
    expect(RouteAccessPolicy.requiresAdmin(AppRoutePaths.products), false);
  });

  test('keeps public catalogue deep links open while auth initializes', () {
    expect(
      RouteAccessPolicy.canOpenWhileAuthInitializing('/s/p/40779'),
      isTrue,
    );
    expect(
      RouteAccessPolicy.canOpenWhileAuthInitializing('/product/40779'),
      isTrue,
    );
    expect(
      RouteAccessPolicy.canOpenWhileAuthInitializing(
        '/categories/1361/products',
      ),
      isTrue,
    );
  });

  test('does not expose private routes while auth initializes', () {
    expect(
      RouteAccessPolicy.canOpenWhileAuthInitializing(
        AppRoutePaths.adminDashboard,
      ),
      isFalse,
    );
    expect(
      RouteAccessPolicy.canOpenWhileAuthInitializing('/orders/40779'),
      isFalse,
    );
  });
}
