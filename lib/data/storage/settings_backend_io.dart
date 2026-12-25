import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// متن فایل اصلی یا پشتیبان تنظیمات را از فضای برنامه می‌خواند.
Future<String?> readSettings(String key, {bool backup = false}) async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File(path.join(directory.path, '$key.${backup ? 'bak' : 'gs'}'));
  if (!await file.exists()) return null;
  try {
    return utf8.decode(await file.readAsBytes());
  } on FormatException {
    return null;
  }
}

/// ابتدا در فایل موقت می‌نویسد و بعد آن را جایگزین فایل اصلی می‌کند.
Future<void> writeSettings(String key, String contents) async {
  final directory = await getApplicationDocumentsDirectory();
  await directory.create(recursive: true);
  final file = File(path.join(directory.path, '$key.gs'));
  final temporary = File('${file.path}.tmp');
  await temporary.writeAsString(contents, flush: true);
  await temporary.rename(file.path);
}
