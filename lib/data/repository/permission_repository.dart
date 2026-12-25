import 'package:dio/dio.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/data/repository/user_repository.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'package:ocean_sys/model/UserModel/user_model.dart';
import 'package:ocean_sys/model/permission_list_model.dart';
import 'package:ocean_sys/model/role_model.dart';

/// فهرست کاربران، نقش‌ها و مجوزها را می‌گیرد و تغییرات مدیریت دسترسی را می‌فرستد.
class PermissionRepository {
  final DioService _dioService = DioService();
  final _storage = AppStorage.instance;
  final UserRepository _userRepository = UserRepository();

  /// کاربران را برای نمایش در صفحهٔ مدیریت دسترسی دریافت می‌کند.
  Future<List<UserModel>?> getAllUsers() async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        print("Token not found");
        return null;
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'GET',
      );
      final response = await _dioService.getMetode(
        ApiUrlConstant.getAllUserdata,
        options: options,
      );
      if (response.statusCode == 200) {
        List<UserModel> users = [];
        for (var item in response.data) {
          users.add(UserModel.fromjeson(item));
        }
        return users;
      } else {
        print("Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      showAppSnackBar('خطا', 'خطا در برقراری ارتباط با سرور: $e');
      return null;
    }
  }

  /// فهرست نقش‌های قابل انتخاب را از سرور می‌گیرد.
  Future<List<RoleModel>?> getRoles() async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        print("Token not found");
        return null;
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'GET',
      );
      final response = await _dioService.getMetode(
        ApiUrlConstant.getRoleList,
        options: options,
      );
      if (response.statusCode == 200) {
        List<RoleModel> roles = [];
        for (var item in response.data) {
          roles.add(RoleModel.fromJson(item));
        }
        return roles;
      } else {
        print("Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      showAppSnackBar('خطا', 'خطا در برقراری ارتباط با سرور: $e');
      return null;
    }
  }

  /// نقش‌ها را همراه مجوزهای فعلی هر نقش می‌گیرد.
  Future<List<RoleModel>?> getAllRolesPermissions() async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        print("Token not found");
        return null;
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'GET',
      );
      final response = await _dioService.getMetode(
        ApiUrlConstant.getAllRolesPermissions,
        options: options,
      );
      if (response.statusCode == 200) {
        List<RoleModel> roles = [];
        for (var item in response.data) {
          roles.add(RoleModel.fromJson(item));
        }
        return roles;
      } else {
        print("Error getAllRolesPermissions: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      showAppSnackBar('خطا', 'خطا در برقراری ارتباط با سرور: $e');
      return null;
    }
  }

  /// فهرست مجوزهایی را می‌گیرد که می‌توان روی نقش یا کاربر اعمال کرد.
  Future<List<PermissionListModel>?> getPermissions() async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        print("Token not found");
        return null;
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'GET',
      );
      final response = await _dioService.getMetode(
        ApiUrlConstant.getPermissionList,
        options: options,
      );
      if (response.statusCode == 200) {
        List<PermissionListModel> permissions = [];
        for (var item in response.data) {
          permissions.add(PermissionListModel.fromJson(item));
        }
        return permissions;
      } else {
        print("Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      showAppSnackBar('خطا', 'خطا در برقراری ارتباط با سرور: $e');
      return null;
    }
  }

  /// مجوزهای اختصاصی را با شناسهٔ کاربر برای ثبت می‌فرستد.
  Future<bool> editUserPermissions({
    required int userId,
    required List<Map<String, dynamic>> permissions,
  }) async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        print("Token not found");
        return false;
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'PUT',
      );
      final data = [
        {"permissions": permissions, "identifier": userId},
      ];
      print(
        "Sending editUserPermissions request to: ${ApiUrlConstant.editPermissionUser}",
      );
      print("Request data: $data");
      final response = await _dioService.putJson(
        data,
        ApiUrlConstant.editPermissionUser,
        options: options,
      );
      print("Response status code: ${response.statusCode}");
      print("Response data: ${response.data}");
      if (response.statusCode == 200) {
        showAppSnackBar('موفق', 'دسترسی‌ها با موفقیت ویرایش شد');
        return true;
      } else {
        showAppSnackBar(
          'خطا',
          'خطا در ویرایش دسترسی‌ها (کد: ${response.statusCode})',
        );
        return false;
      }
    } catch (e) {
      print("Error in editUserPermissions: $e");
      showAppSnackBar('خطا', 'خطا در برقراری ارتباط با سرور: $e');
      return false;
    }
  }

  /// تغییر مجوزهای یک نقش را با نام همان نقش برای ثبت می‌فرستد.
  Future<bool> editRolePermissions({
    required String roleName,
    required List<Map<String, dynamic>> permissions,
  }) async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        print("Token not found");
        return false;
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'PUT',
      );
      final data = [
        {"permissions": permissions, "identifier": roleName},
      ];
      print(
        "Sending editRolePermissions request to: ${ApiUrlConstant.editPermissionRole}",
      );
      print("Request data: $data");
      final response = await _dioService.putJson(
        data,
        ApiUrlConstant.editPermissionRole,
        options: options,
      );
      print("Response status code: ${response.statusCode}");
      print("Response data: ${response.data}");
      if (response.statusCode == 200) {
        showAppSnackBar('موفق', 'دسترسی‌های نقش با موفقیت ویرایش شد');
        return true;
      } else {
        showAppSnackBar(
          'خطا',
          'خطا در ویرایش دسترسی‌های نقش (کد: ${response.statusCode})',
        );
        return false;
      }
    } catch (e) {
      print("Error in editRolePermissions: $e");
      showAppSnackBar('خطا', 'خطا در برقراری ارتباط با سرور: $e');
      return false;
    }
  }

  /// فعال یا غیرفعال کردن حساب را به مخزن کاربران می‌سپارد.
  Future<Map<String, dynamic>?> updateUserStatus({
    required String username,
    required bool isActive,
  }) async {
    return await _userRepository.updateUserStatus(
      username: username,
      isActive: isActive,
    );
  }

  /// نام کاربر و نقش جدید را می‌فرستد و پیام موفقیت یا خطای سرور را برمی‌گرداند.
  Future<Map<String, dynamic>?> updateUserRole({
    required String username,
    required String roleName,
  }) async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        return {"success": false, "message": "توکن یافت نشد"};
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'PATCH',
      );

      final response = await _dioService.patchJson(
        ApiUrlConstant.changeUserRole,
        queryParameters: {'username': username, 'role_name': roleName},
        options: options,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        return {
          "success": true,
          "message":
              response.data?['message'] ?? "نقش کاربر با موفقیت تغییر کرد",
        };
      } else if (response.statusCode == 400 || response.statusCode == 422) {
        String errorMessage = "خطا در تغییر نقش کاربر";
        if (response.data != null && response.data['detail'] != null) {
          if (response.data['detail'] is List) {
            errorMessage = response.data['detail'][0]['msg'] ?? errorMessage;
          } else {
            errorMessage = response.data['detail'].toString();
          }
        }
        return {"success": false, "message": errorMessage};
      } else {
        return {
          "success": false,
          "message": response.statusMessage ?? "خطای سرور",
        };
      }
    } catch (e) {
      return {"success": false, "message": 'خطا در برقراری ارتباط با سرور: $e'};
    }
  }
}
