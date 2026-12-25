part of 'add_user_bloc.dart';

/// نوع پایهٔ وضعیت‌های فرم ساخت حساب.
abstract class AddUserState {}

/// هنوز کاری برای بارگیری نقش یا ثبت حساب انجام نشده است.
class AddUserInitial extends AddUserState {}

/// دریافت نقش‌ها یا ثبت حساب در حال انجام است.
class AddUserLoading extends AddUserState {}

/// نقش‌های دریافت‌شده برای نمایش در فرم آماده‌اند.
class RolesLoadedState extends AddUserState {
  final List<RoleModel> roles;
  RolesLoadedState(this.roles);
}

/// پیام خطای دریافت نقش‌ها را نگه می‌دارد.
class RolesErrorState extends AddUserState {
  final String message;
  RolesErrorState(this.message);
}

/// ایجاد حساب موفق بوده و پیام تأیید آمادهٔ نمایش است.
class AddUserSuccess extends AddUserState {
  final String message;
  AddUserSuccess(this.message);
}

/// ایجاد حساب ناموفق بوده و پیام خطا آمادهٔ نمایش است.
class AddUserFailure extends AddUserState {
  final String error;
  AddUserFailure(this.error);
}
