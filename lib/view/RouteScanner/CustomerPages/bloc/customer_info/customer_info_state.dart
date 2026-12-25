import 'package:ocean_sys/model/RouteScannerModel/customer_info_model.dart';

/// نوع پایهٔ وضعیت‌های فهرست مشتریان.
abstract class CustomerInfoState {}

/// هنوز درخواست دریافت فهرست مشتریان شروع نشده است.
class CustomerInfoInitial extends CustomerInfoState {}

/// فهرست مشتریان در حال بارگیری است.
class CustomerInfoLoading extends CustomerInfoState {}

/// فهرست مشتریان آمادهٔ نمایش است.
class CustomerInfoLoaded extends CustomerInfoState {
  final List<CustomerInfoModel> customers;

  CustomerInfoLoaded(this.customers);
}

/// پیام خطای بارگیری مشتریان را نگه می‌دارد.
class CustomerInfoError extends CustomerInfoState {
  final String message;

  CustomerInfoError(this.message);
}
