import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/data/repository/permission_repository.dart';
import 'permission_state.dart';

/// داده‌ها و درخواست‌های صفحهٔ مدیریت کاربران، نقش‌ها و دسترسی‌ها را هماهنگ می‌کند.
class PermissionCubit extends Cubit<PermissionState> {
  final PermissionRepository repository = PermissionRepository();

  PermissionCubit() : super(PermissionInitial());

  /// کاربران، نقش‌ها و فهرست مجوزها را می‌گیرد؛ صفحه به هر سه فهرست نیاز دارد.
  Future<void> loadData() async {
    emit(PermissionLoading());
    try {
      final users = await repository.getAllUsers();
      final roles = await repository.getAllRolesPermissions();
      final permissions = await repository.getPermissions();

      if (users != null && roles != null && permissions != null) {
        emit(
          PermissionLoaded(
            users: users,
            roles: roles,
            permissions: permissions,
          ),
        );
      } else {
        emit(PermissionError("خطا در بارگذاری داده‌ها"));
      }
    } catch (e) {
      emit(PermissionError("خطا در بارگذاری داده‌ها: $e"));
    }
  }

  /// مجوزهای اختصاصی کاربر را ذخیره و بعد از موفقیت، فهرست‌ها را تازه می‌کند.
  Future<void> updateUserPermissions({
    required int userId,
    required List<Map<String, dynamic>> permissions,
  }) async {
    emit(PermissionUpdating());
    try {
      final success = await repository.editUserPermissions(
        userId: userId,
        permissions: permissions,
      );
      if (success) {
        emit(PermissionUpdated());
        await loadData();
      } else {
        emit(PermissionError("خطا در ویرایش دسترسی‌ها"));
      }
    } catch (e) {
      emit(PermissionError("خطا در ویرایش دسترسی‌ها: $e"));
    }
  }

  /// مجوزهای نقش را ذخیره و بعد از موفقیت، فهرست‌ها را تازه می‌کند.
  Future<void> updateRolePermissions({
    required String roleName,
    required List<Map<String, dynamic>> permissions,
  }) async {
    emit(PermissionUpdating());
    try {
      final success = await repository.editRolePermissions(
        roleName: roleName,
        permissions: permissions,
      );
      if (success) {
        emit(PermissionUpdated());
        await loadData();
      } else {
        emit(PermissionError("خطا در ویرایش دسترسی‌های نقش"));
      }
    } catch (e) {
      emit(PermissionError("خطا در ویرایش دسترسی‌های نقش: $e"));
    }
  }

  /// حساب را فعال یا غیرفعال می‌کند و نتیجه را به صفحه اعلام می‌کند.
  Future<void> updateUserStatus({
    required String username,
    required bool isActive,
  }) async {
    emit(PermissionUpdating());
    try {
      final result = await repository.updateUserStatus(
        username: username,
        isActive: isActive,
      );
      if (result != null && result['success'] == true) {
        emit(UserStatusUpdated(result['message']));
        await loadData();
      } else {
        emit(PermissionError(result?['message'] ?? "خطا در تغییر وضعیت کاربر"));
      }
    } catch (e) {
      emit(PermissionError("خطا در تغییر وضعیت کاربر: $e"));
    }
  }

  /// نقش کاربر را عوض می‌کند و در صورت موفقیت، داده‌های نمایش را دوباره می‌گیرد.
  Future<void> updateUserRole({
    required String username,
    required String roleName,
  }) async {
    emit(PermissionUpdating());
    try {
      final result = await repository.updateUserRole(
        username: username,
        roleName: roleName,
      );
      if (result != null && result['success'] == true) {
        emit(UserRoleUpdated(result['message']));
        await loadData();
      } else {
        emit(PermissionError(result?['message'] ?? "خطا در تغییر نقش کاربر"));
      }
    } catch (e) {
      emit(PermissionError("خطا در تغییر نقش کاربر: $e"));
    }
  }
}
