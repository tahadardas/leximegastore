import 'package:flutter_test/flutter_test.dart';
import 'package:lexi_mega_store/features/search/search_query_normalizer.dart';

void main() {
  group('Arabic search normalization', () {
    test('normalizes common Arabic letter and diacritic variants', () {
      expect(normalizeSearchQueryKey('  حَقِيبَة  '), 'حقيبه');
      expect(normalizeSearchQueryKey('إكسسوارات'), 'اكسسوارات');
      expect(normalizeSearchQueryKey('هدى'), 'هدي');
    });

    test('builds a ta marbuta fallback without losing the original query', () {
      expect(
        buildSearchQueryCandidates('حقيبه يد'),
        containsAll(<String>['حقيبه يد', 'حقيبة يد']),
      );
    });

    test('returns no candidates for blank input', () {
      expect(buildSearchQueryCandidates('   '), isEmpty);
    });
  });
}
