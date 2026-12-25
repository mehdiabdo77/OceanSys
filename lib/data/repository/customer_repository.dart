import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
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

/// خطای مکانی که سرور برای فرم گزارش می‌کند و متن آن به کاربر نمایش داده می‌شود.
class FormLocationException implements Exception {
  final String message;
  const FormLocationException(this.message);
}

/// فرم‌های مشتری را به API می‌فرستد و در نبود اتصال، آن‌ها را روی دستگاه نگه می‌دارد.
class CustomerRepository {
  final storage = AppStorage.instance;
  bool _sendingOffline = false;

  /// دلیل و توضیح غیرفعال‌سازی مشتری را برای گروه بازدید مشخص می‌فرستد.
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

  /// فقط تکمیل بازدید را می‌فرستد؛ این درخواست موقعیت گوشی را نمی‌خواند.
  Future<int?> taskComplete(
    var customerCode, {
    required String? visitGroupId,
  }) async {
    final payload = TaskComplete(customerCode: customerCode.toString());
    return _postForVisit(
      ApiUrlConstant.taskComplete,
      payload.toJson(),
      visitGroupId,
      captureLocation: false,
    );
  }

  /// توضیح CRM و پاسخ‌های مربوط به مراجعه، حضور مالک و همکاری را می‌فرستد.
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

  /// کد همهٔ دسته‌های انتخاب‌شده را در یک درخواست برای مشتری می‌فرستد.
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

  /// فیلدهای ویرایش‌شدهٔ مشتری را در قالب مورد انتظار API می‌فرستد.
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

  /// گزینه‌های رسمی پرسش‌نامه را می‌گیرد و در نبود اتصال از آخرین نسخهٔ ذخیره‌شده استفاده می‌کند.
  Future<QuestionnaireOptions> getQuestionnaireOptions() async {
    final token = storage.read(StorageKey.token);
    final url = ApiUrlConstant.questionnaireOptions;
    final cacheKey = 'questionnaireOptions:$url';
    final Response<dynamic> response = await DioService().getMetode(
      url,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;
      final options = QuestionnaireOptions.fromJson(data);
      try {
        await storage.write(cacheKey, jsonEncode(data));
      } catch (_) {
        // اگر ذخیره روی دستگاه ناموفق بود، گزینه‌های دریافتی هنوز قابل استفاده‌اند.
      }
      return options;
    }
    final cached = storage.read(cacheKey);
    if (_isOffline(response) && cached != null) {
      return QuestionnaireOptions.fromJson(jsonDecode(cached) as Map<String, dynamic>);
    }
    throw StateError('Could not load questionnaire options');
  }

  /// پرسش‌نامه را با موقعیت و عکس‌های اختیاری می‌فرستد؛ ۲۰۲ یعنی ذخیرهٔ محلی، نه تأیید سرور.
  Future<int?> sendQuestionnaire(
    QuestionnaireRequest payload, {
    List<String> photoPaths = const [],
    ProgressCallback? onSendProgress,
  }) async {
    final token = storage.read(StorageKey.token);
    final username = storage.read(StorageKey.username);
    final url = photoPaths.isEmpty
        ? ApiUrlConstant.questionnaire
        : ApiUrlConstant.questionnaireWithPhotos;
    final map = await _withFormLocation(payload.toJson());
    final response = await _sendRequest(
      url,
      map,
      token,
      photoPaths,
      onSendProgress,
    );
    final locationError = _locationError(response);
    if (locationError != null) throw FormLocationException(locationError);
    if (_isOffline(response)) {
      await _saveForOfflineSending(url, map, username, photoPaths);
      return 202; // فرم فقط روی دستگاه ذخیره شده و سرور هنوز آن را تأیید نکرده است.
    }
    return response.statusCode;
  }

  /// بدون عکس، بدنهٔ JSON می‌فرستد؛ با عکس، فرم و فایل‌ها را یکجا می‌فرستد.
  Future<Response<dynamic>> _sendRequest(
    String url,
    Map<String, dynamic> map,
    String? token,
    List<String> photoPaths, [
    ProgressCallback? onSendProgress,
  ]) async {
    final headers = {'Authorization': 'Bearer $token'};
    final service = DioService();
    if (photoPaths.isEmpty) {
      return await service.postJson(
        map,
        url,
        options: Options(headers: headers, contentType: Headers.jsonContentType),
      );
    }

    // برای هر تلاش از نو می‌سازیم؛ جریان خواندن فایل‌ها یک‌بارمصرف است.
    final form = FormData();
    form.fields.add(MapEntry('questionnaire', jsonEncode(map)));
    for (final photoPath in photoPaths) {
      form.files.add(MapEntry('photos', await MultipartFile.fromFile(photoPath)));
    }
    try {
      return await service.dio.post<dynamic>(
        url,
        data: form,
        options: Options(
          headers: headers,
          followRedirects: false,
          sendTimeout: const Duration(seconds: 120),
          receiveTimeout: const Duration(seconds: 120),
        ),
        onSendProgress: onSendProgress,
      );
    } on DioException catch (error) {
      return error.response ?? Response(requestOptions: error.requestOptions);
    }
  }

