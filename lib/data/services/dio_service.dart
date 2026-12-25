import 'package:dio/dio.dart' as dio_service;
import 'package:dio/dio.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'dart:io';

/// درخواست‌های HTTP برنامه را با تنظیمات مشترک Dio اجرا می‌کند.
class DioService {
  Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      sendTimeout: const Duration(seconds: 5),
    ),
  );

  /// خطای Dio را به پاسخ قابل بررسی برای مخزن‌ها تبدیل می‌کند.
  Response _handleError(DioError err) {
    // قطع اتصال شبکه با کد داخلی صفر مشخص می‌شود.
    if (err.type == DioExceptionType.unknown && err.error is SocketException) {
      return Response(
        requestOptions: err.requestOptions,
        statusCode: 0,
        statusMessage: 'No Internet Connection',
      );
    }

    // اگر سرور پاسخ داده باشد، کد و بدنهٔ خطا را حفظ می‌کنیم.
    return Response(
      requestOptions: err.requestOptions,
      statusCode: err.response?.statusCode ?? -1,
      data: err.response?.data,
      statusMessage: err.response == null
          ? "سرور در دسترس نیست"
          : _getErrorMessage(err.response?.statusCode),
    );
  }

  /// درخواست خواندن داده را با تنظیمات اختیاری فراخواننده می‌فرستد.
  Future<dynamic> getMetode(String url, {Options? options}) async {
    debugPrint(url);
    return await dio
        .get(
          url,
          options:
              options ??
              Options(responseType: ResponseType.json, method: 'GET'),
        )
        .then((response) {
          return response;
        })
        .catchError((err) {
          if (err is DioError) {
            return _handleError(err);
          }
          // خطای که ناشناخته است و تو لیستم نیست
          return Response(
            requestOptions: RequestOptions(path: url),
            statusCode: -1,
            statusMessage: 'خطای غیرمنتظره: ${err.toString()}',
          );
        });
  }

  /// فیلدها را به دادهٔ فرم تبدیل می‌کند و با POST می‌فرستد.
  Future<dynamic> postMetode(
    Map<String, dynamic> map,
    String url, {
    Options? options,
  }) async {
    print(url);
    return await dio
        .post(
          url,
          options:
              options ??
              Options(responseType: ResponseType.json, method: "POST"),
          data: dio_service.FormData.fromMap(map),
        )
        .then((value) {
          debugPrint(value.toString());
          return value;
        })
        .catchError((err) {
          if (err is DioError) {
            return _handleError(err);
          }
          // خطای که ناشناخته است و تو لیستم نیست
          return Response(
            requestOptions: RequestOptions(path: url),
            statusCode: -1,
            statusMessage: 'خطای غیرمنتظره: ${err.toString()}',
          );
        });
  }

  /// بدنهٔ JSON را با POST به مسیر داده‌شده می‌فرستد.
  Future<dynamic> postJson(
    Map<String, dynamic> map,
    String url, {
    Options? options,
  }) async {
    return await dio
        .post(
          url,
          options:
              options ??
              Options(responseType: ResponseType.json, method: "POST"),
          data: map,
        )
        .then((value) {
          debugPrint(value.toString());
          return value;
        })
        .catchError((err) {
          if (err is DioError) {
            return _handleError(err);
          }
          // خطای که ناشناخته است و تو لیستم نیست
          return Response(
            requestOptions: RequestOptions(path: url),
            statusCode: -1,
            statusMessage: 'خطای غیرمنتظره: ${err.toString()}',
          );
        });
  }

  /// فهرست تغییرات را با بدنهٔ JSON و درخواست PUT می‌فرستد.
  Future<dynamic> putJson(
    List<dynamic> data,
    String url, {
    Options? options,
  }) async {
    return await dio
        .put(
          url,
          options:
              options ??
              Options(responseType: ResponseType.json, method: "PUT"),
          data: data,
        )
        .then((value) {
          debugPrint(value.toString());
          return value;
        })
        .catchError((err) {
          if (err is DioError) {
            return _handleError(err);
          }
          // خطای که ناشناخته است و تو لیستم نیست
          return Response(
            requestOptions: RequestOptions(path: url),
            statusCode: -1,
            statusMessage: 'خطای غیرمنتظره: ${err.toString()}',
          );
        });
  }

  /// تغییر بخشی از یک رکورد را با PATCH و پارامترهای نشانی می‌فرستد.
  Future<dynamic> patchJson(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return await dio
        .patch(
          url,
          options:
              options ??
              Options(responseType: ResponseType.json, method: "PATCH"),
          queryParameters: queryParameters,
        )
        .then((value) {
          debugPrint(value.toString());
          return value;
        })
        .catchError((err) {
          if (err is DioError) {
            return _handleError(err);
          }
          // خطای که ناشناخته است و تو لیستم نیست
          return Response(
            requestOptions: RequestOptions(path: url),
            statusCode: -1,
            statusMessage: 'خطای غیرمنتظره: ${err.toString()}',
          );
        });
  }
}

/// کد HTTP شناخته‌شده را به پیام کوتاه فارسی تبدیل می‌کند.
String _getErrorMessage(int? statusCode) {
  switch (statusCode) {
    case 400:
      return 'درخواست نامعتبر';
    case 401:
      return 'یوزر پسورد اشتباه';
    case 403:
      return 'ممنوع';
    case 404:
      return 'منبع یافت نشد';
    case 500:
      return 'خطای سرور داخلی';
    case 502:
      return 'درگاه نامعتبر';
    case 503:
      return 'سرویس در دسترس نیست';
    default:
      return 'خطای ناشناخته (کد: $statusCode)';
  }
}
