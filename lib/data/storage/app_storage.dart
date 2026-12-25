import 'dart:convert';

import 'settings_backend_io.dart'
    if (dart.library.js_interop) 'settings_backend_web.dart' as backend;

// کلید و قالب قبلی حفظ شده‌اند تا تنظیمات بعد از به‌روزرسانی باقی بمانند.
const _settingsKey = 'GetStorage';

/// تنظیمات محلی برنامه را از حافظه می‌خواند و به‌ترتیب روی دستگاه ذخیره می‌کند.
class AppStorage {
  AppStorage._(this._values);

  static late final AppStorage instance;
  Map<String, dynamic> _values;
  Future<void> _pendingWrite = Future<void>.value();

  /// هنگام شروع، نسخهٔ اصلی تنظیمات و در صورت نیاز نسخهٔ پشتیبان را می‌خواند.
  static Future<void> initialize() async {
    final values = _decode(await backend.readSettings(_settingsKey)) ??
        _decode(await backend.readSettings(_settingsKey, backup: true));
    instance = AppStorage._(values ?? {});
  }

  /// فقط یک شیء JSON معتبر را به‌عنوان تنظیمات می‌پذیرد.
  static Map<String, dynamic>? _decode(String? contents) {
    if (contents == null) return null;
    try {
      final values = jsonDecode(contents);
      return values is Map<String, dynamic> ? values : null;
    } on FormatException {
      return null;
    }
  }

  /// مقدار متنی کلید را از حافظه می‌خواند؛ کلید ناموجود یا غیرمتنی، مقدار تهی دارد.
  String? read(String key) {
    final value = _values[key];
    return value is String ? value : null;
  }

  /// مقدار یک کلید را از مسیر مشترک ذخیرهٔ تنظیمات ثبت می‌کند.
  Future<void> write(String key, String value) => writeAll({key: value});

  /// تغییرات را به‌ترتیب اعمال می‌کند تا نوشتن‌های هم‌زمان روی هم اثر نگذارند.
  Future<void> writeAll(Map<String, String> values) {
    final changes = Map<String, String>.of(values);
    final operation = _pendingWrite.then((_) async {
      final updated = {..._values, ...changes};
      await backend.writeSettings(_settingsKey, jsonEncode(updated));
      _values = updated;
    });
    // خطا به فراخواننده می‌رسد، اما جلوی ذخیره‌های بعدی را نمی‌گیرد.
    _pendingWrite = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }
}
