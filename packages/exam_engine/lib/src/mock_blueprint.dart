/// Versioned historical blueprint; not a claim about a future examination.
class MockSubjectQuota {
  final String id, title;
  final int questions;

  /// Empty until past-paper topic analysis is editorially approved.
  final Map<String, int> topicQuotas;
  const MockSubjectQuota(
    this.id,
    this.title,
    this.questions, {
    this.topicQuotas = const {},
  });
  bool get topicsComplete =>
      topicQuotas.isNotEmpty &&
      topicQuotas.values.every((n) => n > 0) &&
      topicQuotas.values.fold(0, (a, b) => a + b) == questions;
}

class MockBlueprint {
  final String id, title, description;
  final List<MockSubjectQuota> subjects;
  const MockBlueprint(this.id, this.title, this.description, this.subjects);
  static const referenceExam = '2025-Kaymakamlık/2';
  static const sourceUrl =
      'https://ardanuc.gov.tr/kaymakam-adayligi-sinav-ilani-2025';
  static const version = 'kaymakam-2025-2-without-turkish-v1';
  int get total => subjects.fold(0, (n, s) => n + s.questions);
  bool get distributionApproved => subjects.every((s) => s.topicsComplete);
}

const kaymakamMockBlueprints = [
  MockBlueprint(
    'culture',
    'Tarih, toplum ve haklar',
    'Türkçe hariç genel kültür grubu',
    [
      MockSubjectQuota('history', 'Atatürk İlkeleri ve İnkılap Tarihi', 8),
      MockSubjectQuota(
        'socio_economic',
        'Türkiye’nin Sosyo-Ekonomik Yapısı',
        8,
      ),
      MockSubjectQuota(
        'human_rights',
        'Demokratikleşme ve İnsan Hakları',
        6,
      ),
    ],
  ),
  MockBlueprint('law', 'Hukuk temelleri', 'Alan bilgisi · 1. grup', [
    MockSubjectQuota('constitutional_law', 'Anayasa Hukuku', 18),
    MockSubjectQuota('administrative_law', 'İdare Hukuku', 20),
  ]),
  MockBlueprint(
    'administration',
    'İdari yapı ve yerel yönetimler',
    'Alan bilgisi · 2. grup',
    [
      MockSubjectQuota(
        'administrative_structure',
        'Türkiye’nin İdari Yapısı',
        16,
      ),
      MockSubjectQuota('local_government', 'Türkiye’de Mahalli İdareler', 12),
    ],
  ),
  MockBlueprint('economics', 'Ekonomi', 'Alan bilgisi · 3. grup', [
    MockSubjectQuota('economics', 'Ekonomi', 12),
  ]),
];
