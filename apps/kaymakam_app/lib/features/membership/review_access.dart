import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Explicit reviewer access, never a purchase, identity or server credential.
/// Only a hash is compiled/stored. Missing configuration always fails closed.
class ReviewAccess {
  ReviewAccess({
    this.codeHash = const String.fromEnvironment('PLAY_REVIEW_ACCESS_SHA256'),
  });

  static const storageKey = 'play.review-access.sha256.v1';
  final String codeHash;
  bool active = false;
  bool get configured => RegExp(r'^[0-9a-f]{64}$').hasMatch(codeHash);

  Future<void> load() async {
    if (!configured) return;
    try {
      active =
          (await SharedPreferences.getInstance()).getString(storageKey) ==
          codeHash;
    } catch (_) {
      active = false;
    }
  }

  Future<bool> activate(String code) async {
    if (!configured || code.trim().length > 128) return false;
    final candidate = sha256.convert(utf8.encode(code.trim())).toString();
    var difference = 0;
    for (var i = 0; i < codeHash.length; i++) {
      difference |= codeHash.codeUnitAt(i) ^ candidate.codeUnitAt(i);
    }
    if (difference != 0) return false;
    final saved = await (await SharedPreferences.getInstance()).setString(
      storageKey,
      codeHash,
    );
    if (saved) active = true;
    return saved;
  }

  Future<void> deactivate() async {
    if (!await (await SharedPreferences.getInstance()).remove(storageKey)) {
      throw StateError('Review access could not be cleared');
    }
    active = false;
  }
}
