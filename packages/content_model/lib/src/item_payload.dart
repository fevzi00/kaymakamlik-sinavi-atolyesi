/// `LearningItem` türleri. v1'de yalnızca iki tür vardır.
enum ItemKind {
  /// Kavram + tanım.
  term('term'),

  /// Tek bir doğrulanmış önerme.
  fact('fact');

  const ItemKind(this.wireName);

  /// Veritabanı ve JSON'daki ad.
  final String wireName;

  /// [name] için eşleşen türü döndürür, yoksa [FormatException] fırlatır.
  static ItemKind parse(String name) => values.firstWhere(
        (k) => k.wireName == name,
        orElse: () => throw FormatException('Bilinmeyen item türü: $name'),
      );
}

/// Bir `LearningItem` sürümünün türe özgü yükü.
sealed class ItemPayload {
  const ItemPayload();

  /// Yükün türü.
  ItemKind get kind;

  /// JSON temsili (şema: `contracts/item_term.schema.json` / `item_fact`).
  Map<String, Object?> toJson();

  /// [kind] adına göre doğru alt tipi ayrıştırır.
  factory ItemPayload.fromJson(ItemKind kind, Map<String, Object?> json) =>
      switch (kind) {
        ItemKind.term => TermPayload.fromJson(json),
        ItemKind.fact => FactPayload.fromJson(json),
      };
}

/// Kavram ve tanımı.
final class TermPayload extends ItemPayload {
  /// Yeni kavram yükü oluşturur.
  const TermPayload({
    required this.concept,
    required this.definition,
    this.aliases = const [],
  });

  /// JSON'dan ayrıştırır. Zorunlu alan eksikse [FormatException] fırlatır.
  factory TermPayload.fromJson(Map<String, Object?> json) => TermPayload(
        concept: _requireString(json, 'concept'),
        definition: _requireString(json, 'definition'),
        aliases: _stringList(json['aliases']),
      );

  /// Kavram adı.
  final String concept;

  /// Kavramın tanımı.
  final String definition;

  /// Kabul edilen alternatif adlar.
  final List<String> aliases;

  @override
  ItemKind get kind => ItemKind.term;

  @override
  Map<String, Object?> toJson() => {
        'concept': concept,
        'definition': definition,
        'aliases': aliases,
      };
}

/// Tek bir doğrulanmış önerme.
final class FactPayload extends ItemPayload {
  /// Yeni önerme yükü oluşturur.
  const FactPayload({
    required this.statement,
    this.prompt,
    this.aliases = const [],
  });

  /// JSON'dan ayrıştırır. Zorunlu alan eksikse [FormatException] fırlatır.
  factory FactPayload.fromJson(Map<String, Object?> json) => FactPayload(
        statement: _requireString(json, 'statement'),
        prompt: json['prompt'] as String?,
        aliases: _stringList(json['aliases']),
      );

  /// Doğru önerme metni.
  final String statement;

  /// Varsa, flashcard ön yüzünde sorulacak soru.
  final String? prompt;

  /// Kabul edilen alternatif ifadeler.
  final List<String> aliases;

  @override
  ItemKind get kind => ItemKind.fact;

  @override
  Map<String, Object?> toJson() => {
        'statement': statement,
        if (prompt != null) 'prompt': prompt,
        'aliases': aliases,
      };
}

String _requireString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is String && value.trim().isNotEmpty) return value;
  throw FormatException('Zorunlu metin alanı eksik veya boş: $key');
}

List<String> _stringList(Object? value) {
  if (value == null) return const [];
  if (value is List && value.every((e) => e is String)) {
    return List<String>.unmodifiable(value.cast<String>());
  }
  throw const FormatException('Metin listesi bekleniyordu');
}
