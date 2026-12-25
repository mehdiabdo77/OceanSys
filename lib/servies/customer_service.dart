import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/database/local_db.dart';
import 'package:ocean_sys/model/RouteScannerModel/CRM_customer_description.dart';
import 'package:ocean_sys/model/RouteScannerModel/customer_edit_model.dart';
import 'package:ocean_sys/model/RouteScannerModel/disactive_customer_request.dart';
import 'package:ocean_sys/model/RouteScannerModel/product_category_customer.dart';
import 'package:ocean_sys/model/RouteScannerModel/task_complete.dart';
import 'package:ocean_sys/data/services/dio_service.dart';

/// سرویس قدیمی فرم‌های مشتری؛ مسیر فعلی اسکنر از مخزن مشتری استفاده می‌کند.
class CustomerService {
  final storage = AppStorage.instance;

  /// دلیل و توضیح غیرفعال‌سازی را برای کد مشتری می‌فرستد.
  Future<int?> sendDisActiveDescription(
    dynamic customerCode,
    String reason,
    String description,
  ) async {
    final payload = DisactiveCustomerRequest(
      customerCode: customerCode.toString(),
      reason: reason,
      description: description,
    );
    return _postWithAuth(ApiUrlConstant.disactiveCode, payload.toJson());
  }

  /// تکمیل بازدید را فقط با کد مشتری می‌فرستد.
  Future<int?> taskComplete(var customerCode) async {
    final payload = TaskComplete(customerCode: customerCode.toString());

    return _postWithAuth(ApiUrlConstant.taskComplete, payload.toJson());
  }

  /// توضیح CRM و پاسخ‌های مربوط به وضعیت مراجعه را می‌فرستد.
  Future<int?> sendCRMCustomerDescription(
    var customerCode,
    String description,
    bool customerVisit,
    bool ownerInShop,
    bool cooperation,
  ) async {
    final payload = CRMCustomerDescriptionRequest(
      customerCode: customerCode.toString(),
      description: description,
      customerVisit: customerVisit,
      ownerInShop: ownerInShop,
      cooperation: cooperation,
    );

    return _postWithAuth(
      ApiUrlConstant.crmCustomerDescription,
      payload.toJson(),
    );
  }

  /// دسته‌های محصول انتخاب‌شده را برای مشتری می‌فرستد.
  Future<int?> sendProductCategoryCustomer(
    var customerCode,
    List<String> selectedProducts,
  ) async {
    final payload = ProductCategoryCustomer(
      customerCode: customerCode.toString(),
      sku: selectedProducts,
    );

    return _postWithAuth(ApiUrlConstant.productCategory, payload.toJson());
  }

  /// فیلدهای ویرایش‌شدهٔ مشتری را برای ثبت می‌فرستد.
  Future<int?> sendEditCustomer({
    required dynamic customerCode,
    required String nationalCode,
    required int? roleCode,
    required String postalCode,
    required String customerBoard,
    required String customerName,
    required String address,
    required String mobileNumber,
    required String mobileNumber2,
    required String phoneNumber,
    required int? storeArea,
  }) async {
    final payload = CustomerEditModel(
      customerCode: customerCode,
      nationalCode: nationalCode,
      roleCode: roleCode,
      postalCode: postalCode,
      customerBoard: customerBoard,
      customerName: customerName,
      address: address,
      mobileNumber: mobileNumber,
      mobileNumber2: mobileNumber2,
      phoneNumber: phoneNumber,
      storeArea: storeArea,
    );
    return _postWithAuth(ApiUrlConstant.editCoustomerInfo, payload.toJson());
  }

