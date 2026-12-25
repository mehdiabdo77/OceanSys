import 'package:ocean_sys/view/RouteScanner/bloc/main_bloc.dart';

/// رویداد انتخاب یک صفحهٔ دیگر در بخش اسکنر.
class MainChangePage extends MainEvent {
  final int index;
  MainChangePage(this.index);
}
