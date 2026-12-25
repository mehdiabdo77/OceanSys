import 'package:ocean_sys/model/UserModel/user_model.dart';

/// نوع پایهٔ وضعیت‌های حساب در منوی برنامه.
abstract class UserState {}

/// هنوز اطلاعات حساب درخواست نشده است.
class UserInitial extends UserState {}

/// اطلاعات حساب در حال دریافت است.
class UserLoading extends UserState {}

/// اطلاعات و مجوزهای دریافت‌شدهٔ حساب جاری.
class UserLoaded extends UserState {
  final UserModel user;

  UserLoaded(this.user);
}

/// پیام خطای دریافت اطلاعات حساب را نگه می‌دارد.
class UserError extends UserState {
  final String message;

  UserError(this.message);
}
