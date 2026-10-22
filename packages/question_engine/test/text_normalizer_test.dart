import 'package:question_engine/question_engine.dart';
import 'package:test/test.dart';

/// Spike S3: Türkçe normalleştirme vaka tablosu (>= 100 vaka).
void main() {
  const normalizer = TurkishTextNormalizer();
  const matcher = TextMatcher();

  group('normalize: büyük/küçük harf (Türkçe kuralları)', () {
    const cases = <String, String>{
      'ISPARTA': 'ısparta',
      'İSTANBUL': 'istanbul',
      'Isparta': 'ısparta',
      'İzmir': 'izmir',
      'DIYARBAKIR': 'dıyarbakır',
      'DİYARBAKIR': 'diyarbakır',
      'Çanakkale': 'çanakkale',
      'ÇANKIRI': 'çankırı',
      'Ğ': 'ğ',
      'ŞANLIURFA': 'şanlıurfa',
      'Şanlıurfa': 'şanlıurfa',
      'ÖZEL İDARE': 'özel idare',
      'Özel İdare': 'özel idare',
      'ÜNİTER DEVLET': 'üniter devlet',
      'Cumhuriyet': 'cumhuriyet',
      'CUMHURİYET': 'cumhuriyet',
      'CUMHURIYET': 'cumhurıyet',
      'Yargıtay': 'yargıtay',
      'YARGITAY': 'yargıtay',
      'Danıştay': 'danıştay',
      'DANIŞTAY': 'danıştay',
      'Sayıştay': 'sayıştay',
      'SAYIŞTAY': 'sayıştay',
      'Anayasa Mahkemesi': 'anayasa mahkemesi',
      'ANAYASA MAHKEMESİ': 'anayasa mahkemesi',
    };
    cases.forEach((input, expected) {
      test('"$input" → "$expected"', () {
        expect(normalizer.normalize(input), expected);
      });
    });

    test('birleşik noktalı i (i + U+0307) temizlenir', () {
      expect(normalizer.normalize('i\u0307stanbul'), 'istanbul');
    });
  });

  group('normalize: boşluk ve noktalama', () {
    const cases = <String, String>{
      '  vali  ': 'vali',
      'vali\t\tkaymakam': 'vali kaymakam',
      'vali\nkaymakam': 'vali kaymakam',
      'vali,': 'vali',
      '"vali"': 'vali',
      'vali.': 'vali',
      '(vali)': 'vali',
      'vali;kaymakam': 'vali kaymakam',
      "Yargıtay'ın": 'yargıtayın',
      'Yargıtay’ın': 'yargıtayın',
      'Yargıtay‘ın': 'yargıtayın',
      'idari-yargı': 'idari yargı',
      'İdari - Yargı': 'idari yargı',
      'm. 123': 'm 123',
      '1982 Anayasası': '1982 anayasası',
      'TBMM!': 'tbmm',
      '': '',
      '   ': '',
      '...': '',
    };
    cases.forEach((input, expected) {
      test('"$input" → "$expected"', () {
        expect(normalizer.normalize(input), expected);
      });
    });
  });

  group('fold: aksan katlama', () {
    const cases = <String, String>{
      'Sayıştay': 'sayistay',
      'SAYIŞTAY': 'sayistay',
      'Danıştay': 'danistay',
      'Yargıtay': 'yargitay',
      'Çanakkale': 'canakkale',
      'Şanlıurfa': 'sanliurfa',
      'Öğrenci': 'ogrenci',
      'Ünite': 'unite',
      'Ğ': 'g',
      'İdare': 'idare',
      'ISPARTA': 'isparta',
      'Isparta': 'isparta',
      'âmâ': 'ama',
      'hükûmet': 'hukumet',
      'Hükümet': 'hukumet',
      'cumhurbaşkanı': 'cumhurbaskani',
      'Cumhurbaşkanlığı': 'cumhurbaskanligi',
    };
    cases.forEach((input, expected) {
      test('"$input" → "$expected"', () {
        expect(normalizer.fold(input), expected);
      });
    });
  });

  group('match: katmanlar', () {
    test('tam eşleşme (büyük/küçük harf ve noktalama farkı)', () {
      expect(matcher.match('CUMHURİYET.', ['Cumhuriyet']), TextMatch.exact);
      expect(matcher.match('  Yargıtay ', ['yargıtay']), TextMatch.exact);
      expect(matcher.match('YARGITAY', ['Yargıtay']), TextMatch.exact);
    });

    test('kabul edilen alternatif cevap', () {
      expect(
        matcher.match('TBMM', ['Türkiye Büyük Millet Meclisi', 'TBMM']),
        TextMatch.alias,
      );
    });

    test('aksan farkı kabul edilir ama ayrı işaretlenir', () {
      expect(matcher.match('sayistay', ['Sayıştay']), TextMatch.accentInsensitive);
      expect(matcher.match('Danistay', ['Danıştay']), TextMatch.accentInsensitive);
      expect(matcher.match('isparta', ['Isparta']), TextMatch.accentInsensitive);
    });

    test('farklı kelime yanlıştır', () {
      expect(matcher.match('Yargıtay', ['Danıştay']), TextMatch.none);
      expect(matcher.match('vali', ['kaymakam']), TextMatch.none);
    });

    test('boş cevap ve boş kabul listesi yanlıştır', () {
      expect(matcher.match('', ['vali']), TextMatch.none);
      expect(matcher.match('   ', ['vali']), TextMatch.none);
      expect(matcher.match('vali', const <String>[]), TextMatch.none);
    });

    test('yazım toleransı varsayılan olarak kapalıdır', () {
      expect(matcher.match('Yargıtai', ['Yargıtay']), TextMatch.none);
      expect(matcher.match('Cumhuriyat', ['Cumhuriyet']), TextMatch.none);
    });

    test('yazım toleransı açıkken tek harf farkı kabul edilir', () {
      expect(
        matcher.match('Cumhuriyat', ['Cumhuriyet'], allowTypo: true),
        TextMatch.typo,
      );
      expect(
        matcher.match('Cumhuriyt', ['Cumhuriyet'], allowTypo: true),
        TextMatch.typo,
      );
      expect(
        matcher.match('Cumhuriyeet', ['Cumhuriyet'], allowTypo: true),
        TextMatch.typo,
      );
    });

    test('iki harf farkı toleransla da yanlıştır', () {
      expect(
        matcher.match('Cumhuriyxx', ['Cumhuriyet'], allowTypo: true),
        TextMatch.none,
      );
    });

    test('kısa cevaplarda tolerans uygulanmaz (anlam değişebilir)', () {
      expect(matcher.match('vali', ['Vala'], allowTypo: true), TextMatch.none);
      expect(matcher.match('m.12', ['m.13'], allowTypo: true), TextMatch.none);
    });

    test('anlam eşitliği çözülmez: eş anlamlı yalnızca alias ile kabul edilir',
        () {
      expect(matcher.match('il valisi', ['Vali']), TextMatch.none);
      expect(matcher.match('il valisi', ['Vali', 'il valisi']), TextMatch.alias);
    });
  });

  group('match: her kelime için büyük harf, küçük harf ve aksansız yazım', () {
    const words = [
      'Isparta', 'İstanbul', 'Çanakkale', 'Şanlıurfa', 'Diyarbakır',
      'Cumhuriyet', 'Yargıtay', 'Danıştay', 'Sayıştay', 'Anayasa',
      'Yasama', 'Yürütme', 'Yargı', 'Müdür', 'Vali',
      'Belediye', 'Büyükşehir', 'İl Özel İdaresi', 'Mülki İdare',
      'Hükümet', 'Cumhurbaşkanı', 'Meclis', 'Kanun', 'Yönetmelik',
      'Tüzük', 'Genelge', 'İdari İşlem', 'Yetki', 'Şekil', 'Sebep',
      'Konu', 'Maksat', 'Merkezden Yönetim', 'Yerinden Yönetim',
      'Vesayet', 'Hiyerarşi', 'Kamu Tüzel Kişisi', 'Mahalli İdare',
      'Köy', 'Mahalle',
    ];
    for (final word in words) {
      test('"$word"', () {
        final upper = word
            .replaceAll('i', 'İ')
            .replaceAll('ı', 'I')
            .toUpperCase();
        expect(matcher.match(upper, [word]).isCorrect, isTrue,
            reason: 'büyük harf: $upper');
        expect(matcher.match(word, [word]), TextMatch.exact);
        const normalizer = TurkishTextNormalizer();
        expect(matcher.match(normalizer.fold(word), [word]).isCorrect, isTrue,
            reason: 'aksansız yazım');
      });
    }
  });
}
