import 'text_normalizer.dart';

/// Yazılı cevabın nasıl eşleştiği.
enum TextMatch {
  /// Normalleştirilince tam eşleşti.
  exact,

  /// Kabul edilen alternatif cevaplardan biriyle eşleşti.
  alias,

  /// Yalnızca aksan farkıyla eşleşti (kabul edilir, not düşülür).
  accentInsensitive,

  /// Tek harf yazım hatasıyla eşleşti (yalnızca görevde açıksa).
  typo,

  /// Eşleşmedi.
  none;

  /// Cevap doğru sayılır mı.
  bool get isCorrect => this != none;
}

/// Yazılı cevabı deterministik katmanlarla değerlendirir.
///
/// Anlam eşitliği çözülmeye çalışılmaz. Eşleşmeyen cevap yanlıştır. AI destekli
/// değerlendirme ileride ayrı bir strateji olarak eklenir.
final class TextMatcher {
  /// [normalizer] ve yazım toleransı eşiği yapılandırılır.
  const TextMatcher({
    this.normalizer = const TurkishTextNormalizer(),
    this.minLengthForTypo = 6,
  });

  /// Kullanılan normalleştirici.
  final TextNormalizer normalizer;

  /// Yazım toleransının uygulanacağı en kısa cevap uzunluğu.
  final int minLengthForTypo;

  /// [response], [accepted] cevaplarından biriyle eşleşiyor mu?
  ///
  /// [accepted] ilk elemanı ana cevaptır, kalanlar kabul edilen alternatiflerdir.
  /// [allowTypo] hukuk terimlerinde varsayılan olarak kapalıdır.
  TextMatch match(
    String response,
    List<String> accepted, {
    bool allowTypo = false,
  }) {
    if (accepted.isEmpty) return TextMatch.none;
    final normalizedResponse = normalizer.normalize(response);
    if (normalizedResponse.isEmpty) return TextMatch.none;

    final normalizedAccepted = accepted.map(normalizer.normalize).toList();
    if (normalizedAccepted[0] == normalizedResponse) return TextMatch.exact;
    if (normalizedAccepted.skip(1).contains(normalizedResponse)) {
      return TextMatch.alias;
    }

    final foldedResponse = normalizer.fold(response);
    if (accepted.any((a) => normalizer.fold(a) == foldedResponse)) {
      return TextMatch.accentInsensitive;
    }

    if (allowTypo &&
        foldedResponse.length >= minLengthForTypo &&
        accepted.any(
          (a) => _withinOneEdit(normalizer.fold(a), foldedResponse),
        )) {
      return TextMatch.typo;
    }
    return TextMatch.none;
  }

  /// İki metin arasındaki Levenshtein uzaklığı en fazla 1 mi?
  static bool _withinOneEdit(String a, String b) {
    if ((a.length - b.length).abs() > 1) return false;
    if (a == b) return true;
    final shorter = a.length <= b.length ? a : b;
    final longer = a.length <= b.length ? b : a;
    var i = 0;
    var j = 0;
    var edits = 0;
    while (i < shorter.length && j < longer.length) {
      if (shorter[i] == longer[j]) {
        i++;
        j++;
        continue;
      }
      edits++;
      if (edits > 1) return false;
      if (shorter.length == longer.length) {
        i++; // yer değiştirme
      }
      j++; // ekleme/silme
    }
    edits += (longer.length - j) + (shorter.length - i);
    return edits <= 1;
  }
}
