import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/shared/services/share_service.dart';

void main() {
  test('discovery tab link keeps title and key in the query', () {
    final uri = ShareService.instance.buildDiscoveryTabUri(
      tabId: 5,
      title: 'عروض الموسم',
      key: 'weekly_offers',
    );
    expect(uri.path, '/s/d/5');
    expect(uri.queryParameters['title'], 'عروض الموسم');
    expect(uri.queryParameters['key'], 'weekly_offers');
  });

  test('discovery tab link without title has no query', () {
    final uri = ShareService.instance.buildDiscoveryTabUri(tabId: 7, title: '');
    expect(uri.hasQuery, isFalse);
  });
}
