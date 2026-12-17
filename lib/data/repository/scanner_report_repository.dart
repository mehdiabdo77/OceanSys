import 'dart:typed_data';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:dio/dio.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'package:ocean_sys/model/RouteScannerModel/scanner_report_model.dart';
import 'package:ocean_sys/model/ScannerReports/scanner_monitor_model.dart';

class ScannerReportRepository {
  final Dio _dio;
  final Uri? baseUrl;
  String? _token;

  ScannerReportRepository({
    required DioService dioService,
    required this.baseUrl,
    String? sessionToken,
  }) : _dio = dioService.dio,
       _token = sessionToken;

  String _url(String path) => baseUrl!.resolve(path).toString();

  void clearSession() => _token = null;

  Future<void> signIn(
    String username,
    String password,
    CancelToken request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _url('token'),
      data: {'username': username, 'password': password},
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        followRedirects: false,
      ),
      cancelToken: request,
    );
    final token = response.data?['access_token'];
    if (token is! String || token.isEmpty)
      throw const FormatException('Invalid token response');
    if (!request.isCancelled) _token = token;
  }

  Future<void> checkAccess(CancelToken request) async {
    if (_token == null || _token!.isEmpty) throw const ScannerReportNoSession();
    final response = await _get<Map<String, dynamic>>(
      'scanner-report/access',
      request,
    );
    if (response['has_access'] != true)
      throw const FormatException('Invalid access response');
  }

  Future<T> _get<T>(
    String path,
    CancelToken request, {
    Map<String, dynamic>? query,
    ResponseType responseType = ResponseType.json,
  }) async {
    if (_token == null || _token!.isEmpty) throw const ScannerReportNoSession();
    final response = await _dio.get<T>(
      _url(path),
      queryParameters: query,
      options: Options(
        headers: {'Authorization': 'Bearer $_token'},
        responseType: responseType,
        followRedirects: false,
      ),
      cancelToken: request,
    );
    return response.data!;
  }

  static const _customers = 'scanner-report/customers';
  static const _monitor = 'scanner-report/monitor';

  Future<List<ScannerReportCustomer>> customers(
    String search, {
    required CancelToken cancelToken,
  }) async {
    final data = await _get<List<dynamic>>(
      _customers,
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

  Future<ScannerReportDetail> detail(
    int code, {
    required CancelToken cancelToken,
  }) async {
    return ScannerReportDetail.fromJson(
      await _get<Map<String, dynamic>>('$_customers/$code', cancelToken),
    );
  }

  Future<ScannerReportSlice<ScannerReportRecord>> history(
    int code,
    ScannerReportSection section, {
    int? beforeId,
    required CancelToken cancelToken,
  }) async {
    return ScannerReportSlice.fromJson(
      await _get<Map<String, dynamic>>(
        '$_customers/$code/history/${section.name}',
        cancelToken,
        query: {if (beforeId != null) 'before_id': beforeId},
      ),
      ScannerReportRecord.fromJson,
    );
  }

  Future<ScannerReportSlice<ScannerReportPhoto>> photos(
    int code, {
    int? beforeId,
    int? questionnaireId,
    bool preview = false,
    required CancelToken cancelToken,
  }) async {
    return ScannerReportSlice.fromJson(
      await _get<Map<String, dynamic>>(
        '$_customers/$code/photos',
        cancelToken,
        query: {
          if (beforeId != null) 'before_id': beforeId,
          if (questionnaireId != null) 'questionnaire_id': questionnaireId,
          if (preview) 'limit': 3,
        },
      ),
      ScannerReportPhoto.fromJson,
    );
  }

  Future<Uint8List> photo(
    int code,
    int photoId, {
    bool thumbnail = false,
    required CancelToken cancelToken,
  }) async {
    final bytes = await _get<List<int>>(
      '$_customers/$code/photos/$photoId/content',
      cancelToken,
      query: {if (thumbnail) 'thumbnail': true},
      responseType: ResponseType.bytes,
    );
    return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  }

  Future<ScannerMonitorPageData<String>> usernames(
    DateTime day,
    String search,
    int page,
    CancelToken request,
  ) async {
    return ScannerMonitorPageData.fromJson(
      await _get<Map<String, dynamic>>(
        '$_monitor/usernames',
        request,
        query: {
          'day': _isoDay(day),
          'page': page,
          if (search.isNotEmpty) 'search': search,
        },
      ),
      (item) => item as String,
    );
  }

  Future<ScannerMonitorPageData<ScannerMonitorPoint>> points(
    DateTime day,
    String username,
    int page,
    CancelToken request,
  ) async {
    return ScannerMonitorPageData.fromJson(
      await _get<Map<String, dynamic>>(
        '$_monitor/points',
        request,
        query: {'day': _isoDay(day), 'username': username, 'page': page},
      ),
      (item) => ScannerMonitorPoint.fromJson(item as Map<String, dynamic>),
    );
  }

  static String _isoDay(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
}

class ScannerReportNoSession implements Exception {
  const ScannerReportNoSession();
}

String scannerReportError(Object error) {
  if (error is ScannerReportNoSession) return 'ابتدا وارد حساب کاربری شوید.';
  if (error is DioException) {
    switch (error.response?.statusCode) {
      case 401:
        return 'نشست معتبر نیست یا منقضی شده است. دوباره وارد شوید.';
      case 403:
        return 'مجوز مشاهدهٔ گزارش‌های اسکنر را ندارید.';
      case 404:
        return 'اطلاعات یا مسیر گزارش در سرور پیدا نشد.';
    }
  }
  return 'دریافت اطلاعات ممکن نشد. دوباره تلاش کنید.';
}
