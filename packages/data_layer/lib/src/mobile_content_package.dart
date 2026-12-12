import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import 'database.dart';
import 'content_exam.dart';

const mobilePackageFormat = 'mobile-content-package-v1';
const mobilePackageMaxBytes = 8 * 1024 * 1024;
const _modeKinds = {
  'quiz': 'single_choice',
  'compass': 'single_choice',
  'comparison': 'single_choice',
  'trueFalse': 'true_false',
  'fillBlank': 'fill_blank',
  'flashcard': 'flashcard',
  'recall': 'flashcard',
};

String canonicalContentJson(Object? value) {
  if (value is List) return '[${value.map(canonicalContentJson).join(',')}]';
  if (value is Map<String, dynamic>) {
    final keys = value.keys.toList()..sort();
    return '{${keys.map((k) => '${jsonEncode(k)}:${canonicalContentJson(value[k])}').join(',')}}';
  }
  return jsonEncode(value);
}

String mobileContentChecksum(Object? body) =>
    sha256.convert(utf8.encode(canonicalContentJson(body))).toString();

String _text(Object? value, String name, [int max = 20000]) {
  if (value is! String || value.trim().isEmpty || value.length > max) {
    throw FormatException('$name alanı boş veya geçersiz.');
  }
  return value;
}

Map<String, dynamic> _map(Object? value, String name) {
  if (value is! Map<String, dynamic>) {
    throw FormatException('$name nesne olmalı.');
  }
  return value;
}

void _keys(Map<String, dynamic> value, List<String> required) {
  if (value.length != required.length ||
      required.any((k) => !value.containsKey(k))) {
    throw const FormatException('Eksik veya desteklenmeyen paket alanı.');
  }
}

String _date(Object? value, String name, {bool dateOnly = false}) {
  final text = _text(value, name, 40);
  final parsed = DateTime.tryParse(text);
  if (parsed == null ||
      (dateOnly
          ? !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text) ||
                '${parsed.year.toString().padLeft(4, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}' !=
                    text
          : !RegExp(r'^\d{4}-\d{2}-\d{2}T.*Z$').hasMatch(text))) {
    throw FormatException('$name tarihi geçersiz.');
  }
  return text;
}

String _optionKey(String s) =>
    s.trim().replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

List<String> _strings(Object? value, String name, int count) {
  if (value is! List || value.length != count) {
    throw FormatException('$name için $count öğe gerekli.');
  }
  final items = value.map((x) => _text(x, name)).toList();
  if (items.map(_optionKey).toSet().length != items.length) {
    throw FormatException('$name içinde yinelenen seçenek var.');
  }
  return items;
}

class MobileContentItem {
  final String id, kind, payloadJson;
  const MobileContentItem._(this.id, this.kind, this.payloadJson);
}

/// Parsed items contain serialized immutable data, not mutable caller-owned maps.
class MobileContentPackage {
  final ContentExam exam;
  final String packageId, createdAt, checksum;
  final int version, premiumCount;
  final List<MobileContentItem> items;
  final Map<String, int> countsByMode;
  const MobileContentPackage._(
    this.exam,
    this.packageId,
    this.version,
    this.createdAt,
    this.checksum,
    this.items,
    this.countsByMode,
    this.premiumCount,
  );

