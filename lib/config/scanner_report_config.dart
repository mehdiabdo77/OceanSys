import 'package:ocean_sys/data/api_constant.dart';

class ScannerReportConfig {
  ScannerReportConfig._();

  static const _configuredBase = String.fromEnvironment('SCANNER_API_BASE_URL');
  static const tileUrl = String.fromEnvironment('SCANNER_MAP_TILE_URL');
  static const tileAttribution = String.fromEnvironment('SCANNER_MAP_ATTRIBUTION');

  static Uri? get baseUrl {
    final value = Uri.tryParse(_configuredBase.trim());
    if (value == null || value.scheme != 'https' || value.host.isEmpty ||
        value.userInfo.isNotEmpty || value.hasQuery || value.hasFragment) {
      return null;
    }
    return value.replace(path: '${value.path.replaceFirst(RegExp(r'/+$'), '')}/');
  }

  static bool get usesMarinaSession =>
      baseUrl?.toString() == '${ApiUrlConstant.baseUrl}/';
}
