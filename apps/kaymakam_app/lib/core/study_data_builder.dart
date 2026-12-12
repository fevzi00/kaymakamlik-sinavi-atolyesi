import 'package:study_ui/study_ui.dart' as shared;

import 'learner_identity.dart';

String currentLearnerId() => LearnerIdentity.current;

class StudyDataBuilder extends shared.StudyDataBuilder {
  const StudyDataBuilder({super.key, required super.db, required super.builder})
    : super(learnerId: currentLearnerId);
}
