import 'dart:convert';
import 'package:dio/dio.dart';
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
import 'package:ocean_sys/model/RouteScannerModel/questionnaire_model.dart';
import 'package:ocean_sys/model/RouteScannerModel/task_complete.dart';
import 'package:ocean_sys/data/services/dio_service.dart';

class CustomerRepository {
  final storage = AppStorage.instance;

  Future<int?> sendDisActiveDescription(
    dynamic customerCode,
    String reason,
    String description, {
    required String? visitGroupId,
  }) async {
    final payload = DisactiveCustomerRequest(
      customerCode: customerCode.toString(),
      reason: reason,
      description: description,
    );
    return _postForVisit(
      ApiUrlConstant.disactiveCode,
      payload.toJson(),
      visitGroupId,
    );
  }

  Future<int?> taskComplete(
    var customerCode, {
    required String? visitGroupId,
  }) async {
    final payload = TaskComplete(customerCode: customerCode.toString());
    return _postForVisit(
      ApiUrlConstant.taskComplete,
      payload.toJson(),
      visitGroupId,
    );
  }

  Future<int?> sendCRMCustomerDescription(
    var customerCode,
    String description,
    bool customerVisit,
    bool ownerInShop,
    bool cooperation, {
    required String? visitGroupId,
  }) async {
    final payload = CRMCustomerDescriptionRequest(
      customerCode: customerCode.toString(),
      description: description,
      customerVisit: customerVisit,
      ownerInShop: ownerInShop,
      cooperation: cooperation,
    );
    return _postForVisit(
      ApiUrlConstant.crmCustomerDescription,
      payload.toJson(),
      visitGroupId,
    );
  }

  Future<int?> sendProductCategoryCustomer(
    var customerCode,
    List<String> selectedProducts, {
    required String? visitGroupId,
  }) async {
    final payload = ProductCategoryCustomer(
      customerCode: customerCode.toString(),
      sku: selectedProducts,
    );
    return _postForVisit(
      ApiUrlConstant.productCategory,
      payload.toJson(),
      visitGroupId,
    );
  }

  Future<int?> sendEditCustomer({
    required dynamic customerCode,
    required String? visitGroupId,
    String? nationalCode,
    int? roleCode,
    String? postalCode,
    String? customerBoard,
    String? customerName,
    String? address,
    String? mobileNumber,
    String? mobileNumber2,
    String? phoneNumber,
    required int storeArea,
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
    return _postForVisit(
      ApiUrlConstant.editCoustomerInfo,
      payload.toJson(),
      visitGroupId,
    );
  }

  Future<QuestionnaireOptions> getQuestionnaireOptions() async {
    final token = storage.read(StorageKey.token);
    final Response<dynamic> response = await DioService().getMetode(
      ApiUrlConstant.questionnaireOptions,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    if (response.statusCode != 200) {
      throw StateError('Could not load questionnaire options');
    }
    return QuestionnaireOptions.fromJson(response.data as Map<String, dynamic>);
  }

  Future<int?> sendQuestionnaire(
    QuestionnaireRequest payload, {
    List<String> photoPaths = const [],
    ProgressCallback? onSendProgress,
  }) async {
    final token = storage.read(StorageKey.token);
    final headers = {'Authorization': 'Bearer $token'};
    final service = DioService();
    if (photoPaths.isEmpty) {
      final Response<dynamic> response = await service.postJson(
        payload.toJson(),
        ApiUrlConstant.questionnaire,
        options: Options(
          headers: headers,
          contentType: Headers.jsonContentType,
        ),
      );
      return response.statusCode;
    }

    // Use the exact repeated key expected by the API (not photos[]).
    // Rebuild the form for each retry: MultipartFile streams are single-use.
    final form = FormData();
    form.fields.add(MapEntry('questionnaire', jsonEncode(payload.toJson())));
    for (final path in photoPaths) {
      form.files.add(MapEntry('photos', await MultipartFile.fromFile(path)));
    }
    try {
      final response = await service.dio.post<dynamic>(
        ApiUrlConstant.questionnaireWithPhotos,
        data: form,
        options: Options(
          headers: headers,
          followRedirects: false,
          sendTimeout: const Duration(seconds: 120),
          receiveTimeout: const Duration(seconds: 120),
        ),
        onSendProgress: onSendProgress,
      );
      return response.statusCode;
    } on DioError catch (error) {
      return error.response?.statusCode;
    }
  }

  Future<int?> _postForVisit(
    String url,
    Map<String, dynamic> payload,
    String? visitGroupId,
  ) async {
    if (visitGroupId == null) {
      showAppSnackBar(
        'خطا',
        'گروه بازدید مشخص نیست. فهرست مشتریان را دوباره دریافت کنید.',
      );
      return null;
    }
    return _postWithAuth(url, {...payload, 'VisitGroupID': visitGroupId});
  }

  Future<int?> _postWithAuth(String url, Map<String, dynamic> map) async {
    final token = storage.read(StorageKey.token);
    try {
      final response = await DioService().postJson(
        map,
        url,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return _handleResponse(response, url, map);
    } catch (e) {
      await _saveForOfflineSending(url, map, e.toString());
      return null;
    }
  }

  Future<int?> _handleResponse(
    var response,
    String url,
    Map<String, dynamic> map,
  ) async {
    if (response == null) {
      showAppSnackBar("خطا", "پاسخ سرور دریافت نشد (null)");
      await _saveForOfflineSending(url, map, "Null response");
      return null;
    }
    switch (response.statusCode) {
      case 200:
        showAppSnackBar("موفقیت", "اطلاعات با موفقیت ارسال شد");
        return response.statusCode;
      case 409:
        showAppSnackBar("خطا", "مشتری قبلا غیر فعال شده است");
        return response.statusCode;
      case 404:
        showAppSnackBar("خطا", "بازدید این مشتری در گروه انتخاب‌شده پیدا نشد");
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

  Future<void> _saveForOfflineSending(
    String url,
    Map<String, dynamic> map,
    String errorMessage,
  ) async {
    await LocalDb.insertRequest(url, jsonEncode(map));
    showAppSnackBar("ذخیره شد", "اطلاعات ذخیره شد و بعدا ارسال خواهد شد");
  }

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
