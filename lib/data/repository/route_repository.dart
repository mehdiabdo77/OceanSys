import 'package:dio/dio.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'package:ocean_sys/model/route_model.dart';

/// عملیات ثبت و حذف مسیر بازدید را به API مدیریت مسیر می‌فرستد.
class RouteRepository {
  final DioService _dioService = DioService();
  final _storage = AppStorage.instance;

  /// مسیر را به JSON تبدیل و برای ثبت ارسال می‌کند؛ نتیجه را هم به کاربر نشان می‌دهد.
  Future<bool> setRoute(RouteModel routeModel) async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        showAppSnackBar("خطا", "توکن احراز هویت یافت نشد");
        return false;
      }

      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'POST',
      );

      final response = await _dioService.postJson(
        routeModel.toJson(),
        ApiUrlConstant.setRoute,
        options: options,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showAppSnackBar("موفقیت", "مسیر با موفقیت ثبت شد");
        return true;
      } else {
        String message = response.statusMessage ?? "خطا در ثبت مسیر";
        if (response.data != null && response.data['detail'] != null) {
          message = response.data['detail'].toString();
        }
        showAppSnackBar("خطا", message);
        return false;
      }
    } catch (e) {
      showAppSnackBar("خطا", "خطا در ارتباط با سرور: $e");
      return false;
    }
  }

  /// شناسه‌های مسیر را در بدنهٔ درخواست حذف می‌فرستد و نتیجه را اعلام می‌کند.
  Future<bool> deleteRoute(RouteModel routeModel) async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        showAppSnackBar("خطا", "توکن احراز هویت یافت نشد");
        return false;
      }

      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
        method: 'DELETE',
      );

      // API برای حذف هم بدنه می‌خواهد؛ برای این درخواست مستقیماً از Dio استفاده می‌کنیم.
      final response = await _dioService.dio.delete(
        ApiUrlConstant.deleteRoute,
        data: routeModel.toJson(),
        options: options,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        showAppSnackBar("موفقیت", "مسیر با موفقیت حذف شد");
        return true;
      } else {
        String message = response.statusMessage ?? "خطا در حذف مسیر";
        if (response.data != null && response.data['detail'] != null) {
          message = response.data['detail'].toString();
        }
        showAppSnackBar("خطا", message);
        return false;
      }
    } catch (e) {
      if (e is DioError && e.response != null) {
        String message = e.response?.statusMessage ?? "خطا در حذف مسیر";
        if (e.response?.data != null && e.response?.data['detail'] != null) {
          message = e.response!.data['detail'].toString();
        }
        showAppSnackBar("خطا", message);
      } else {
        showAppSnackBar("خطا", "خطا در ارتباط با سرور: $e");
      }
      return false;
    }
  }
}
