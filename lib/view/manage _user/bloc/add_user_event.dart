part of 'add_user_bloc.dart';

/// نوع پایهٔ رویدادهای ساخت حساب کاربری.
abstract class AddUserEvent {}

/// درخواست دریافت نقش‌های قابل انتخاب در فرم.
class FetchRolesEvent extends AddUserEvent {}

/// ورودی‌های فرم ساخت حساب را به بلوک تحویل می‌دهد.
class SubmitAddUserEvent extends AddUserEvent {
  final String username;
  final String firstName;
  final String lastName;
  final String password;
  final bool isActive;
  final String role;

  SubmitAddUserEvent({
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.password,
    required this.isActive,
    required this.role,
  });
}
