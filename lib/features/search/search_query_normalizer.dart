String sanitizeSearchDisplayText(String raw) {
  return raw.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String normalizeSearchQueryKey(String raw) {
  final cleaned = sanitizeSearchDisplayText(raw).toLowerCase();
  if (cleaned.isEmpty) {
    return '';
  }

  final withoutArabicMarks = cleaned
      .replaceAll(RegExp('[\u0610-\u061A]'), '')
      .replaceAll(RegExp('[\u064B-\u065F]'), '')
      .replaceAll(RegExp('[\u0670]'), '')
      .replaceAll(RegExp('[\u06D6-\u06ED]'), '')
      .replaceAll('ـ', '');

  return withoutArabicMarks
      .replaceAll(RegExp('[\u0300-\u036f]'), '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// Returns a small, deterministic set of server-query alternatives for common
/// Arabic keyboard/spelling variants. Alternatives are only intended as a
/// fallback after the original query returns no results.
List<String> buildSearchQueryCandidates(String raw) {
  final original = sanitizeSearchDisplayText(raw);
  if (original.isEmpty) {
    return const <String>[];
  }

  final candidates = <String>{original};
  final tokens = original.split(' ');

  void addWithToken(int index, String replacement) {
    final copy = List<String>.from(tokens);
    copy[index] = replacement;
    candidates.add(copy.join(' '));
  }

  for (var index = 0; index < tokens.length; index++) {
    final token = tokens[index];
    if (token.length < 2) {
      continue;
    }
    if (token.endsWith('ه')) {
      addWithToken(index, '${token.substring(0, token.length - 1)}ة');
    } else if (token.endsWith('ة')) {
      addWithToken(index, '${token.substring(0, token.length - 1)}ه');
    }
    if (token.endsWith('ى')) {
      addWithToken(index, '${token.substring(0, token.length - 1)}ي');
    } else if (token.endsWith('ي')) {
      addWithToken(index, '${token.substring(0, token.length - 1)}ى');
    }
  }

  return candidates.toList(growable: false);
}
