import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_identity.dart';
import 'official_sources_screen.dart';

class AppInfoScreen extends StatefulWidget {
  const AppInfoScreen({super.key});
  @override
  State<AppInfoScreen> createState() => _AppInfoScreenState();
}

class _AppInfoScreenState extends State<AppInfoScreen> {
  String version = 'Sürüm bilgisi okunuyor…';
  @override
  void initState() {
    super.initState();
    loadVersion();
  }

  Future<void> loadVersion() async {
    try {
      final info = await const MethodChannel('kaymakam/app_info')
          .invokeMapMethod<String, String>('read');
      if (mounted) {
        setState(
          () => version = info?['version'] != null && info?['build'] != null
              ? 'Sürüm ${info!['version']} · Derleme ${info['build']}'
              : 'Sürüm bilgisi alınamadı.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => version = 'Bu platformda sürüm bilgisi alınamadı.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Uygulama hakkında')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(appName, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(version),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          icon: const Icon(Icons.policy_outlined),
          label: const Text('Resmî kaynaklar'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const OfficialSourcesScreen(),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Bağımsız çalışma uygulaması',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(governmentDisclaimer),
        const SizedBox(height: 24),
        const Text(
          'Verilerin ve gizliliğin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Çalışma geçmişi, cevaplar, kayıtlı sorular ve tercihler cihazda saklanır. Uygulama hesabı ve bulut senkronizasyonu yoktur. Reklam veya analitik SDK’sı bulunmaz.',
        ),
        const SizedBox(height: 12),
        const Text(
          'Satın alma ve geri yükleme sırasında Google Play satın alma belirteci doğrulama için sunucumuza ve Google Play’e iletilir. Sunucuda belirtecin özeti ve işlem durumu tutulur; uygulama Google hesabının e-postasını, şifresini veya kart bilgisini almaz. Geri yükleme aynı Google Play hesabı üzerinden yapılır; çalışma geçmişini geri getirmez.',
        ),
        const SizedBox(height: 12),
        const Text(
          'Android otomatik yedekleme ve cihaz aktarımı bu sürümde kapatılmıştır. Verilerim ve yedekleme menüsünden kendi yedeğini alabilirsin. Yedek dosyası şifrelenmez; dosya seçicide bulut konumu seçersen o hizmete yüklenebilir. Uygulamayı kaldırmak veya verilerini temizlemek yerel kayıtları silebilir.',
        ),
        const SizedBox(height: 12),
        const Text('Yayıncı: Serena Ed-Tech'),
        const SizedBox(height: 8),
        const SelectableText('Destek: fevziucak.dev@gmail.com'),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.privacy_tip_outlined),
          label: const Text('Gizlilik politikası'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const PrivacyPolicyScreen(),
            ),
          ),
        ),
        TextButton.icon(
          icon: const Icon(Icons.copy_outlined),
          label: const Text('Destek e-postasını kopyala'),
          onPressed: () async {
            await Clipboard.setData(
              const ClipboardData(text: 'fevziucak.dev@gmail.com'),
            );
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Destek e-postası kopyalandı.')),
            );
          },
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () =>
              showLicensePage(context: context, applicationName: appName),
          child: const Text('Açık kaynak lisansları'),
        ),
      ],
    ),
  );
}

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late final Future<String> policy = rootBundle.loadString(
    'assets/legal/privacy-tr.txt',
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gizlilik politikası')),
    body: FutureBuilder<String>(
      future: policy,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: SelectableText(
              'Politika açılamadı. Destek: fevziucak.dev@gmail.com',
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SelectableText(
            snapshot.data!,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(height: 1.55),
          ),
        );
      },
    ),
  );
}
