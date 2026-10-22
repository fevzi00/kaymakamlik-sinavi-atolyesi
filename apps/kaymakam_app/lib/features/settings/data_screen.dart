import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_selector/file_selector.dart';
import 'package:data_layer/data_layer.dart';

import '../../core/learner_identity.dart';
import '../../core/study_backup.dart';

class DataScreen extends StatefulWidget {
  final ExamDatabase db;
  const DataScreen({super.key, required this.db});
  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  bool busy = false;
  String? message;
  late final backup = StudyBackup(widget.db, LearnerIdentity.current);
  bool get exportSupported =>
      !kIsWeb &&
      [
        TargetPlatform.android,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.macOS,
      ].contains(defaultTargetPlatform);

  Future<void> export() async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final raw = await backup.export();
      if (!mounted) return;
      bool saved;
      if (defaultTargetPlatform == TargetPlatform.android) {
        saved =
            await const MethodChannel('kaymakam/study_backup')
                .invokeMethod<bool>('save', {'text': raw}) ??
            false;
      } else {
        final location = await getSaveLocation(
          suggestedName: 'kaymakam-calisma.json',
        );
        saved = location != null;
        if (location != null) {
          await XFile.fromData(
            Uint8List.fromList(utf8.encode(raw)),
            mimeType: 'application/json',
          ).saveTo(location.path);
        }
      }
      if (mounted) {
        setState(
          () => message = saved
              ? 'Çalışma yedeğin kaydedildi.'
              : 'Kaydetme iptal edildi.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Yedek kaydedilemedi. Yeniden dene.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> restore() async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Çalışma yedeği',
            extensions: ['json'],
            mimeTypes: ['application/json'],
            uniformTypeIdentifiers: ['public.json'],
          ),
        ],
      );
      if (file == null || !mounted) return;
      if (await file.length() > 20 * 1024 * 1024) {
        throw const FormatException('Yedek en fazla 20 MB olabilir.');
      }
      final raw = await file.readAsString();
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Yedek geri yüklensin mi?'),
          content: const Text(
            'Bu kullanıcıya ait mevcut ilerleme, kayıtlı kartlar ve çalışma geçmişi yedekteki durumla değiştirilecek. Son çalışmalarını korumak için önce güncel bir yedek al. Sorular değişmez.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Geri yükle'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await backup.restore(raw);
      if (mounted) setState(() => message = 'Çalışma yedeğin geri yüklendi.');
    } on FormatException catch (e) {
      if (mounted) setState(() => message = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => message = 'Yedek geri yüklenemedi. Mevcut kayıtların korundu.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Verilerim ve yedekleme')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Çalışmaların bu cihazda',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        const Text(
          'Bu sürüm çalışma geçmişini, ilerlemeni, günlük hedefini ve kaydettiğin soruları cihazdaki veritabanında tutar. Uygulamanın bulut senkronizasyonu ve ödeme bağlantısı etkin değildir.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Android otomatik yedekleme ve cihaz aktarımı kapalıdır; yedeğini bu ekrandan al. Uygulamayı kaldırmak veya cihaz verilerini temizlemek çalışma kayıtlarını kaybettirebilir. Yedek dosyası çalışma geçmişini içerir ve şifrelenmez; güvendiğin bir konumda sakla. Dosya seçicide bir bulut konumu seçersen dosya o hizmete kaydedilebilir.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Yedek; ilerleme, çalışma geçmişi, hedefler ve kaydedilmiş kartları kapsar. Soru bankası, tema tercihi, oturum anahtarları ve satın alma hakları dahil değildir. Geri yükleme yalnız aynı yerel kullanıcı kimliği için desteklenir; farklı cihaz veya mağaza kurulumu arasında hesap taşıma sağlamaz.',
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: busy || !exportSupported ? null : export,
          icon: const Icon(Icons.save_alt),
          label: const Text('Çalışma yedeği kaydet'),
        ),
        if (!exportSupported)
          const Text('Bu platformda yedek kaydetme henüz desteklenmiyor.'),
        OutlinedButton.icon(
          onPressed: busy ? null : restore,
          icon: const Icon(Icons.restore),
          label: const Text('Yedeği geri yükle'),
        ),
        if (busy) const Center(child: CircularProgressIndicator()),
        if (message != null) Semantics(liveRegion: true, child: Text(message!)),
      ],
    ),
  );
}
