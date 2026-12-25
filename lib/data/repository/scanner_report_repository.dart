import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'package:ocean_sys/model/RouteScannerModel/scanner_report_model.dart';
import 'package:ocean_sys/model/ScannerReports/scanner_monitor_model.dart';

/// نشست گزارش و درخواست‌های فهرست، جزئیات، تاریخچه، عکس و پایش را مدیریت می‌کند.
class ScannerReportRepository {
  final Dio _dio;
  String? _token;

  ScannerReportRepository({
    required DioService dioService,
    String? sessionToken,
  }) : _dio = dioService.dio,
       _token = sessionToken;

  /// توکن نشست گزارش را در همین مخزن پاک می‌کند.
  void clearSession() {
    _token = null;
  }

  /// نشان می‌دهد توکنی در مخزن هست؛ اعتبارش را سرور تعیین می‌کند.
  bool get hasSession => _token != null && _token!.isNotEmpty;

  /// با نام کاربری و رمز وارد می‌شود و توکن برگشتی را برای درخواست‌های بعد نگه می‌دارد.
  Future<void> signIn(
    String username,
    String password,
    CancelToken cancelToken,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiUrlConstant.scannerReportToken,
      data: {'username': username, 'password': password},
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        followRedirects: false,
      ),
      cancelToken: cancelToken,
    );

    final token = response.data?['access_token'];

    if (token is! String || token.isEmpty) {
      throw const FormatException('Invalid token response');
    }

    if (!cancelToken.isCancelled) {
      _token = token;
    }
  }

  /// از سرور می‌پرسد آیا نشست فعلی اجازهٔ دیدن گزارش‌ها را دارد.
  Future<void> checkAccess(CancelToken cancelToken) async {
    final response = await _get<Map<String, dynamic>>(
      ApiUrlConstant.scannerReportAccess,
      cancelToken,
    );

    if (response['has_access'] != true) {
      throw const FormatException('Invalid access response');
    }
  }

  /// درخواست GET را با توکن گزارش و امکان لغو می‌فرستد و پاسخ خالی را نمی‌پذیرد.
  Future<T> _get<T>(
    String url,
    CancelToken cancelToken, {
    Map<String, dynamic>? query,
    ResponseType responseType = ResponseType.json,
  }) async {
    if (!hasSession) {
      throw const ScannerReportNoSession();
    }

    final response = await _dio.get<T>(
      url,
      queryParameters: query,
      options: Options(
        headers: {'Authorization': 'Bearer $_token'},
        responseType: responseType,
        followRedirects: false,
      ),
      cancelToken: cancelToken,
    );

    if (response.data == null) {
      throw const FormatException('Empty server response');
    }

    return response.data as T;
  }

  /// فهرست مشتریان گزارش را با فیلتر جست‌وجوی اختیاری می‌گیرد.
  Future<List<ScannerReportCustomer>> customers(
    String search, {
    required CancelToken cancelToken,
  }) async {
    final data = await _get<List<dynamic>>(
      ApiUrlConstant.scannerReportCustomers,
      cancelToken,
      query: {if (search.isNotEmpty) 'search': search},
    );

    return data
        .map(
          (item) =>
              ScannerReportCustomer.fromJson(item as Map<String, dynamic>),
        )
        .toList(growable: false);
  }

  /// جزئیات گزارش یک مشتری را با کد مشتری دریافت می‌کند.
  Future<ScannerReportDetail> detail(
    int code, {
    required CancelToken cancelToken,
  }) async {
    final data = await _get<Map<String, dynamic>>(
      ApiUrlConstant.scannerReportCustomer(code),
      cancelToken,
    );

    return ScannerReportDetail.fromJson(data);
  }

  /// یک بخش از تاریخچه را می‌گیرد؛ شناسهٔ مرزی برای خواندن رکوردهای قدیمی‌تر است.
  Future<ScannerReportSlice<ScannerReportRecord>> history(
    int code,
    ScannerReportSection section, {
    int? beforeId,
    required CancelToken cancelToken,
  }) async {
    final data = await _get<Map<String, dynamic>>(
      ApiUrlConstant.scannerReportHistory(code, section.name),
      cancelToken,
      query: {if (beforeId != null) 'before_id': beforeId},
    );

    return ScannerReportSlice.fromJson(data, ScannerReportRecord.fromJson);
  }

  /// فهرست عکس‌ها را می‌گیرد؛ می‌توان آن را به یک پرسش‌نامه یا پیش‌نمایش محدود کرد.
  Future<ScannerReportSlice<ScannerReportPhoto>> photos(
    int code, {
    int? beforeId,
    int? questionnaireId,
    bool preview = false,
    required CancelToken cancelToken,
  }) async {
    final data = await _get<Map<String, dynamic>>(
      ApiUrlConstant.scannerReportPhotos(code),
      cancelToken,
      query: {
        if (beforeId != null) 'before_id': beforeId,
        if (questionnaireId != null) 'questionnaire_id': questionnaireId,
        if (preview) 'limit': 3,
      },
    );

    return ScannerReportSlice.fromJson(data, ScannerReportPhoto.fromJson);
  }

  /// بایت‌های تصویر اصلی یا تصویر کوچک را از مسیر دارای احراز هویت می‌گیرد.
  Future<Uint8List> photo(
    int code,
    int photoId, {
    bool thumbnail = false,
    required CancelToken cancelToken,
  }) async {
    final bytes = await _get<List<int>>(
      ApiUrlConstant.scannerReportPhoto(code, photoId),
      cancelToken,
      query: {if (thumbnail) 'thumbnail': true},
      responseType: ResponseType.bytes,
    );

    return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  }

  /// یک صفحه از نام کاربران را برای روز و جست‌وجوی انتخاب‌شده دریافت می‌کند.
  Future<ScannerMonitorPageData<String>> usernames(
    DateTime day,
    String search,
    int page,
    CancelToken cancelToken,
  ) async {
    final data = await _get<Map<String, dynamic>>(
      ApiUrlConstant.scannerMonitorUsernames,
      cancelToken,
      query: {
        'day': _isoDay(day),
        'page': page,
        if (search.isNotEmpty) 'search': search,
      },
    );

    return ScannerMonitorPageData.fromJson(data, (item) => item as String);
  }

  /// یک صفحه از نقاط ثبت‌شدهٔ کاربر را برای تاریخ انتخاب‌شده می‌گیرد.
  Future<ScannerMonitorPageData<ScannerMonitorPoint>> points(
    DateTime day,
    String username,
    int page,
    CancelToken cancelToken,
  ) async {
    final data = await _get<Map<String, dynamic>>(
      ApiUrlConstant.scannerMonitorPoints,
      cancelToken,
      query: {'day': _isoDay(day), 'username': username, 'page': page},
    );

    return ScannerMonitorPageData.fromJson(
      data,
      (item) => ScannerMonitorPoint.fromJson(item as Map<String, dynamic>),
    );
  }

  /// تاریخ را بدون ساعت به قالب سال-ماه-روز مورد انتظار API تبدیل می‌کند.
  static String _isoDay(DateTime day) {
    final year = day.year.toString().padLeft(4, '0');
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');

    return '$year-$month-$date';
  }
}

