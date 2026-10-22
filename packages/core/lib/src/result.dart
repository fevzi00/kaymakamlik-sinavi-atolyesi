/// Başarı ya da hata taşıyan, istisna fırlatmayan sonuç tipi.
sealed class Result<T, E> {
  const Result();

  /// Başarılı sonuç oluşturur.
  const factory Result.ok(T value) = Ok<T, E>;

  /// Hatalı sonuç oluşturur.
  const factory Result.err(E error) = Err<T, E>;

  /// Sonuç başarılıysa true döner.
  bool get isOk => this is Ok<T, E>;

  /// Sonucu iki koldan birine eşler.
  R fold<R>(R Function(T value) onOk, R Function(E error) onErr) =>
      switch (this) {
        Ok<T, E>(:final value) => onOk(value),
        Err<T, E>(:final error) => onErr(error),
      };
}

/// Başarılı sonuç.
final class Ok<T, E> extends Result<T, E> {
  /// Başarı değeri.
  const Ok(this.value);

  /// Taşınan değer.
  final T value;
}

/// Hatalı sonuç.
final class Err<T, E> extends Result<T, E> {
  /// Hata değeri.
  const Err(this.error);

  /// Taşınan hata.
  final E error;
}
