import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class SourceLink extends StatelessWidget {
  final String title;
  final String? detail;
  final Uri uri;
  const SourceLink({
    super.key,
    required this.title,
    required this.uri,
    this.detail,
  });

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
