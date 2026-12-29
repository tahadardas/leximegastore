import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/shared/widgets/whatsapp_fab.dart';

void main() {
  test('valid international numbers are normalised', () {
    expect(normalizeWhatsappNumber('+963 980 875 162'), '963980875162');
    expect(normalizeWhatsappNumber('00963-980-875-162'), '963980875162');
    expect(normalizeWhatsappNumber('963980875162'), '963980875162');
  });

  test('unusable values fall back instead of opening a wrong chat', () {
    expect(normalizeWhatsappNumber(null), isNull);
    expect(normalizeWhatsappNumber(''), isNull);
    expect(normalizeWhatsappNumber('0980875162'), isNull, reason: 'no country');
    expect(normalizeWhatsappNumber('abc123'), isNull);
    expect(normalizeWhatsappNumber('https://evil.example'), isNull);
    expect(normalizeWhatsappNumber('+12'), isNull);
    expect(normalizeWhatsappNumber('+1234567890123456'), isNull);
  });

  test('the chat link is built from digits only', () {
    expect(
      WhatsAppFab.chatUriFor(kApprovedWhatsappNumber).toString(),
      'https://wa.me/963980875162',
    );
  });
}
