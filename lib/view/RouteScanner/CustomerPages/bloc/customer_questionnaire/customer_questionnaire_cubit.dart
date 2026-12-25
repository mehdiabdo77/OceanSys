import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/data/repository/customer_repository.dart';
import 'package:ocean_sys/model/RouteScannerModel/questionnaire_model.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_questionnaire/customer_questionnaire_state.dart';

/// دریافت گزینه‌ها، پیشرفت ارسال عکس‌ها و نتیجهٔ ثبت پرسش‌نامه را به صفحه اعلام می‌کند.
class CustomerQuestionnaireCubit extends Cubit<CustomerQuestionnaireState> {
  final CustomerRepository repository;

  CustomerQuestionnaireCubit(this.repository)
    : super(
        const CustomerQuestionnaireState(CustomerQuestionnaireStatus.loading),
      );

  /// گزینه‌ها را از مخزن می‌گیرد و فرم را آماده می‌کند یا خطای بارگیری می‌دهد.
  Future<void> loadOptions() async {
    emit(const CustomerQuestionnaireState(CustomerQuestionnaireStatus.loading));
    try {
      final options = await repository.getQuestionnaireOptions();
      if (isClosed) return;
      emit(
        CustomerQuestionnaireState(
          CustomerQuestionnaireStatus.ready,
          options: options,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        const CustomerQuestionnaireState(
          CustomerQuestionnaireStatus.loadFailed,
        ),
      );
    }
  }

  /// فرم آماده را می‌فرستد و موفقیت سرور را از ذخیرهٔ آفلاین متمایز می‌کند.
  Future<void> submit(QuestionnaireRequest request, {List<String> photoPaths = const []}) async {
    if (state.status != CustomerQuestionnaireStatus.ready) return;
    final options = state.options;
    emit(
      CustomerQuestionnaireState(
        CustomerQuestionnaireStatus.submitting,
        options: options,
      ),
    );
    int? statusCode;
    String? locationError;
    try {
      statusCode = await repository.sendQuestionnaire(
        request,
        photoPaths: photoPaths,
        // فقط تغییر واقعی درصد را به صفحه اعلام می‌کنیم.
        onSendProgress: (sent, total) {
          if (isClosed || state.status != CustomerQuestionnaireStatus.submitting || total <= 0) return;
          final percent = ((sent * 100) ~/ total).clamp(0, 100).toInt();
          if (state.uploadPercent == percent) return;
          emit(CustomerQuestionnaireState(
            CustomerQuestionnaireStatus.submitting,
            options: options,
            uploadPercent: percent,
          ));
        },
      );
    } on FormLocationException catch (error) {
      locationError = error.message;
    } catch (_) {
      statusCode = null;
    }
    if (isClosed) return;
    if (statusCode == 200 || statusCode == 202) {
      emit(
        CustomerQuestionnaireState(
          statusCode == 200
              ? CustomerQuestionnaireStatus.saved
              : CustomerQuestionnaireStatus.queued,
          options: options,
        ),
      );
      return;
    }
    final message = locationError ?? (switch (statusCode) {
      401 || 403 => 'اجازهٔ ثبت پرسش‌نامه وجود ندارد. دوباره وارد شوید.',
      404 => 'بازدید این مشتری پیدا نشد. فهرست مشتریان را تازه‌سازی کنید.',
      413 => 'حجم عکس‌ها از حد مجاز بیشتر است. عکس کوچک‌تری انتخاب کنید.',
      422 when photoPaths.isNotEmpty => 'فرم یا یکی از عکس‌ها قابل ثبت نیست. فرمت و ابعاد عکس‌ها را بررسی کنید.',
      400 || 422 => 'اطلاعات فرم یا گزینه‌ها معتبر نیستند.',
      _ => 'ثبت پرسش‌نامه تأیید نشد. اتصال به سرور و فضای دستگاه را بررسی کنید.',
    });
    emit(
      CustomerQuestionnaireState(
        CustomerQuestionnaireStatus.ready,
        options: options,
        submitError: message,
      ),
    );
  }
}
