import 'package:flutter/material.dart';
import 'package:learning_engine/learning_engine.dart';

import 'package:study_ui/study_ui.dart' show sourceLinks, SourceLink;

export 'package:study_ui/study_ui.dart' show sourceLinks;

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
              SourceLink(title: 'Sorunun dayanak bağlantısı', uri: uri),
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
            SourceLink(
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
