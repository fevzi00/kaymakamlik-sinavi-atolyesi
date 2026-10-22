enum TextMatch {
  exact,
  alias,
  accentInsensitive,
  typo,
  none;

  bool get isCorrect => this != TextMatch.none;
}

class TurkishTextNormalizer {
  const TurkishTextNormalizer();

  String normalize(String text) {
    if (text.isEmpty) return '';
    String s = text;
    s = s.replaceAll('İ', 'i');
    s = s.replaceAll('I', 'ı');
    s = s.toLowerCase();
    
    // birleşik noktalı i
    s = s.replaceAll('i\u0307', 'i');
    
    // punctuation to space
    s = s.replaceAll(RegExp(r'[\-\;]'), ' ');
    // remove punctuation
    s = s.replaceAll(RegExp(r'[’‘".,!()' + "'" + r']'), '');
    
    s = s.trim().replaceAll(RegExp(r'\s+'), ' ');
    return s;
  }

  String fold(String text) {
    String n = normalize(text);
    return n
        .replaceAll('ı', 'i')
        .replaceAll('ş', 's')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c')
        .replaceAll('â', 'a')
        .replaceAll('û', 'u')
        .replaceAll('î', 'i');
  }
}

class TextMatcher {
  const TextMatcher();

  int _levenshtein(String a, String b) {
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    
    var v0 = List<int>.generate(b.length + 1, (i) => i);
    var v1 = List<int>.filled(b.length + 1, 0);

    for (var i = 0; i < a.length; i++) {
      v1[0] = i + 1;
      for (var j = 0; j < b.length; j++) {
        var cost = (a[i] == b[j]) ? 0 : 1;
        v1[j + 1] = _min3(v1[j] + 1, v0[j + 1] + 1, v0[j] + cost);
      }
      for (var j = 0; j < v0.length; j++) {
        v0[j] = v1[j];
      }
    }
    return v1[b.length];
  }

  int _min3(int a, int b, int c) {
    return (a < b) ? (a < c ? a : c) : (b < c ? b : c);
  }

  TextMatch match(String input, List<String> accepted, {bool allowTypo = false}) {
    if (input.trim().isEmpty || accepted.isEmpty) return TextMatch.none;
    
    const normalizer = TurkishTextNormalizer();
    final normInput = normalizer.normalize(input);
    
    // 1. Exact match against first (primary) answer
    if (normInput == normalizer.normalize(accepted.first)) return TextMatch.exact;
    
    // 2. Alias match against remaining answers
    for (int i = 1; i < accepted.length; i++) {
      if (normInput == normalizer.normalize(accepted[i])) return TextMatch.alias;
    }
    
    // 3. Accent insensitive match
    final foldInput = normalizer.fold(input);
    for (final ans in accepted) {
      if (foldInput == normalizer.fold(ans)) return TextMatch.accentInsensitive;
    }
    
    // 4. Typo match (if allowed and word is long enough)
    if (allowTypo && foldInput.length > 4) {
      for (final ans in accepted) {
        final foldAns = normalizer.fold(ans);
        if (foldAns.length > 4) {
          final dist = _levenshtein(foldInput, foldAns);
          if (dist == 1) return TextMatch.typo;
        }
      }
    }
    
    return TextMatch.none;
  }
}
