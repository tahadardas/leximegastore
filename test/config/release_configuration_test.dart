import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/core/logging/logging_config.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('crash reports carry the version that pubspec builds', () {
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(_read('pubspec.yaml'))!.group(1);

    expect(LoggingConfig.appVersion, version);
  });

  test('release builds do not hard-code another version', () {
    for (final path in [
      'scripts/build-release-artifacts.ps1',
      '.github/workflows/flutter_ci.yml',
    ]) {
      expect(
        _read(path),
        isNot(contains(RegExp(r'APP_VERSION=\d'))),
        reason: path,
      );
    }
  });

  test('iOS explains why the photo library is opened', () {
    expect(
      _read('ios/Runner/Info.plist'),
      contains('<key>NSPhotoLibraryUsageDescription</key>'),
    );
  });

  test('Android backups leave out secure storage and nothing else', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );

    // Encrypted values cannot be read after a restore; the cart and wishlist
    // must still come back.
    for (final entry in {
      'backup_rules': 1,
      'data_extraction_rules': 2,
    }.entries) {
      final xml = _read('android/app/src/main/res/xml/${entry.key}.xml');
      for (final file in ['FlutterSecureStorage', 'FlutterSecureKeyStorage']) {
        expect(
          RegExp(
            '<exclude domain="sharedpref" path="$file.xml"',
          ).allMatches(xml),
          hasLength(entry.value),
          reason: '${entry.key} $file',
        );
      }
      expect(RegExp('<exclude ').allMatches(xml), hasLength(2 * entry.value));
    }
  });

  test('signing certificates cannot be committed by accident', () {
    expect(_read('.gitignore').split(RegExp(r'\r?\n')), contains('*.der'));
  });
}
