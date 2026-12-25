import 'package:web/web.dart' as web;

/// تنظیمات را از حافظهٔ محلی مرورگر می‌خواند؛ در وب نسخهٔ پشتیبان جدا وجود ندارد.
Future<String?> readSettings(String key, {bool backup = false}) async {
  return backup ? null : web.window.localStorage.getItem(key);
}

/// متن تنظیمات را در حافظهٔ محلی مرورگر ذخیره می‌کند.
Future<void> writeSettings(String key, String contents) async {
  web.window.localStorage.setItem(key, contents);
}
