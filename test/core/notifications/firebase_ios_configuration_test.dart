import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/firebase_options.dart';

void main() {
  const expectedBundleId = 'com.exa.lexiMegaStore';
  const expectedAppId = '1:753453474251:ios:6694443caefb38b0f4d64e';

  test('Dart Firebase options match the iOS Runner bundle', () {
    expect(DefaultFirebaseOptions.ios.iosBundleId, expectedBundleId);
    expect(DefaultFirebaseOptions.ios.appId, expectedAppId);
  });

  test('GoogleService-Info matches the registered Firebase iOS app', () {
    final plist = File(
      'ios/Runner/GoogleService-Info.plist',
    ).readAsStringSync();

    expect(plist, contains('<string>$expectedBundleId</string>'));
    expect(plist, contains('<string>$expectedAppId</string>'));
  });
}
