import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/data/repository/scanner_report_repository.dart';

/// مرحلهٔ فعلی ورود یا بررسی مجوز گزارش‌های اسکنر.
enum ScannerAccessStatus { unconfigured, login, loading, allowed, error }

/// وضعیت دسترسی صفحهٔ گزارش و متن خطای احتمالی را نگه می‌دارد.
class ScannerAccessState {
  final ScannerAccessStatus status;
  final String? message;
  const ScannerAccessState(this.status, {this.message});
}

/// ورود مستقل یا استفاده از نشست مشترک برنامه برای صفحهٔ گزارش را مدیریت می‌کند.
class ScannerAccessCubit extends Cubit<ScannerAccessState> {
  final ScannerReportRepository repository;
  final bool sharedSession;
  CancelToken? _request;

  ScannerAccessCubit(this.repository, {required this.sharedSession})
    : super(
        ScannerAccessState(
          sharedSession && repository.hasSession
              ? ScannerAccessStatus.allowed
              : repository.hasSession
              ? ScannerAccessStatus.loading
              : ScannerAccessStatus.login,
        ),
      ) {
    if (state.status == ScannerAccessStatus.loading) check();
  }

  /// نشست مستقل را بررسی می‌کند؛ در نشست مشترک، مجوز در منو سنجیده شده است.
  /// خود API هم در صورت نبود دسترسی، خطا برمی‌گرداند.
  Future<void> check() async {
    if (sharedSession) return;
    await _verify();
  }

  /// ورود با نام کاربری و رمز را آغاز می‌کند و سپس مجوز گزارش را می‌سنجد.
  Future<void> signIn(String username, String password) =>
      _verify(username: username, password: password);

  /// بررسی قبلی را لغو می‌کند و نتیجهٔ ورود یا دسترسی را به صفحه اعلام می‌کند.
  Future<void> _verify({String? username, String? password}) async {
    _request?.cancel();
    final request = _request = CancelToken();
    emit(const ScannerAccessState(ScannerAccessStatus.loading));
    bool checkingAccess = username == null;
    try {
      if (username != null) {
        await repository.signIn(username, password!, request);
      }
      if (request.isCancelled || isClosed) return;
      checkingAccess = true;
      await repository.checkAccess(request);
      if (!isClosed && !request.isCancelled)
        emit(const ScannerAccessState(ScannerAccessStatus.allowed));
    } catch (error) {
      if (isClosed || request.isCancelled) return;
      final wrongCredentials =
          !checkingAccess &&
          error is DioException &&
          error.response?.statusCode == 401;
      if (!sharedSession) repository.clearSession();
      emit(
        ScannerAccessState(
          sharedSession ? ScannerAccessStatus.error : ScannerAccessStatus.login,
          message: wrongCredentials
              ? 'نام کاربری یا رمز عبور اسکنر نادرست است.'
              : scannerReportError(error),
        ),
      );
    }
  }

  /// نشست گزارش را پاک می‌کند و صفحه را به فرم ورود برمی‌گرداند.
  void signOut() {
    _request?.cancel();
    repository.clearSession();
    emit(const ScannerAccessState(ScannerAccessStatus.login));
  }

  /// هنگام بسته شدن صفحه، درخواست جاری را لغو و نشست مخزن گزارش را پاک می‌کند.
  @override
  Future<void> close() {
    _request?.cancel();
    repository.clearSession();
    return super.close();
  }
}
