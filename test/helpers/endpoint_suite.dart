import 'package:flutter_test/flutter_test.dart';

/// Minimal endpoint tests — verifies endpoint path construction.
abstract class TestEndpoints {
  static const lexiV1 = '/wp-json/lexi/v1';
  static String authLogin() => '$lexiV1/auth/login';
  static String authRegister() => '$lexiV1/auth/register';
  static String authDeleteAccount() => '$lexiV1/auth/delete-account';
  static String products() => '$lexiV1/products';
  static String categories() => '$lexiV1/categories';
  static String quickOffers() => '$lexiV1/quick-offers';
  static String quickOffersVersion() => '$lexiV1/quick-offers/version';
  static String homeSections() => '$lexiV1/home/sections';
}

void endpointTests() {
  group('Endpoint paths', () {
    test('auth login path', () {
      expect(TestEndpoints.authLogin(), '/wp-json/lexi/v1/auth/login');
    });

    test('auth register path', () {
      expect(TestEndpoints.authRegister(), '/wp-json/lexi/v1/auth/register');
    });

    test('delete account path', () {
      expect(
        TestEndpoints.authDeleteAccount(),
        '/wp-json/lexi/v1/auth/delete-account',
      );
    });

    test('products path', () {
      expect(TestEndpoints.products(), '/wp-json/lexi/v1/products');
    });

    test('quick offers path', () {
      expect(TestEndpoints.quickOffers(), '/wp-json/lexi/v1/quick-offers');
    });

    test('quick offers version path', () {
      expect(
        TestEndpoints.quickOffersVersion(),
        '/wp-json/lexi/v1/quick-offers/version',
      );
    });

    test('home sections path', () {
      expect(TestEndpoints.homeSections(), '/wp-json/lexi/v1/home/sections');
    });
  });
}