  /// زمان ثبت را با قالب UTC می‌گذارد و اگر مختصات معتبر باشد، آن را هم اضافه می‌کند.
  Future<Map<String, dynamic>> _withFormLocation(Map<String, dynamic> map) async {
    final payload = {
      ...map,
      'captured_at': DateTime.now().toUtc().toIso8601String(),
    };
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            timeLimit: Duration(seconds: 15),
          ),
        );
        final lat = position.latitude;
        final lng = position.longitude;
        if (lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180 &&
            (lat != 0 || lng != 0)) {
          return {
            ...payload,
            'form_location': {'lat': lat, 'lng': lng},
          };
        }
      }
    } catch (_) {
      // بدون مختصات هم درخواست ساخته می‌شود؛ سرور تعیین می‌کند GPS الزامی است یا نه.
    }
    return payload;
  }

  /// پاسخ‌های بدون کد معتبر را به‌عنوان نبود اتصال به سرور در نظر می‌گیرد.
  bool _isOffline(Response<dynamic> response) =>
      response.statusCode == null ||
      response.statusCode == 0 ||
      response.statusCode == -1;

  /// خطای مکانی شناخته‌شدهٔ سرور را به پیام فارسی تبدیل می‌کند.
  String? _locationError(Response<dynamic> response) {
    final data = response.data;
    if (response.statusCode != 422 || data is! Map || data['detail'] is! Map) {
      return null;
    }
    final detail = data['detail'] as Map;
    final limit = detail['max_distance_meters'];
    switch (detail['code']) {
      case 'form_location_required':
        return 'برای ثبت فرم، GPS و دسترسی موقعیت را فعال کنید و در محل مشتری دوباره فرم را بفرستید.';
      case 'form_location_too_far':
        return 'فاصلهٔ شما از مشتری ${detail['distance_meters']} متر است؛ حداکثر فاصلهٔ مجاز $limit متر است. فرم را در محدودهٔ مشتری دوباره ثبت کنید.';
      default:
        return null;
    }
  }

  /// فقط اگر شناسهٔ گروه بازدید مشخص باشد، آن را به بدنه اضافه و درخواست را ارسال می‌کند.
  Future<int?> _postForVisit(
    String url,
    Map<String, dynamic> payload,
    String? visitGroupId, {
    bool captureLocation = true,
  }) async {
    if (visitGroupId == null) {
      showAppSnackBar(
        'خطا',
        'گروه بازدید مشخص نیست. فهرست مشتریان را دوباره دریافت کنید.',
      );
      return null;
    }
    return _postWithAuth(
      url,
      {...payload, 'VisitGroupID': visitGroupId},
      captureLocation: captureLocation,
    );
  }

  /// درخواست را با توکن می‌فرستد و طبق پاسخ، پیام مناسب یا ذخیرهٔ آفلاین را انجام می‌دهد.
  Future<int?> _postWithAuth(
    String url,
    Map<String, dynamic> map, {
    required bool captureLocation,
  }) async {
    final token = storage.read(StorageKey.token);
    final username = storage.read(StorageKey.username);
    final payload = captureLocation ? await _withFormLocation(map) : map;
    final response = await _sendRequest(url, payload, token, const []);
    final locationError = _locationError(response);
    if (locationError != null) {
      showAppSnackBar(
        'خطا',
        locationError,
        borderColor: Colors.red,
        borderWidth: 3,
      );
      return response.statusCode;
    }
    if (_isOffline(response)) {
      try {
        await _saveForOfflineSending(url, payload, username, const []);
        showAppSnackBar(
          'ذخیره شد',
          captureLocation
              ? 'فرم آفلاین ذخیره شد؛ موقعیت هنگام ارسال بررسی می‌شود.'
              : 'تکمیل بازدید در صف ارسال ذخیره شد.',
        );
      } catch (_) {
        showAppSnackBar('خطا', 'فرم آفلاین ذخیره نشد. دوباره تلاش کنید.');
      }
      return response.statusCode;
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

  /// بدنه را با نام کاربر در صف می‌گذارد و در صورت وجود عکس، کپی محلی آن‌ها را نگه می‌دارد.
  Future<void> _saveForOfflineSending(
    String url,
    Map<String, dynamic> map,
    String? username,
    List<String> photoPaths,
  ) async {
    if (username == null || username.isEmpty) {
      throw StateError('No signed-in user');
    }
    Directory? folder;
    final copies = <String>[];
    try {
      if (photoPaths.isNotEmpty) {
        final support = await getApplicationSupportDirectory();
        final root = await Directory(
          path.join(support.path, 'pending_questionnaire_photos'),
        ).create(recursive: true);
        folder = await root.createTemp('request_');
        for (var index = 0; index < photoPaths.length; index++) {
          final photoPath = photoPaths[index];
          final copy = await File(photoPath).copy(
            path.join(folder.path, '$index${path.extension(photoPath)}'),
          );
          copies.add(copy.path);
        }
      }
      await LocalDb.insertRequest(
        url,
        jsonEncode(map),
        username: username,
        photoPaths: copies.isEmpty ? null : jsonEncode(copies),
      );
    } catch (_) {
      if (folder != null) await _deletePhotoFolder(folder);
      rethrow;
    }
  }

  /// تلاش می‌کند پوشهٔ کپی عکس‌های یک درخواست را پاک کند.
  Future<void> _deletePhotoFolder(Directory folder) async {
    try {
      await folder.delete(recursive: true);
    } on FileSystemException {
      // ناموفق بودن پاک‌سازی فایل‌ها نتیجهٔ ثبت یا ارسال صف را عوض نمی‌کند.
    }
  }

  /// ارسال مجدد صف را شروع می‌کند و نمی‌گذارد دو ارسال هم‌زمان اجرا شوند.
  Future<void> sendOfflineRequest() async {
    if (_sendingOffline) return;
    _sendingOffline = true;
    try {
      await _sendOfflineRequests();
    } finally {
      _sendingOffline = false;
    }
  }

  /// درخواست‌های فرم را برای کاربر فعلی (و رکوردهای قدیمیِ بدون نام کاربر) دوباره می‌فرستد.
  /// موارد موفق پاک و موارد ردشده از نظر موقعیت از تلاش‌های بعدی کنار گذاشته می‌شوند.
  Future<void> _sendOfflineRequests() async {
    final token = storage.read(StorageKey.token);
    final username = storage.read(StorageKey.username);
    if (token == null || token.isEmpty) {
      showAppSnackBar(
        "خطا",
        "توکن معتبر برای ارسال درخواست‌های آفلاین وجود ندارد",
      );
      return;
    }
    final urls = {
      ApiUrlConstant.disactiveCode,
      ApiUrlConstant.taskComplete,
      ApiUrlConstant.crmCustomerDescription,
      ApiUrlConstant.productCategory,
      ApiUrlConstant.editCoustomerInfo,
      ApiUrlConstant.questionnaire,
      ApiUrlConstant.questionnaireWithPhotos,
    };
    final requests = (await LocalDb.getPendingRequests(
      includeLocationRejected: true,
    )).where(
      (req) =>
          urls.contains(req['url']) &&
          (req['username'] == null || req['username'] == username),
    );
    if (requests.isEmpty) {
      showAppSnackBar("اطلاع", "درخواست آفلاینی برای ارسال وجود ندارد");
      return;
    }
    int successCount = 0;
    int failCount = 0;
    int locationFailCount = 0;
    int previouslyRejected = 0;
    for (final req in requests) {
      if (req['location_rejection'] != null) {
        previouslyRejected++;
        continue;
      }
      try {
        final id = req['id'] as int;
        final url = req['url'] as String;
        final payload =
            jsonDecode(req['payload'] as String) as Map<String, dynamic>;
        final rawPhotos = req['photo_paths'] as String?;
        final photos = rawPhotos == null
            ? const <String>[]
            : List<String>.from(jsonDecode(rawPhotos) as List);
        // همان زمان و مختصات ذخیره‌شده را می‌فرستیم؛ GPS دوباره خوانده نمی‌شود.
        final response = await _sendRequest(url, payload, token, photos);
        if (response.statusCode == 200) {
          await LocalDb.deletePendingRequest(id);
          if (photos.isNotEmpty) {
            await _deletePhotoFolder(Directory(path.dirname(photos.first)));
          }
          successCount++;
        } else {
          final locationError = _locationError(response);
          if (locationError != null) {
            await LocalDb.markLocationRejected(id, locationError);
            locationFailCount++;
          }
          failCount++;
        }
      } catch (_) {
        failCount++;
      }
    }
    final blockedCount = locationFailCount + previouslyRejected;
    if (blockedCount > 0) {
      showAppSnackBar(
        'ارسال آفلاین',
        '$successCount ارسال شد، ${failCount - locationFailCount} آمادهٔ تلاش دوباره است. '
        'موقعیت $blockedCount فرم تأیید نشده و دوباره ارسال نمی‌شود؛ '
        'در محل مشتری فرم را از نو ثبت کنید.',
        borderColor: Colors.orange,
        borderWidth: 2,
      );
    } else if (successCount > 0 && failCount == 0) {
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
