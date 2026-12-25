import 'package:ocean_sys/model/RouteScannerModel/questionnaire_model.dart';

/// مرحلهٔ فعلی پرسش‌نامه؛ از بارگیری گزینه‌ها تا تأیید سرور یا ذخیرهٔ آفلاین.
enum CustomerQuestionnaireStatus {
  loading,
  loadFailed,
  ready,
  submitting,
  saved,
  queued,
}

/// مرحلهٔ فرم، گزینه‌ها، پیشرفت ارسال و پیام خطای احتمالی را نگه می‌دارد.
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
