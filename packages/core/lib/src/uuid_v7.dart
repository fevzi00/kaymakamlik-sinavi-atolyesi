import 'dart:math';

import 'clock.dart';

/// Zamana göre sıralanabilir UUIDv7 üretir (RFC 9562).
///
/// İstemcide üretilen kimlikler, olay kaydının sunucuya tekrar gönderilmesinde
/// idempotent kalmasını sağlar.
final class UuidV7Generator {
  /// [clock] ve [random] test için değiştirilebilir.
  UuidV7Generator({this.clock = const SystemClock(), Random? random})
      : _random = random ?? Random.secure();

  /// Zaman sağlayıcı.
  final Clock clock;
  final Random _random;

  /// Yeni bir UUIDv7 üretir.
  String next() {
    final ms = clock.now().millisecondsSinceEpoch;
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));

    bytes[0] = (ms >> 40) & 0xff;
    bytes[1] = (ms >> 32) & 0xff;
    bytes[2] = (ms >> 24) & 0xff;
    bytes[3] = (ms >> 16) & 0xff;
    bytes[4] = (ms >> 8) & 0xff;
    bytes[5] = ms & 0xff;
    bytes[6] = (bytes[6] & 0x0f) | 0x70; // sürüm 7
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // varyant 10

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
