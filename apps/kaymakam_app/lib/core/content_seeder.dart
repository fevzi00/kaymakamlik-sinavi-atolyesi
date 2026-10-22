import 'dart:convert';

import 'package:data_layer/data_layer.dart';
import 'package:drift/drift.dart';

class ContentSeeder {
  static Future<void> seedIfEmpty(ExamDatabase db) async {
    final existing = await db.select(db.contentObjects).get();
    // Upgrade only our untouched local demo; never invent choices for authored content.
    for (final object in existing.where(
      (o) => o.id == 'q_idare_3' && o.versionTag == 'v1_local',
    )) {
      final payload = jsonDecode(object.payload) as Map<String, dynamic>;
      if (payload['options'] == null &&
          payload['blanks'] is List &&
          (payload['blanks'] as List).firstOrNull == 'idarenin bütünlüğü') {
        payload['options'] = [
          'idarenin bütünlüğü',
          'yetki genişliği',
          'hizmet yerinden yönetim',
        ];
        await (db.update(
          db.contentObjects,
        )..where((t) => t.id.equals(object.id))).write(
          ContentObjectsCompanion(payload: Value(jsonEncode(payload))),
        );
      }
    }
    final hasValidTasks = existing.any((e) => e.objectType == 'task');

    if (hasValidTasks) return; // Already seeded with valid tasks

    // Clear buggy data if any
    await db.delete(db.contentObjects).go();

    final questions = [
      {
        "id": "q_idare_1",
        "kind": "single_choice",
        "payload": jsonEncode({
          "type": "singleChoice",
          "id": "q_idare_1",
          "subject": "İdare Hukuku",
          "prompt": "Aşağıdakilerden hangisi idare hukukunun temel ilkelerinden biri değildir?",
          "options": [
            "Kanuni İdare İlkesi",
            "İdarenin Bütünlüğü İlkesi",
            "Merkezden Yönetim İlkesi",
            "Sözleşme Serbestisi İlkesi",
            "Yetki Genişliği İlkesi",
          ],
          "correctOptionIndex": 3,
          "explanation": "Sözleşme serbestisi ilkesi Özel Hukuk'a (özellikle Borçlar Hukuku) ait bir ilkedir. İdare hukukunda idarenin üstünlüğü ve kamu yararı geçerlidir.",
        }),
      },
      {
        "id": "q_idare_2",
        "kind": "true_false",
        "payload": jsonEncode({
          "type": "trueFalse",
          "id": "q_idare_2",
          "subject": "İdare Hukuku",
          "statement": "Cumhurbaşkanlığı kararnameleri ile sosyal ve ekonomik haklar düzenlenebilir.",
          "isTrue": true,
          "explanation": "Evet, 1982 Anayasasına göre CB kararnameleri ile sosyal ve ekonomik haklar düzenlenebilir, ancak kişi hakları ve siyasi haklar düzenlenemez.",
        }),
      },
      {
        "id": "q_idare_3",
        "kind": "fill_blank",
        "payload": jsonEncode({
          "type": "fillBlank",
          "id": "q_idare_3",
          "subject": "İdare Hukuku",
          "prompt": "Devlet tüzel kişiliği içinde yer alan idari birimlerin tamamı ________ ilkesi gereği hiyerarşik bir bütünlük oluşturur.",
          "blanks": ["idarenin bütünlüğü", "bütünlük"],
          "options": [
            "idarenin bütünlüğü",
            "yetki genişliği",
            "hizmet yerinden yönetim",
          ],
          "explanation": "İdarenin bütünlüğü ilkesi, hiyerarşi ve idari vesayet araçları ile sağlanır.",
        }),
      },
      {
        "id": "q_idare_4",
        "kind": "single_choice",
        "payload": jsonEncode({
          "type": "singleChoice",
          "id": "q_idare_4",
          "subject": "Anayasa Hukuku",
          "prompt": "1982 Anayasasına göre aşağıdakilerden hangisi siyasi hak ve ödevlerden biridir?",
          "options": [
            "Mülkiyet Hakkı",
            "Çalışma ve Sözleşme Hürriyeti",
            "Dilekçe Hakkı",
            "Eğitim ve Öğrenim Hakkı",
            "Konut Dokunulmazlığı",
          ],
          "correctOptionIndex": 2,
          "explanation": "Dilekçe, bilgi edinme ve kamu denetçisine başvurma hakkı Siyasi Hak ve Ödevler bölümünde düzenlenmiştir.",
        }),
      },
      {
        "id": "q_idare_5",
        "kind": "true_false",
        "payload": jsonEncode({
          "type": "trueFalse",
          "id": "q_idare_5",
          "subject": "Anayasa Hukuku",
          "statement": "Anayasa Mahkemesi üyelerinin tamamı Cumhurbaşkanı tarafından seçilir.",
          "isTrue": false,
          "explanation": "Yanlış. Anayasa Mahkemesi'nin 15 üyesinden 12'sini Cumhurbaşkanı, 3'ünü TBMM seçer.",
        }),
      },
    ];

    for (final q in questions) {
      await db
          .into(db.contentObjects)
          .insert(
            ContentObjectsCompanion.insert(
              id: q["id"] as String,
              objectType: const Value('task'),
              kind: Value(q["kind"] as String),
              payload: q["payload"] as String,
              versionTag: "v1_local",
            ),
          );
    }
  }
}
