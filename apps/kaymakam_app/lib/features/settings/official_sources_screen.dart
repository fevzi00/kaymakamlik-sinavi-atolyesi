import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:learning_engine/learning_engine.dart';
import 'package:url_launcher/url_launcher.dart';

const governmentDisclaimer =
    'Kaymakamlık Sınavı Atölyesi, Serena Ed-Tech tarafından geliştirilen bağımsız bir eğitim uygulamasıdır. ÖSYM, İçişleri Bakanlığı veya başka bir kamu kurumunu temsil etmez; bu kurumlarla bağlantılı değildir. Resmî başvuru veya kamu hizmeti sunmaz.';

// A directory for checking official information, not a claim that each exercise
// was authored by these institutions. Original item references remain separate.
const officialSources = <({String title, String scope, String url})>[
  (
    title: 'ÖSYM',
    scope: 'Sınav duyuruları, kılavuzlar ve takvim.',
    url: 'https://www.osym.gov.tr/',
  ),
  (
    title: 'Anayasa Mahkemesi · Anayasa',
    scope: 'Anayasa Hukuku ve idarenin anayasal temelleri.',
    url: 'https://anayasa.gov.tr/tr/mevzuat/anayasa/',
  ),
  (
    title: 'Adalet Bakanlığı · UYAP Mevzuat',
    scope: 'İdare Hukuku, Türkiye’nin İdari Yapısı ve Mahalli İdareler: kanun ve içtihat arama.',
    url: 'https://mevzuat.adalet.gov.tr/',
  ),
  (
    title: 'TÜİK',
    scope: 'Türkiye’nin sosyoekonomik yapısı: nüfus, işgücü, gelir ve millî hesaplar. Verinin referans yılına dikkat et.',
    url: 'https://www.tuik.gov.tr/',
  ),
  (
    title: 'TCMB',
    scope: 'Ekonomi: para politikası, enflasyon, ekonomik kavramlar ve istatistikler.',
    url: 'https://www.tcmb.gov.tr/',
  ),
  (
    title: 'Strateji ve Bütçe Başkanlığı · Kalkınma planları',
    scope: 'Kalkınma planları ve Türkiye’nin sosyoekonomik yapısı; hedefler gerçekleşmiş sonuç değildir.',
    url: 'https://www.sbb.gov.tr/kalkinma_planlari/',
  ),
  (
    title: 'MSB · Millî Mücadele Dönemi',
    scope:
        'Atatürk İlkeleri ve İnkılap Tarihi için tarihsel bilgi ve kronoloji.',
    url: 'https://ata.msb.gov.tr/Sayfa/SayfaGoster/milli-mucadele-donemi',
  ),
  (
    title: 'AİHM · Avrupa İnsan Hakları Sözleşmesi',
    scope: 'Demokratikleşme ve İnsan Hakları: Türkçe sözleşme metni (PDF).',
    url: 'https://www.echr.coe.int/documents/d/echr/convention_tur',
  ),
  (
    title: 'Türkiye İnsan Hakları ve Eşitlik Kurumu',
    scope: 'İnsan hakları, ayrımcılıkla mücadele ve başvuru bilgileri.',
    url: 'https://www.tihek.gov.tr/',
  ),
  (
    title: 'Kişisel Verileri Koruma Kurumu',
    scope: 'Kişisel verilerin korunması, mevzuat ve Kurul kararları.',
    url: 'https://www.kvkk.gov.tr/',
  ),
];

/// Only public educational/institutional HTTPS links from item metadata.
/// Never launch local PDF paths, custom schemes or credential-bearing URLs.
List<Uri> sourceLinks(String? location) =>
    RegExp(r'https://[^\s<>"“”]+')
        .allMatches(location ?? '')
        .map((match) => Uri.tryParse(match.group(0)!))
        .whereType<Uri>()
        .where(
          (uri) =>
              uri.scheme == 'https' &&
              uri.userInfo.isEmpty &&
              (!uri.hasPort || uri.port == 443) &&
              [
                'gov.tr',
                'bel.tr',
                'coe.int',
                'openstax.org',
                'archives.gov',
                'parliament.uk',
              ].any((host) => uri.host == host || uri.host.endsWith('.$host')),
        )
        .toSet()
        .toList();

class OfficialSourcesButton extends StatelessWidget {
  final SessionTask? task;
  const OfficialSourcesButton({super.key, this.task});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Resmî kaynaklar',
    icon: const Icon(Icons.policy_outlined),
    onPressed: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OfficialSourcesScreen(task: task),
      ),
    ),
  );
}

class OfficialSourcesScreen extends StatelessWidget {
  final SessionTask? task;
  const OfficialSourcesScreen({super.key, this.task});

  @override
  Widget build(BuildContext context) {
    final links = sourceLinks(task?.sourceLocation);
    return Scaffold(
      appBar: AppBar(title: const Text('Resmî kaynaklar')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Bağımsız eğitim uygulaması',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(governmentDisclaimer),
          const SizedBox(height: 16),
          const Text(
            'Sorular ve açıklamalar eğitim amaçlıdır; kurumların resmî açıklaması değildir. Güncel sınav koşulları, mevzuat ve veriler için aşağıdaki kurumları kullan. Bağlantılar tarayıcıda açılır ve internet gerektirir.',
          ),
          if (task case final entry?) ...[
            const SizedBox(height: 24),
            Text(
              'Bu sorunun kaynak kaydı',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (entry.sourceTitle?.isNotEmpty == true) Text(entry.sourceTitle!),
            if (entry.sourceReference?.isNotEmpty == true)
              SelectableText(entry.sourceReference!),
            for (final uri in links)
              _SourceLink(title: 'Sorunun dayanak bağlantısı', uri: uri),
            if (links.isEmpty)
              const Text(
                'Bu kayıtta doğrudan açılabilir bir kaynak bağlantısı bulunmuyor. Aşağıdaki rehber, soruya özel doğrulama yapıldığı anlamına gelmez.',
              ),
          ],
          const SizedBox(height: 24),
          Text(
            'Konulara göre resmî kaynak rehberi',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final source in officialSources) ...[
            _SourceLink(
              title: source.title,
              detail: source.scope,
              uri: Uri.parse(source.url),
            ),
            const Divider(),
          ],
        ],
      ),
    );
  }
}

class _SourceLink extends StatelessWidget {
  final String title;
  final String? detail;
  final Uri uri;
  const _SourceLink({required this.title, required this.uri, this.detail});

  Future<void> open(BuildContext context) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Keep the readable URL and copy action available when no browser opens.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Tarayıcı açılamadı. Bağlantıyı kopyalayıp tarayıcında açabilirsin.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        if (detail != null) Text(detail!),
        const SizedBox(height: 6),
        SelectableText(
          uri.toString(),
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: () => open(context),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('Kaynağı aç'),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: uri.toString()));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kaynak bağlantısı kopyalandı.'),
                  ),
                );
              },
              icon: const Icon(Icons.copy_outlined, size: 18),
              label: const Text('Kopyala'),
            ),
          ],
        ),
      ],
    ),
  );
}
