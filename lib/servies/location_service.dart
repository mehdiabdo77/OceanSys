import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/model/point_model.dart';
import 'package:ocean_sys/data/services/dio_service.dart';

/// مدل موقعیت آماده را از طریق API نقطه ثبت می‌کند؛ خودش GPS نمی‌خواند.
class LocationService {
  final storage = AppStorage.instance;

  /// مختصات ورودی را با توکن می‌فرستد و نتیجه را به کاربر اعلام می‌کند.
  Future<void> sendUserLocation(LatAndlongModel payload) async {
    final token = storage.read(StorageKey.token);
    try {
      final response = await DioService().postJson(
        payload.toJson(),
        ApiUrlConstant.latAndLong,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        showAppSnackBar("موفقیت", "اطلاعات با موفقیت ارسال شد");
      } else {
        showAppSnackBar(
          "خطا",
          "${response.statusMessage}",
          borderColor: Colors.red,
          borderWidth: 3,
        );
      }
    } catch (e) {
      showAppSnackBar("خطا", e.toString());
      return;
    }
  }
}
