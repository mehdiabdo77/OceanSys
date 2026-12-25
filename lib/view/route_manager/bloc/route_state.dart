/// نوع پایهٔ وضعیت‌های فرم مدیریت مسیر.
abstract class RouteState {}

/// فرم هنوز درخواست ثبت یا حذف نفرستاده است.
class RouteInitial extends RouteState {}

/// درخواست ثبت یا حذف در حال انجام است.
class RouteLoading extends RouteState {}

/// عملیات مسیر با موفقیت انجام شده و پیام نتیجه آماده است.
class RouteSuccess extends RouteState {
  final String message;
  RouteSuccess(this.message);
}

/// عملیات مسیر ناموفق بوده و پیام خطا آماده است.
class RouteFailure extends RouteState {
  final String error;
  RouteFailure(this.error);
}