  /// درخواست را با توکن می‌فرستد و در خطای ارسال آن را در صف می‌گذارد.
  Future<int?> _postWithAuth(String url, Map<String, dynamic> map) async {
    final token = storage.read(StorageKey.token);
    if (kDebugMode) {
      print('[CustomerService] Sending request to $url');
    }

    try {
      final response = await DioService().postJson(
        map,
        url,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return await _handleResponse(response, url, map);
    } catch (e) {
      if (kDebugMode) {
        print('[CustomerService] Exception: $e');
      }
      await _saveForOfflineSending(url, map, e.toString());
      return null;
    }
  }

  /// برای پاسخ موفق، خطای سرور یا نبود اتصال، پیام و اقدام مناسب را انتخاب می‌کند.
  Future<int?> _handleResponse(
    var response,
    String url,
    Map<String, dynamic> map,
  ) async {
    // اگر پاسخی نرسیده باشد، بدنه برای تلاش بعدی در صف می‌ماند.
    if (response == null) {
      print('[CustomerEditController] DioService returned null response');
      showAppSnackBar("خطا", "پاسخ سرور دریافت نشد (null)");
      await _saveForOfflineSending(url, map, "Null response");
      return null;
    }

    // بر اساس کد پاسخ، ثبت را تأیید می‌کنیم یا درخواست را در صف می‌گذاریم.
    switch (response.statusCode) {
      case 200:
        showAppSnackBar("موفقیت", "اطلاعات با موفقیت ارسال شد");
        return response.statusCode;

      case 400:
        showAppSnackBar("خطا", "مشتری قبلا غیر فعال شده است");
        return response.statusCode;

      case 0:
      case 1:
      case -1:
        showAppSnackBar(
          "خطا",
          "اینترنت یا سرور قطع است بعد اطلاعات ذخیره میشود",
        );
        await _saveForOfflineSending(
          url,
          map,
          "Network error: ${response.statusCode}",
        );
        return response.statusCode;

      default:
        showAppSnackBar(
          "خطا",
          "${response.statusMessage}",
          borderColor: Colors.red,
          borderWidth: 3,
        );
        return response.statusCode;
    }
  }

  /// نشانی و بدنهٔ درخواست را برای ارسال بعدی در SQLite نگه می‌دارد.
  Future<void> _saveForOfflineSending(
    String url,
    Map<String, dynamic> map,
    String errorMessage,
  ) async {
    await LocalDb.insertRequest(url, jsonEncode(map));
    showAppSnackBar("ذخیره شد", "اطلاعات ذخیره شد و بعدا ارسال خواهد شد");
  }

  /// صف را دوباره می‌فرستد و فقط درخواست‌های تأییدشده را پاک می‌کند.
  Future<void> sendOfflineRequest() async {
    final token = storage.read(StorageKey.token);

    if (token == null || token.isEmpty) {
      showAppSnackBar(
        "خطا",
        "توکن معتبر برای ارسال درخواست‌های آفلاین وجود ندارد",
      );
      return;
    }

    final requests = await LocalDb.getPendingRequests();

    if (requests.isEmpty) {
      showAppSnackBar("اطلاع", "درخواست آفلاینی برای ارسال وجود ندارد");
      return;
    }

    int successCount = 0;
    int failCount = 0;

    for (var req in requests) {
      final url = req['url'];
      final payload = jsonDecode(req['payload']);
      final id = req['id'];

      try {
        final response = await DioService().postJson(
          payload,
          url,
          options: Options(headers: {'Authorization': 'Bearer $token'}),
        );

        if (response?.statusCode == 200) {
          await LocalDb.deletePendingRequest(id);

          successCount++;
        } else {
          failCount++;
        }
      } catch (e) {
        failCount++;
      }
    }

    // نمایش خلاصه به کاربر
    if (successCount > 0 && failCount == 0) {
      showAppSnackBar("موفقیت", "$successCount درخواست با موفقیت ارسال شد");
    } else if (successCount > 0 && failCount > 0) {
      showAppSnackBar(
        "ارسال ناقص",
        "$successCount درخواست ارسال شد، $failCount درخواست ناموفق بود",
        borderColor: Colors.orange,
        borderWidth: 2,
      );
    } else {
      showAppSnackBar(
        "خطا",
        "ارسال درخواست‌های آفلاین ناموفق بود",
        borderColor: Colors.red,
        borderWidth: 3,
      );
    }
  }
}
