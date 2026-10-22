import 'package:data_layer/data_layer.dart';
import 'package:flutter/services.dart';

/// Install the reviewed snapshot included with this app update. Newer manual
/// imports win; the shared installer keeps all learner records and other packs.
class BundledContent {
  static const assetPath = 'assets/content/approved-kaymakam.json';
  static Future<ContentPackageChanges?> install(
    ExamDatabase db, {
    String? raw,
  }) async {
    final pack = MobileContentPackage.parse(
      raw ?? await rootBundle.loadString(assetPath),
    );
    final store = MobileContentPackageStore(db);
    final installed = (await store.installations())
        .where((i) => i.packageId == pack.packageId)
        .firstOrNull;
    if (installed != null && installed.version > pack.version) return null;
    final preview = await store.preview(pack);
    if (preview.alreadyInstalled) return preview;
    return store.install(
      pack,
      expectedInstalledVersion: preview.installedVersion,
    );
  }
}