  factory MobileContentPackage.parse(
    String raw, {
    ContentExam expectedExam = ContentExam.kaymakam,
  }) {
    if (utf8.encode(raw).length > mobilePackageMaxBytes) {
      throw const FormatException('Paket en fazla 8 MB olabilir.');
    }
    final data = _map(jsonDecode(raw), 'Paket');
    _keys(data, [
      'format',
      'exam',
      'package_id',
      'version',
      'created_at',
      'mode',
      'items',
      'checksum',
    ]);
    if (data['format'] != mobilePackageFormat ||
        data['exam'] != expectedExam.id ||
        data['mode'] != 'snapshot') {
      throw FormatException(
        '${expectedExam.label} mobil yayın paketi gerekli; yedek veya inceleme JSON’u yüklenemez.',
      );
    }
    final id = _text(data['package_id'], 'Paket kimliği', 90);
    if (!RegExp(
      '^${RegExp.escape(expectedExam.id)}-'
      r'[a-z0-9-]{1,80}$',
    ).hasMatch(id)) {
      throw const FormatException('Paket kimliği geçersiz.');
    }
    final version = data['version'];
    if (version is! int || version < 1 || version > 9007199254740991) {
      throw const FormatException('Paket sürümü geçersiz.');
    }
    final created = _date(data['created_at'], 'Paket');
    final checksum = _text(data['checksum'], 'Bütünlük kontrolü', 64);
    final body = Map<String, dynamic>.from(data)..remove('checksum');
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(checksum) ||
        mobileContentChecksum(body) != checksum) {
      throw const FormatException(
        'Paket bütünlük kontrolü başarısız. Dosyayı panelden tekrar indir.',
      );
    }
    final rawItems = data['items'];
    if (rawItems is! List || rawItems.isEmpty || rawItems.length > 10000) {
      throw const FormatException('Paket 1–10000 içerik taşımalı.');
    }
    final items = <MobileContentItem>[], ids = <String>{}, stems = <String>{};
    final counts = <String, int>{};
    var premium = 0;
    for (final rawItem in rawItems) {
      final item = _map(rawItem, 'İçerik');
      _keys(item, ['id', 'object_type', 'kind', 'payload']);
      final itemId = _text(item['id'], 'Soru kimliği', 4000);
      if (!itemId.startsWith('pub:$id:') ||
          !ids.add(itemId) ||
          item['object_type'] != 'task') {
        throw const FormatException(
          'Geçersiz veya yinelenen mobil soru kimliği.',
        );
      }
      final kind = _text(item['kind'], 'İçerik türü', 30);
      final payload = _map(item['payload'], 'Soru içeriği');
      final mode = _text(payload['production_mode'], 'Öğrenme modu', 20);
      if ((expectedExam == ContentExam.splLevel1 && mode == 'compass') ||
          (expectedExam == ContentExam.kaymakam && mode == 'comparison')) {
        throw const FormatException('Öğrenme modu bu sınavda kullanılamaz.');
      }
      if (_modeKinds[mode] != kind) {
        throw const FormatException('Soru türü öğrenme moduyla uyuşmuyor.');
      }
      final extra = switch (kind) {
        'single_choice' => ['stem', 'options', 'correct'],
        'true_false' => ['statement', 'is_true'],
        'fill_blank' => ['template', 'blanks', 'distractors'],
        'flashcard' => ['front', 'back'],
        _ => throw const FormatException('Desteklenmeyen soru türü.'),
      };
      _keys(payload, [
        'subject',
        'course_id',
        'topic',
        'topic_id',
        'subtopic',
        'subtopic_id',
        'access',
        'production_mode',
        'difficulty',
        'explanation',
        'learning_objective',
        'source_reference',
        'source',
        ...extra,
      ]);
      for (final key in ['subject', 'topic', 'subtopic']) {
        _text(payload[key], key, 150);
      }
      for (final key in ['course_id', 'topic_id', 'subtopic_id']) {
        if (!RegExp(r'^[a-zA-Z0-9-]+$')
            .hasMatch(_text(payload[key], key, 300))) {
          throw FormatException('$key kimliği geçersiz.');
        }
      }
      if (![1, 2, 3].contains(payload['difficulty']) ||
          payload['difficulty'] is! int) {
        throw const FormatException('Zorluk 1, 2 veya 3 olmalı.');
      }
      if (!['free', 'premium'].contains(payload['access'])) {
        throw const FormatException('İçerik erişim türü geçersiz.');
      }
      if (payload['access'] == 'premium') premium++;
      _text(payload['explanation'], 'Açıklama');
      _text(payload['learning_objective'], 'Kazanım', 2000);
      _text(payload['source_reference'], 'Kaynak dayanağı', 2000);
      final source = _map(payload['source'], 'Kaynak');
      _keys(source, ['title', 'location', 'checked_at']);
      _text(source['title'], 'Kaynak adı', 2000);
      _text(source['location'], 'Kaynak konumu', 2000);
      _date(source['checked_at'], 'Kaynak kontrolü', dateOnly: true);
      String prompt;
      switch (kind) {
        case 'single_choice':
          prompt = _text(payload['stem'], 'Soru');
          final rawOptions = payload['options'];
          if (rawOptions is! List ||
              rawOptions.length != (mode == 'comparison' ? 2 : 5)) {
            throw FormatException(
              mode == 'comparison'
                  ? 'İki Yargı için iki seçenek gerekli.'
                  : 'Beş seçenek gerekli.',
            );
          }
          final texts = <String>[], keys = <String>[];
          for (final rawOption in rawOptions) {
            final option = _map(rawOption, 'Seçenek');
            _keys(option, ['key', 'text']);
            keys.add(_text(option['key'], 'Seçenek anahtarı', 1));
            texts.add(_text(option['text'], 'Seçenek'));
          }
          if (keys.toSet().length != (mode == 'comparison' ? 2 : 5) ||
              keys.any((k) => !['A', 'B', 'C', 'D', 'E'].contains(k)) ||
              texts.map(_optionKey).toSet().length !=
                  (mode == 'comparison' ? 2 : 5) ||
              !keys.contains(payload['correct'])) {
            throw const FormatException(
              'Tek doğru anahtar ve modun gerektirdiği farklı seçenekler gerekli.',
            );
          }
        case 'true_false':
          prompt = _text(payload['statement'], 'Önerme');
          if (payload['is_true'] is! bool) {
            throw const FormatException('Önerme yanıtı boolean olmalı.');
          }
        case 'fill_blank':
          prompt = _text(payload['template'], 'Boşluk metni');
          if ('___'.allMatches(prompt).length != 1) {
            throw const FormatException('Tek ___ boşluk gerekli.');
          }
          final blanks = payload['blanks'];
          if (blanks is! List || blanks.length != 1) {
            throw const FormatException('Tek boşluk gerekli.');
          }
          final blank = _map(blanks.single, 'Boşluk');
          _keys(blank, ['answers']);
          final correct = _strings(blank['answers'], 'Boşluk cevabı', 1).single;
          final wrong = _strings(
            payload['distractors'],
            'Boşluk çeldiricileri',
            3,
          );
          if ([correct, ...wrong].map(_optionKey).toSet().length != 4) {
            throw const FormatException('Dört farklı boşluk seçeneği gerekli.');
          }
        case 'flashcard':
          prompt = _text(payload['front'], 'Kart ön yüzü');
          _text(payload['back'], 'Kart arka yüzü');
        default:
          throw const FormatException('Desteklenmeyen içerik.');
      }
      if (!stems.add(
        '$mode:${_optionKey(prompt).replaceAll(RegExp(r'\s+'), ' ')}',
      )) {
        throw const FormatException('Aynı modda yinelenen soru kökü.');
      }
      counts[mode] = (counts[mode] ?? 0) + 1;
      items.add(MobileContentItem._(itemId, kind, jsonEncode(payload)));
    }
    return MobileContentPackage._(
      expectedExam,
      id,
      version,
      created,
      checksum,
      List.unmodifiable(items),
      Map.unmodifiable(counts),
      premium,
    );
  }
}

