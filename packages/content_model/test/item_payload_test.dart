import 'package:content_model/content_model.dart';
import 'package:test/test.dart';

void main() {
  test('term gidiş dönüş JSON', () {
    const term = TermPayload(
      concept: 'Mülki İdare Amirliği',
      definition: 'Tanım',
      aliases: ['MİA'],
    );
    final back = ItemPayload.fromJson(ItemKind.term, term.toJson());
    expect(back, isA<TermPayload>());
    expect((back as TermPayload).aliases, ['MİA']);
  });

  test('fact prompt opsiyoneldir', () {
    final fact = FactPayload.fromJson({'statement': 'Vali ...'});
    expect(fact.prompt, isNull);
    expect(fact.toJson().containsKey('prompt'), isFalse);
  });

  test('boş zorunlu alan FormatException fırlatır', () {
    expect(
      () => TermPayload.fromJson({'concept': ' ', 'definition': 'x'}),
      throwsFormatException,
    );
  });

  test('bilinmeyen tür reddedilir', () {
    expect(() => ItemKind.parse('passage'), throwsFormatException);
  });
}
