import 'dart:convert';

import 'settings_backend_io.dart'
    if (dart.library.js_interop) 'settings_backend_web.dart' as backend;

// Keep the existing on-device key and JSON format so upgrades retain settings.
const _settingsKey = 'GetStorage';

class AppStorage {
  AppStorage._(this._values);

  static late final AppStorage instance;
  Map<String, dynamic> _values;
  Future<void> _pendingWrite = Future<void>.value();

  static Future<void> initialize() async {
    final values = _decode(await backend.readSettings(_settingsKey)) ??
        _decode(await backend.readSettings(_settingsKey, backup: true));
    instance = AppStorage._(values ?? {});
  }

  static Map<String, dynamic>? _decode(String? contents) {
    if (contents == null) return null;
    try {
      final values = jsonDecode(contents);
      return values is Map<String, dynamic> ? values : null;
    } on FormatException {
      return null;
    }
  }

  String? read(String key) {
    final value = _values[key];
    return value is String ? value : null;
  }

  Future<void> write(String key, String value) => writeAll({key: value});

  Future<void> writeAll(Map<String, String> values) {
    final changes = Map<String, String>.of(values);
    final operation = _pendingWrite.then((_) async {
      final updated = {..._values, ...changes};
      await backend.writeSettings(_settingsKey, jsonEncode(updated));
      _values = updated;
    });
    // Propagate errors to the caller without blocking later writes.
    _pendingWrite = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }
}
