import 'package:ocean_sys/model/RouteScannerModel/questionnaire_model.dart';

enum CustomerQuestionnaireStatus {
  loading,
  loadFailed,
  ready,
  submitting,
  saved,
}

class CustomerQuestionnaireState {
  final CustomerQuestionnaireStatus status;
  final QuestionnaireOptions? options;
  final String? submitError;
  final int? uploadPercent;

  const CustomerQuestionnaireState(
    this.status, {
    this.options,
    this.submitError,
    this.uploadPercent,
  });
}
