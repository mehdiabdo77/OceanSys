import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/api_constant.dart';
import 'package:ocean_sys/data/services/dio_service.dart';
import 'package:ocean_sys/model/RouteScannerModel/scanner_report_model.dart';

class ScannerReportRepository {
  final _storage = AppStorage.instance;
  final _dio = DioService().dio;

  Options _options({ResponseType responseType = ResponseType.json}) => Options(
    headers: {'Authorization': 'Bearer ${_storage.read(StorageKey.token)}'},
    responseType: responseType,
    followRedirects: false,
  );

  Future<List<ScannerReportCustomer>> customers(
    String search, {
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      ApiUrlConstant.scannerReportCustomers,
      queryParameters: {if (search.isNotEmpty) 'search': search},
      options: _options(),
      cancelToken: cancelToken,
    );
    return response.data!
        .map((item) => ScannerReportCustomer.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<ScannerReportDetail> detail(int code, {CancelToken? cancelToken}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiUrlConstant.scannerReportCustomer(code),
      options: _options(),
      cancelToken: cancelToken,
    );
    return ScannerReportDetail.fromJson(response.data!);
  }

  Future<ScannerReportSlice<ScannerReportRecord>> history(
    int code,
    ScannerReportSection section, {
    int? beforeId,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiUrlConstant.scannerReportCustomer(code)}/history/${section.name}',
      queryParameters: {if (beforeId != null) 'before_id': beforeId},
      options: _options(),
      cancelToken: cancelToken,
    );
    return ScannerReportSlice.fromJson(response.data!, ScannerReportRecord.fromJson);
  }

  Future<ScannerReportSlice<ScannerReportPhoto>> photos(
    int code, {
    int? beforeId,
    int? questionnaireId,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiUrlConstant.scannerReportPhotos(code),
      queryParameters: {
        if (beforeId != null) 'before_id': beforeId,
        if (questionnaireId != null) 'questionnaire_id': questionnaireId,
      },
      options: _options(),
      cancelToken: cancelToken,
    );
    return ScannerReportSlice.fromJson(response.data!, ScannerReportPhoto.fromJson);
  }

  Future<Uint8List> photo(
    int code,
    int photoId, {
    bool thumbnail = false,
    CancelToken? cancelToken,
  }) async {
    final response = await _dio.get<List<int>>(
      ApiUrlConstant.scannerReportPhoto(code, photoId),
      queryParameters: {if (thumbnail) 'thumbnail': true},
      options: _options(responseType: ResponseType.bytes),
      cancelToken: cancelToken,
    );
    final bytes = response.data!;
    return bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  }
}
