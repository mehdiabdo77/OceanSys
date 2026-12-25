import 'package:dio/dio.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'package:ocean_sys/model/UserModel/user_model.dart';

/// دریافت اطلاعات حساب‌ها، ساخت کاربر و تغییر وضعیت کاربر را از طریق API انجام می‌دهد.
class UserRepository {
  final DioService _dioService = DioService();
  final _storage = AppStorage.instance;

  /// مشخصات و مجوزهای کاربری را می‌خواند که توکن فعلی متعلق به اوست.
  Future<UserModel?> getUserData() async {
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
        ApiUrlConstant.userdata,
        options: options,
      );
      if (response.statusCode == 200) {
        return UserModel.fromjeson(response.data);
      } else {
        print("Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      showAppSnackBar('خطا', 'خطا در برقراری ارتباط با سرور: $e');
      return null;
    }
  }

  /// اطلاعات حساب جدید را می‌فرستد و نتیجه را به شکل موفقیت و پیام برمی‌گرداند.
  Future<Map<String, dynamic>?> registerUser({
    required String username,
    required String firstName,
    required String lastName,
    required String password,
    required bool isActive,
    required String role,
  }) async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        print("Token not found");
        return null;
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'POST',
      );
      final data = {
        "username": username,
        "first_name": firstName,
        "last_name": lastName,
        "password": password,
        "isactive": isActive,
        "role": role,
      };

      final response = await _dioService.postJson(
        data,
        ApiUrlConstant.register,
        options: options,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "message": response.data['message'] ?? "کاربر با موفقیت ایجاد شد",
        };
      } else if (response.statusCode == 400 || response.statusCode == 422) {
        // برای استخراج پیام ارور ۴۲۲
        String errorMessage = "خطا در ثبت کاربر";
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

  /// فهرست کاربران را می‌گیرد؛ در صورت نبود توکن یا خطا، فهرست خالی می‌دهد.
  Future<List<UserModel>> getAllUsers() async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) return [];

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
        final List<dynamic> data = response.data;
        return data.map((e) => UserModel.fromjeson(e)).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching users: $e");
      return [];
    }
  }

  /// با نام کاربری مشخص، حساب را فعال یا غیرفعال می‌کند و پیام نتیجه را می‌دهد.
  Future<Map<String, dynamic>?> updateUserStatus({
    required String username,
    required bool isActive,
  }) async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        return {
          "success": false,
          "message": "توکن یافت نشد",
        };
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'PATCH',
      );

      final url = ApiUrlConstant.updateUserStatus(username);
      final response = await _dioService.patchJson(
        url,
        queryParameters: {'is_active': isActive},
        options: options,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        return {
          "success": true,
          "message": response.data?['message'] ??
              (isActive ? "کاربر با موفقیت فعال شد" : "کاربر با موفقیت غیرفعال شد"),
        };
      } else if (response.statusCode == 400 || response.statusCode == 422) {
        String errorMessage = "خطا در تغییر وضعیت کاربر";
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
      return {
        "success": false,
        "message": 'خطا در برقراری ارتباط با سرور: $e'
      };
    }
  }
}
