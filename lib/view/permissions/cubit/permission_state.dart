import 'package:ocean_sys/model/UserModel/user_model.dart';
import 'package:ocean_sys/model/permission_list_model.dart';
import 'package:ocean_sys/model/role_model.dart';

/// نوع پایهٔ وضعیت‌های صفحهٔ مدیریت دسترسی‌ها.
abstract class PermissionState {}

/// هنوز درخواست دریافت داده‌های مدیریت دسترسی شروع نشده است.
class PermissionInitial extends PermissionState {}

/// کاربران، نقش‌ها و مجوزها در حال دریافت هستند.
class PermissionLoading extends PermissionState {}

/// داده‌های مورد نیاز برای نمایش کاربران، نقش‌ها و مجوزها را نگه می‌دارد.
class PermissionLoaded extends PermissionState {
  final List<UserModel> users;
  final List<RoleModel> roles;
  final List<PermissionListModel> permissions;

  PermissionLoaded({
    required this.users,
    required this.roles,
    required this.permissions,
  });
}

/// پیام خطای دریافت داده‌ها یا اعمال تغییرات را نگه می‌دارد.
class PermissionError extends PermissionState {
  final String message;

  PermissionError(this.message);
}

/// درخواست اعمال تغییرات روی کاربر یا نقش در حال انجام است.
class PermissionUpdating extends PermissionState {}

/// تغییر مجوزهای نقش یا کاربر با موفقیت انجام شده است.
class PermissionUpdated extends PermissionState {}

/// فعال یا غیرفعال کردن حساب موفق بوده و پیام آن آماده است.
class UserStatusUpdated extends PermissionState {
  final String message;
  UserStatusUpdated(this.message);
}

/// تغییر نقش کاربر موفق بوده و پیام آن آماده است.
class UserRoleUpdated extends PermissionState {
  final String message;
  UserRoleUpdated(this.message);
}
