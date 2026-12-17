import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/model/ScannerReports/scanner_monitor_model.dart';

typedef ScannerPageLoader<T> = Future<ScannerMonitorPageData<T>> Function(String search, int page, CancelToken request);

class ScannerPageState<T> {
  final List<T> items;
  final int? nextPage;
  final bool loading;
  final Object? error;

  ScannerPageState({List<T>? items, this.nextPage = 1, this.loading = false, this.error})
      : items = items ?? List<T>.empty();
}

class ScannerPageCubit<T> extends Cubit<ScannerPageState<T>> {
  final ScannerPageLoader<T> loadPage;
  Timer? _debounce;
  CancelToken? _request;
  String _search = '';

  ScannerPageCubit(this.loadPage) : super(ScannerPageState<T>()) { refresh(); }

  void search(String query) {
    _search = query.trim();
    _request?.cancel();
    _debounce?.cancel();
    emit(ScannerPageState<T>(loading: true));
    _debounce = Timer(const Duration(milliseconds: 300), refresh);
  }

  Future<void> refresh() {
    _debounce?.cancel();
    _request?.cancel();
    return _fetch(1, []);
  }

  Future<void> more() async {
    final page = state.nextPage;
    if (state.loading || page == null) return;
    await _fetch(page, state.items);
  }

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

  @override
  Future<void> close() {
    _debounce?.cancel();
    _request?.cancel();
    return super.close();
  }
}
