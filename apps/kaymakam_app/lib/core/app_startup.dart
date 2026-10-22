import 'package:data_layer/data_layer.dart';
import 'package:exam_engine/exam_engine.dart';
import 'package:flutter/material.dart';

import 'bundled_content.dart';

/// Never replace a failed content installation with demo data.
/// A usable existing bank can still open after a failed update.
Future<String?> prepareContent(
  ExamDatabase db, {
  Future<void> Function()? install,
}) async {
  String? notice;
  try {
    if (install != null) {
      await install();
    } else {
      await BundledContent.install(db);
    }
  } catch (_) {
    notice = 'Yeni içerik paketi yüklenemedi. Mevcut içeriklerinle devam edebilirsin. İçerik paketleri bölümünden yeniden yüklemeyi deneyebilirsin.';
  }
  final playable = await SessionBuilder(db)
      .buildSession(type: SessionType.mockQuiz, limit: 1);
  if (playable.isEmpty) throw StateError('Usable content unavailable');
  return notice;
}

class StartupGate extends StatefulWidget {
  final Future<Widget> Function() initialize;
  const StartupGate({super.key, required this.initialize});
  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  Widget? application;
  bool busy = true;
  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    setState(() => busy = true);
    try {
      final loaded = await widget.initialize();
      if (mounted) setState(() => application = loaded);
    } catch (_) {
      // Do not expose database paths, tokens or raw exception details.
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      application ??
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (busy) const CircularProgressIndicator(),
                    const SizedBox(height: 20),
                    Text(
                      busy
                          ? 'Çalışma defterin hazırlanıyor…'
                          : 'Uygulama başlatılamadı',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22),
                    ),
                    if (!busy) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'İçerik veya cihaz kayıtları okunamadı. Yeniden deneyebilirsin. '
                        'Bu işlem mevcut kayıtlarını silmez. Uygulamayı kaldırmadan önce çalışma yedeğini koru.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: start,
                        child: const Text('Yeniden dene'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
