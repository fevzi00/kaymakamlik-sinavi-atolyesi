/// Explicit local targets. Never infer the receiving app from an imported file.
enum ContentExam {
  kaymakam('kaymakam', 'Kaymakamlık', 'exam_platform_drift.sqlite'),
  splLevel1('spl-level-1', 'SPL Düzey 1', 'spl_level_1_drift.sqlite');

  const ContentExam(this.id, this.label, this.databaseFileName);
  final String id, label, databaseFileName;
}
