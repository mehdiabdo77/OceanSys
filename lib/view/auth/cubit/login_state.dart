/// نوع پایهٔ وضعیت‌های صفحهٔ ورود.
abstract class LoginState {}

/// فرم ورود در وضعیت اولیه و آمادهٔ ورود اطلاعات است.
class LoginInitial extends LoginState {}

/// درخواست ورود در حال انجام است.
class LoginLoading extends LoginState {}

/// سرور ورود را تأیید کرده و اطلاعات نشست ذخیره شده است.
class LoginSuccess extends LoginState {}

/// پیام خطای ورود یا ذخیرهٔ تنظیمات را نگه می‌دارد.
class LoginError extends LoginState {
  final String message;

  LoginError(this.message);
}