class ContentPackageChanges {
  final int installedVersion, added, updated, unchanged, removed;
  final bool alreadyInstalled;
  const ContentPackageChanges(
    this.installedVersion,
    this.added,
    this.updated,
    this.unchanged,
    this.removed,
    this.alreadyInstalled,
  );
}

class ContentPackageInstallation {
  final String packageId, checksum, installedAt;
  final int version, itemCount;
  const ContentPackageInstallation(
    this.packageId,
    this.version,
    this.checksum,
    this.installedAt,
    this.itemCount,
  );
}

class MobileContentPackageStore {
  final ExamDatabase db;
  MobileContentPackageStore(this.db);

  Future<List<ContentPackageInstallation>> installations() async => [
    for (final row
        in await db
            .customSelect(
              'SELECT * FROM local_content_packages ORDER BY installed_at DESC',
            )
            .get())
      ContentPackageInstallation(
        row.read<String>('package_id'),
        row.read<int>('version'),
        row.read<String>('checksum'),
        row.read<String>('installed_at'),
        row.read<int>('item_count'),
      ),
  ];

  Future<ContentPackageChanges> preview(MobileContentPackage pack) =>
      db.transaction(() => _changes(pack));

  Future<ContentPackageChanges> _changes(MobileContentPackage pack) async {
    if (pack.exam != db.exam) {
      throw const FormatException(
        'İçerik paketi bu uygulamanın sınavına ait değil.',
      );
    }
    final row = await db
        .customSelect(
          'SELECT version, checksum FROM local_content_packages WHERE package_id = ?',
          variables: [Variable(pack.packageId)],
        )
        .getSingleOrNull();
    final version = row?.read<int>('version') ?? 0;
    if (pack.version < version) {
      throw const FormatException(
        'Daha eski paket yüklenemez. Panelden daha yeni sürüm oluştur.',
      );
    }
    if (pack.version == version &&
        row?.read<String>('checksum') != pack.checksum) {
      throw const FormatException(
        'Aynı sürüm numarası farklı içerik taşıyor. Panelden yeni sürüm oluştur.',
      );
    }
    final prefix = 'mobile:${pack.packageId}:';
    final existing = await db.select(db.contentObjects).get();
    final owned = {
      for (final o in existing)
        if (o.versionTag.startsWith(prefix)) o.id: o,
    };
    final all = {for (final o in existing) o.id: o};
    var added = 0, updated = 0, unchanged = 0;
    for (final item in pack.items) {
      final old = all[item.id];
      if (old != null && !owned.containsKey(item.id)) {
        throw const FormatException(
          'Soru kimliği başka bir içerikle çakışıyor; hiçbir veri değiştirilmedi.',
        );
      }
      if (old == null) {
        added++;
      } else if (old.kind == item.kind && old.payload == item.payloadJson) {
        unchanged++;
      } else {
        updated++;
      }
    }
    final ids = pack.items.map((i) => i.id).toSet();
    final removed = owned.keys.where((id) => !ids.contains(id)).length;
    // Re-import also verifies the stored snapshot; it is not just a version shortcut.
    final same =
        pack.version == version && added == 0 && updated == 0 && removed == 0;
    return ContentPackageChanges(
      version,
      added,
      updated,
      unchanged,
      removed,
      same,
    );
  }

