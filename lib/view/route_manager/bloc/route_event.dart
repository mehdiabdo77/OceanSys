import 'package:ocean_sys/model/route_model.dart';

/// نوع پایهٔ فرمان‌های ثبت و حذف مسیر.
abstract class RouteEvent {}

/// مسیری را که باید ثبت شود، به بلوک تحویل می‌دهد.
class RouteAddSubmitted extends RouteEvent {
  final RouteModel route;
  RouteAddSubmitted(this.route);
}

/// مسیری را که باید حذف شود، به بلوک تحویل می‌دهد.
class RouteDeleteSubmitted extends RouteEvent {
  final RouteModel route;
  RouteDeleteSubmitted(this.route);
}
