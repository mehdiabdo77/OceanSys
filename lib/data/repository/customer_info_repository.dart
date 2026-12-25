import 'package:dio/dio.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'package:ocean_sys/model/RouteScannerModel/customer_info_model.dart';

/// مشتریان مسیر بازدید را برای فهرست اسکنر از API دریافت می‌کند.
class CustomerInfoRepository {
  final DioService _dioService = DioService();
  final _storage = AppStorage.instance;

  /// پاسخ سرور را به مدل مشتری تبدیل می‌کند؛ نبود توکن یا خطا به فهرست خالی منجر می‌شود.
  Future<List<CustomerInfoModel>> getCustomerInfo() async {
    try {
      final token = _storage.read(StorageKey.token);
      if (token == null) {
        print("Token not found");
        return [];
      }
      final options = Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.json,
      );
      final response = await _dioService.getMetode(
        ApiUrlConstant.coustmoerinfo,
        options: options,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((e) => CustomerInfoModel.fromJson(e)).toList();
      } else {
        showAppSnackBar('خطا', 'خطا در دریافت اطلاعات');
        return [];
      }
    } catch (e) {
      showAppSnackBar('خطا', 'خطا در برقراری ارتباط با سرور');
      return [];
    }
  }
}