  Future<ContentPackageChanges> install(
    MobileContentPackage pack, {
    required int expectedInstalledVersion,
  }) => db.transaction(() async {
    final changes = await _changes(pack);
    if (changes.installedVersion != expectedInstalledVersion) {
      throw const FormatException(
        'Önizlemeden sonra paket değişti. Dosyayı yeniden seç.',
      );
    }
    if (changes.alreadyInstalled) return changes;
    final prefix = 'mobile:${pack.packageId}:';
    final ids = pack.items.map((i) => i.id).toSet();
    final existing = await db.select(db.contentObjects).get();
    final removed = existing
        .where((o) => o.versionTag.startsWith(prefix) && !ids.contains(o.id))
        .map((o) => o.id)
        .toList();
    // Never clear global content, progress, bookmarks, scores, sessions or outbox.
    if (removed.isNotEmpty) {
      await (db.delete(
        db.contentObjects,
      )..where((t) => t.id.isIn(removed))).go();
    }
    await db.batch((batch) {
      for (final item in pack.items) {
        batch.insert(
          db.contentObjects,
          ContentObject(
            id: item.id,
            objectType: 'task',
            kind: item.kind,
            payload: item.payloadJson,
            versionTag: '$prefix${pack.version}',
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
    await db.customStatement(
      'INSERT OR REPLACE INTO local_content_packages (package_id,version,checksum,created_at,installed_at,item_count) VALUES (?,?,?,?,?,?)',
      [
        pack.packageId,
        pack.version,
        pack.checksum,
        pack.createdAt,
        DateTime.now().toUtc().toIso8601String(),
        pack.items.length,
      ],
    );
    return changes;
  });
}

/// Until verified entitlement support exists, premium content fails closed.
bool isPlayableContentPayload(Map<String, dynamic> payload) =>
    payload['access'] == null || payload['access'] == 'free';
