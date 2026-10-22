import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:archive/archive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart';

import 'database.dart';

class SyncService {
  final String supabaseRestUrl;
  final String anonKey;
  bool get enabled => supabaseRestUrl.isNotEmpty && anonKey.isNotEmpty;

  final ExamDatabase db;
  final Future<String?> Function()? _accessTokenProvider;
  final http.Client? _httpClient;

  SyncService(
    this.db, {
    this.supabaseRestUrl = '',
    this.anonKey = '',
    Future<String?> Function()? accessTokenProvider,
    http.Client? httpClient,
  }) : _accessTokenProvider = accessTokenProvider,
       _httpClient = httpClient;

  Future<Map<String, String>> _authHeaders() async {
    final accessToken = await _accessTokenProvider?.call();
    return {
      'apikey': anonKey,
      'Authorization': 'Bearer ${accessToken ?? anonKey}',
    };
  }

  Future<String> sync() async {
    if (!enabled) {
      return 'Çevrimdışı kullanımdasın. Sorular ve ilerlemen bu cihazda saklanıyor. Yeni içerikleri İçerik paketleri bölümünden yükleyebilirsin.';
    }
    try {
      final response =
          await (_httpClient?.get(
                Uri.parse(
                  '$supabaseRestUrl/content_releases?select=manifest&order=created_at.desc&limit=1',
                ),
                headers: await _authHeaders(),
              ) ??
              http.get(
                Uri.parse(
                  '$supabaseRestUrl/content_releases?select=manifest&order=created_at.desc&limit=1',
                ),
                headers: await _authHeaders(),
              ));

      if (response.statusCode != 200) {
        return "Failed to fetch releases: ${response.body}";
      }

      final List<dynamic> releases = jsonDecode(response.body);
      if (releases.isEmpty) return "No releases found.";

      final manifest = releases[0]['manifest'];
      final versionTag = manifest['version_tag'];
      final fileUrl = manifest['file_url'];

      final prefs = await SharedPreferences.getInstance();
      final currentVersion = prefs.getString('current_release_version');

      if (currentVersion == versionTag) {
        return "Already up to date (Version: $versionTag).";
      }

      if (fileUrl == null) {
        return "Release $versionTag has no file_url yet.";
      }

      final fileResponse =
          await (_httpClient?.get(Uri.parse(fileUrl)) ??
              http.get(Uri.parse(fileUrl)));
      if (fileResponse.statusCode != 200) {
        return "Failed to download release file.";
      }

      final decompressed = GZipDecoder().decodeBytes(fileResponse.bodyBytes);
      final jsonString = utf8.decode(decompressed);
      final Map<String, dynamic> snapshot = jsonDecode(jsonString);

      final items = snapshot['items'] as List<dynamic>;
      // This legacy cloud snapshot has no authority over locally imported packages.
      if (items.any((item) => (item['id'] as String).startsWith('pub:'))) {
        return 'Cloud snapshot conflicts with local publication IDs; no data changed.';
      }

      await db.transaction(() async {
        // A release is a complete snapshot, not a patch. Replacing it atomically
        // prevents stale questions from remaining on a device after unpublishing.
        await (db.delete(
          db.contentObjects,
        )..where((t) => t.versionTag.like('mobile:%').not())).go();
        await db.batch((batch) {
          batch.insertAll(
            db.contentObjects,
            items.map(
              (item) => ContentObject(
                id: item['id'] as String,
                objectType: (item['object_type'] as String?) ?? 'task',
                kind: item['kind'] as String?,
                payload: jsonEncode(item['payload']),
                versionTag: versionTag as String,
              ),
            ),
          );
        });
      });

      await prefs.setString('current_release_version', versionTag);

      return "Successfully synced $versionTag (${items.length} items).";
    } catch (e) {
      return "Sync error: $e";
    }
  }

  Future<int> getLocalItemCount() async {
    final countExp = db.contentObjects.id.count();
    final query = db.selectOnly(db.contentObjects)..addColumns([countExp]);
    final result = await query.map((row) => row.read(countExp)).getSingle();
    return result ?? 0;
  }

  Future<void> pushEvents() async {
    if (!enabled) return;
    // 1. Get events from Outbox
    final outboxEvents = await (db.select(
      db.outboxEvents,
    )..where((event) => event.synced.equals(false))).get();
    if (outboxEvents.isEmpty) return;

    // 2. Prepare payload
    final payload = outboxEvents
        .map(
          (e) => {
            'id': e.id,
            'user_id': e.userId,
            'object_id': e.objectId,
            'event_type': 'task_answered', // Or derive from actual event type
            'event_data': {
              'module_type': e.moduleType,
              'is_correct': e.isCorrect,
              'score': e.score,
              'duration_ms': e.durationMs,
              'meta': e.meta,
            },
            'occurred_at': e.createdAt.toIso8601String(),
          },
        )
        .toList();

    // 3. Post to Supabase REST API
    final response = await http.post(
      Uri.parse('$supabaseRestUrl/learning_events'),
      headers: {
        ...await _authHeaders(),
        'Content-Type': 'application/json',
        'Prefer': 'return=minimal', // don't return the inserted rows
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // 4. On success, delete from outbox
      final idsToDelete = outboxEvents.map((e) => e.id).toList();
      await (db.update(db.outboxEvents)..where((t) => t.id.isIn(idsToDelete)))
          .write(const OutboxEventsCompanion(synced: Value(true)));
    } else {
      print('Failed to push events: ${response.body}');
    }
  }
}
