/// Zaman kaynağı. İş mantığı `DateTime.now()` yerine bunu kullanır,
/// böylece testlerde zaman kontrol edilebilir.
abstract interface class Clock {
  /// Şu anki zaman (UTC).
  DateTime now();
}

/// Gerçek sistem saati.
final class SystemClock implements Clock {
  /// Sistem saatini döndüren saat oluşturur.
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}

/// Testler için elle ilerletilebilen saat.
final class FixedClock implements Clock {
  /// [initial] zamanından başlayan saat oluşturur.
  FixedClock(DateTime initial) : _now = initial.toUtc();

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Saati [duration] kadar ilerletir.
  void advance(Duration duration) => _now = _now.add(duration);
}
