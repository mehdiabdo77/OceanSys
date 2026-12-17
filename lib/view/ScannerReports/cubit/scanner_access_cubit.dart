import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/data/repository/scanner_report_repository.dart';

enum ScannerAccessStatus { unconfigured, login, loading, allowed, error }

class ScannerAccessState {
  final ScannerAccessStatus status;
  final String? message;
  const ScannerAccessState(this.status, {this.message});
}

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

  // در نشست مشترک اپ، بررسی جداگانهٔ دسترسی لازم نیست؛ مجوز در منو
  // سنجیده شده و خود درخواست‌ها در نبود دسترسی خطا برمی‌گردانند.
  Future<void> check() async {
    if (sharedSession) return;
    await _verify();
  }

  Future<void> signIn(String username, String password) =>
      _verify(username: username, password: password);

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

  void signOut() {
    _request?.cancel();
    repository.clearSession();
    emit(const ScannerAccessState(ScannerAccessStatus.login));
  }

  @override
  Future<void> close() {
    _request?.cancel();
    repository.clearSession();
    return super.close();
  }
}
