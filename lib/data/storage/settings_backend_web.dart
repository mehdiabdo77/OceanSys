import 'package:web/web.dart' as web;

Future<String?> readSettings(String key, {bool backup = false}) async {
  return backup ? null : web.window.localStorage.getItem(key);
}

Future<void> writeSettings(String key, String contents) async {
  web.window.localStorage.setItem(key, contents);
}
