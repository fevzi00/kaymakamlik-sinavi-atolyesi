import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _modeLabels = {
  'quiz': 'Çoktan seçmeli',
  'trueFalse': 'Doğru / yanlış',
  'fillBlank': 'Boşluk doldurma',
  'flashcard': 'Bilgi kartları',
  'recall': 'Önce Hatırla',
  'compass': 'Karar Pusulası',
  'comparison': 'İki Yargı',
};

class ContentPackagesScreen extends StatefulWidget {
  final ExamDatabase db;
  final Future<String?> Function()? chooseFile;
  final MobileContentPackage Function(String)? parsePackage;
  const ContentPackagesScreen({
    super.key,
    required this.db,
    this.chooseFile,
    this.parsePackage,
  });
  @override
  State<ContentPackagesScreen> createState() => _ContentPackagesScreenState();
}

class _ContentPackagesScreenState extends State<ContentPackagesScreen> {
  late final store = MobileContentPackageStore(widget.db);
  MobileContentPackage? pack;
  ContentPackageChanges? preview;
  List<ContentPackageInstallation> installed = [];
  bool busy = false;
  String? message;
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    try {
      final result = await store.installations();
      if (mounted) setState(() => installed = result);
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Yüklü paketler okunamadı. Yeniden dene.');
      }
    }
  }

  Future<String?> readFile() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Mobil içerik JSON',
          extensions: ['json'],
          mimeTypes: ['application/json'],
          uniformTypeIdentifiers: ['public.json'],
        ),
      ],
    );
    if (file == null) return null;
    if (await file.length() > mobilePackageMaxBytes) {
      throw const FormatException('Paket en fazla 8 MB olabilir.');
    }
    return utf8.decode(await file.readAsBytes());
  }

  Future<void> select(Future<String?> Function() read) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
      pack = null;
      preview = null;
    });
    try {
      final raw = await read();
      if (raw == null || raw.trim().isEmpty) {
        if (mounted) setState(() => message = 'Dosya seçilmedi veya pano boş.');
        return;
      }
      final parsed = (widget.parsePackage ?? MobileContentPackage.parse)(raw);
      final changes = await store.preview(parsed);
      if (mounted) {
        setState(() {
          pack = parsed;
          preview = changes;
        });
      }
    } on FormatException catch (e) {
      if (mounted) setState(() => message = e.message.toString());
    } catch (_) {
      if (mounted) {
        setState(
          () => message =
              'Paket okunamadı. Panelden indirilen JSON dosyasını seç.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> apply() async {
    if (busy || pack == null || preview == null) return;
    final incoming = pack!, expected = preview!;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final result = await store.install(
        incoming,
        expectedInstalledVersion: expected.installedVersion,
      );
      if (mounted) {
        setState(() {
          message = result.alreadyInstalled
              ? 'Bu paket zaten yüklü; değişiklik yapılmadı.'
              : 'v${incoming.version} yüklendi. ${result.added} yeni, ${result.updated} güncellenen, ${result.removed} havuzdan çıkarılan içerik. Çalışma geçmişin korundu.';
          pack = null;
          preview = null;
        });
      }
      await refresh();
    } on FormatException catch (e) {
      if (mounted) setState(() => message = e.message.toString());
    } catch (_) {
      if (mounted) {
        setState(
          () => message =
              'Paket yüklenemedi. İşlem geri alındı; mevcut verilerin korundu.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), c = t.colorScheme;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('İçerik paketleri')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Onaylı içerikleri\nçalışma defterine ekle.',
                    style: t.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Admin paneli → Mobil aktarım bölümünden indirdiğin JSON dosyasını seç. Önce değişiklikleri incele, ardından yükle. İnternet veya ücretli API gerekmez.',
                    style: TextStyle(color: c.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: busy
                            ? null
                            : () => select(widget.chooseFile ?? readFile),
                        icon: const Icon(Icons.file_open_outlined),
                        label: const Text('Dosya seç'),
                      ),
                      OutlinedButton.icon(
                        onPressed: busy
                            ? null
                            : () => select(
                                () async => (await Clipboard.getData(
                                  Clipboard.kTextPlain,
                                ))?.text,
                              ),
                        icon: const Icon(Icons.content_paste),
                        label: const Text('Panodan al'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Bu ekran yerel geliştirme aktarımı içindir; Store veya bulut yayını yapmaz. Dosya bütünlük kontrolü yayıncı imzası değildir. Yalnız kendi panelinden aldığın paketi yükle.',
                    style: t.textTheme.bodySmall,
                  ),
                  if (busy) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    const Text('Paket kontrol ediliyor…'),
                  ],
                  if (message != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(message!, style: TextStyle(color: c.primary)),
                    ),
                  ],
                  if (pack != null && preview != null) ...[
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Yükleme önizlemesi',
                              style: t.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Sürüm ${pack!.version} · ${pack!.items.length} içerik',
                            ),
                            Text(
                              'Yeni: ${preview!.added} · Güncellenen: ${preview!.updated}\nDeğişmeyen: ${preview!.unchanged} · Çıkarılan: ${preview!.removed}',
                            ),
                            const SizedBox(height: 12),
                            for (final mode in pack!.countsByMode.entries)
                              Text('${_modeLabels[mode.key]}: ${mode.value}'),
                            if (pack!.premiumCount > 0) ...[
                              const SizedBox(height: 12),
                              Text(
                                '${pack!.premiumCount} premium içerik aktarılacak; erişim doğrulanana kadar çalışma havuzunda kilitli kalacak. Paket yüklemek satın alma hakkı sağlamaz.',
                              ),
                            ],
                            const SizedBox(height: 12),
                            const Text(
                              'Bu sürüm yalnız aynı paketin içeriğini günceller. Çıkarılan sorular aktif havuzdan kalkar; eski cevap kayıtların, işaretlerin ve çalışma puanların silinmez. Devam eden çalışmada eski soru metni korunabilir.',
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: busy ? null : apply,
                              child: Text(
                                preview!.alreadyInstalled
                                    ? 'Yüklü paketi doğrula'
                                    : 'Paketi yükle',
                              ),
                            ),
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => setState(() {
                                      pack = null;
                                      preview = null;
                                    }),
                              child: const Text('Vazgeç'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text('Yüklü paketler', style: t.textTheme.titleLarge),
                  if (installed.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Henüz bir mobil yayın paketi yüklenmedi.'),
                    ),
                  for (final item in installed)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.inventory_2_outlined),
                        title: Text(
                          'Sürüm ${item.version} · ${item.itemCount} içerik',
                        ),
                        subtitle: Text(
                          '${item.packageId}\n${item.installedAt.substring(0, 10)}',
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  TextButton(
                    onPressed: busy ? null : refresh,
                    child: const Text('Listeyi yenile'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
