import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('Result', () {
    test('ok ve err kollarına doğru eşlenir', () {
      const Result<int, String> ok = Result.ok(3);
      const Result<int, String> err = Result.err('hata');
      expect(ok.fold((int v) => 'ok$v', (String e) => e), 'ok3');
      expect(err.fold((int v) => 'ok$v', (String e) => e), 'hata');
      expect(ok.isOk, isTrue);
      expect(err.isOk, isFalse);
    });
  });

  group('FixedClock', () {
    test('ilerletilebilir ve UTC döner', () {
      final clock = FixedClock(DateTime.utc(2026, 1, 1));
      clock.advance(const Duration(hours: 2));
      expect(clock.now(), DateTime.utc(2026, 1, 1, 2));
    });
  });

  group('UuidV7Generator', () {
    final uuidPattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );

    test('geçerli UUIDv7 biçiminde üretir', () {
      final id = UuidV7Generator().next();
      expect(id, matches(uuidPattern));
    });

    test('zamanla sıralanabilir', () {
      final clock = FixedClock(DateTime.utc(2026, 1, 1));
      final gen = UuidV7Generator(clock: clock);
      final first = gen.next();
      clock.advance(const Duration(milliseconds: 5));
      final second = gen.next();
      expect(first.compareTo(second), lessThan(0));
    });

    test('1000 kimlik benzersizdir', () {
      final gen = UuidV7Generator();
      final ids = {for (var i = 0; i < 1000; i++) gen.next()};
      expect(ids.length, 1000);
    });
  });
}
