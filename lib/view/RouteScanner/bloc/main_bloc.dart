import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/bloc/main_event.dart';
import 'package:ocean_sys/view/RouteScanner/bloc/main_state.dart';

/// نوع پایهٔ رویدادهای ناوبری داخلی اسکنر.
abstract class MainEvent {}

/// شمارهٔ صفحهٔ فعال اسکنر را برای ناوبری داخلی نگه می‌دارد.
class MainBloc extends Bloc<MainEvent, MainState> {
  MainBloc() : super(MainState()) {
    on<MainChangePage>(_onChangePage);
  }

  /// شمارهٔ انتخاب‌شده را در وضعیت قرار می‌دهد تا صفحهٔ فعال عوض شود.
  void _onChangePage(MainChangePage event, Emitter<MainState> emit) {
    emit(state.copyWith(currentIndex: event.index));
  }
}
