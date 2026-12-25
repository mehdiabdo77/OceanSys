import 'package:ocean_sys/data/api_constant.dart';

/// تنظیمات نشانی سرور گزارش و کاشی‌های نقشه را از مقادیر زمان ساخت می‌گیرد.
class ScannerReportConfig {
  ScannerReportConfig._();

  static const _configuredBase = String.fromEnvironment('SCANNER_API_BASE_URL');
  static const tileUrl = String.fromEnvironment(
    'SCANNER_MAP_TILE_URL',
    defaultValue: 'https://mt1.google.com/vt/lyrs=r&x={x}&y={y}&z={z}',
  );
  static const tileAttribution = String.fromEnvironment(
    'SCANNER_MAP_ATTRIBUTION',
    defaultValue: '© Google',
  );

  /// فقط یک نشانی HTTPS معتبر و بدون اطلاعات ورود یا پارامتر می‌پذیرد.
  static Uri? get baseUrl {
    final value = Uri.tryParse(_configuredBase.trim());
    if (value == null ||
        value.scheme != 'https' ||
        value.host.isEmpty ||
        value.userInfo.isNotEmpty ||
        value.hasQuery ||
        value.hasFragment) {
      return null;
    }
    return value.replace(
      path: '${value.path.replaceFirst(RegExp(r'/+$'), '')}/',
    );
  }

  /// نشانی گزارش را با نشانی برنامه برای حالت استفاده از نشست مشترک مقایسه می‌کند.
  static bool get usesMarinaSession =>
      baseUrl?.toString() == '${ApiUrlConstant.baseUrl}/';
}
