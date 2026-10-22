import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Device-local study identity. Authentication tokens are never used or copied.
class LearnerIdentity {
  static const preferenceKey = 'study_learner_id_v1';
  // Supabase's previous storage key for the emulator host 10.0.2.2.
  static const legacySessionKey = 'sb-10-auth-token';
  static String current = 'local_user';

  static Future<void> restore(SharedPreferences preferences) async {
    final saved = preferences.getString(preferenceKey);
    if (saved != null && saved.isNotEmpty) {
      current = saved;
      return;
    }
    var owner = 'local_user';
    final legacy = preferences.getString(legacySessionKey);
    if (legacy != null) {
      try {
        final session = jsonDecode(legacy);
        final id = session is Map && session['user'] is Map
            ? session['user']['id']
            : null;
        if (id is String && id.trim().isNotEmpty) owner = id;
      } on FormatException {
        // A malformed session previously also fell back to the local learner.
      }
    }
    current = owner;
    // Keep the legacy session and all user-keyed database records untouched.
    if (!await preferences.setString(preferenceKey, owner)) {
      throw StateError('Study identity could not be saved.');
    }
  }
}