/// خطایی که هنگام فرستادن درخواست گزارش بدون توکن رخ می‌دهد.
class ScannerReportNoSession implements Exception {
  const ScannerReportNoSession();
}

/// خطاهای نشست، شبکه و پاسخ سرور را به پیام مناسب صفحهٔ گزارش تبدیل می‌کند.
String scannerReportError(Object error) {
  if (error is ScannerReportNoSession) {
    return 'ابتدا وارد حساب کاربری شوید.';
  }

  if (error is DioException) {
    switch (error.response?.statusCode) {
      case 401:
        return 'نشست معتبر نیست یا منقضی شده است. دوباره وارد شوید.';

      case 403:
        return 'مجوز مشاهده گزارش‌های اسکنر را ندارید.';

      case 404:
        return 'اطلاعات یا مسیر گزارش در سرور پیدا نشد.';

      case 500:
      case 502:
      case 503:
        return 'خطا در سرور. لطفاً بعداً دوباره تلاش کنید.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'زمان اتصال به سرور به پایان رسید.';
    }

    if (error.type == DioExceptionType.connectionError) {
      return 'ارتباط با سرور برقرار نشد. اتصال اینترنت را بررسی کنید.';
    }
  }

  if (error is FormatException) {
    return 'ساختار اطلاعات دریافتی از سرور معتبر نیست.';
  }

  return 'دریافت اطلاعات ممکن نشد. دوباره تلاش کنید.';
}
