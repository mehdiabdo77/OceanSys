import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/model/ScannerReports/scanner_monitor_model.dart';

/// قرارداد دریافت یک صفحه از داده با امکان لغو درخواست قبلی.
typedef ScannerPageLoader<T> = Future<ScannerMonitorPageData<T>> Function(String search, int page, CancelToken request);

/// موارد دریافت‌شده، شمارهٔ صفحهٔ بعد و وضعیت بارگیری یا خطا را نگه می‌دارد.
class ScannerPageState<T> {
  final List<T> items;
  final int? nextPage;
  final bool loading;
  final Object? error;

  ScannerPageState({List<T>? items, this.nextPage = 1, this.loading = false, this.error})
      : items = items ?? List<T>.empty();
}

/// جست‌وجو، تازه‌سازی و بارگیری صفحه‌های بعدی فهرست‌های گزارش را مدیریت می‌کند.
class ScannerPageCubit<T> extends Cubit<ScannerPageState<T>> {
  final ScannerPageLoader<T> loadPage;
  Timer? _debounce;
  CancelToken? _request;
  String _search = '';

  ScannerPageCubit(this.loadPage) : super(ScannerPageState<T>()) { refresh(); }

  /// جست‌وجوی قبلی را لغو می‌کند و تا مکث کوتاه کاربر در تایپ صبر می‌کند.
  void search(String query) {
    _search = query.trim();
    _request?.cancel();
    _debounce?.cancel();
    emit(ScannerPageState<T>(loading: true));
    _debounce = Timer(const Duration(milliseconds: 300), refresh);
  }

  /// فهرست را از صفحهٔ اول و با عبارت جست‌وجوی فعلی دوباره می‌خواند.
  Future<void> refresh() {
    _debounce?.cancel();
    _request?.cancel();
    return _fetch(1, []);
  }

  /// اگر صفحهٔ بعدی وجود دارد و بارگیری دیگری فعال نیست، موارد بعدی را می‌گیرد.
  Future<void> more() async {
    final page = state.nextPage;
    if (state.loading || page == null) return;
    await _fetch(page, state.items);
  }

  /// نتیجهٔ صفحه را به موارد قبلی اضافه می‌کند و پاسخ درخواست لغوشده را نادیده می‌گیرد.
  Future<void> _fetch(int page, List<T> previous) async {
    final request = _request = CancelToken();
    emit(ScannerPageState(items: previous, nextPage: page, loading: true));
    try {
      final result = await loadPage(_search, page, request);
      if (!isClosed && !request.isCancelled) {
        emit(ScannerPageState(items: List<T>.unmodifiable([...previous, ...result.items]), nextPage: result.nextPage));
      }
    } catch (error) {
      if (!isClosed && !request.isCancelled) emit(ScannerPageState(items: previous, nextPage: page, error: error));
    }
  }

  /// زمان‌بند جست‌وجو و درخواست در جریان را هنگام بستن کیوبیت لغو می‌کند.
  @override
  Future<void> close() {
    _debounce?.cancel();
    _request?.cancel();
    return super.close();
  }
}
