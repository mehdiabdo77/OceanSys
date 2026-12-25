import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// صف ارسال آفلاین را در پایگاه SQLite روی دستگاه نگه می‌دارد.
class LocalDb {
  static Database? _db;

  /// اتصال موجود را برمی‌گرداند یا در اولین استفاده پایگاه را باز می‌کند.
  static Future<Database> get database async {
    if (_db != null) {
      return _db!;
    }
    _db = await _initDB('ocean_sys.db');
    return _db!;
  }

  /// جدول صف را می‌سازد یا برای نسخه‌های قدیمی ستون‌های لازم را اضافه می‌کند.
  static Future<Database> _initDB(String filePaath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePaath);
    return await openDatabase(
      path,
      version: 3,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE pending_requests ADD COLUMN username TEXT');
          await db.execute('ALTER TABLE pending_requests ADD COLUMN photo_paths TEXT');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE pending_requests ADD COLUMN location_rejection TEXT');
        }
      },
      onCreate: (db, version) async {
        print('[LocalDb] Creating table pending_requests');
        await db.execute('''
                        CREATE TABLE pending_requests(
                          id INTEGER PRIMARY KEY AUTOINCREMENT,
                          url TEXT,
                          payload TEXT,
                          username TEXT,
                          photo_paths TEXT,
                          location_rejection TEXT
                        )''');
      },
    );
  }

  /// نشانی و بدنهٔ درخواست را با نام کاربر و مسیر عکس‌های اختیاری ذخیره می‌کند.
  static Future<int> insertRequest(
    String url,
    String payload, {
    String? username,
    String? photoPaths,
  }) async {
    final db = await database;
    return await db.insert("pending_requests", {
      "url": url,
      "payload": payload,
      "username": username,
      "photo_paths": photoPaths,
    });
  }

  /// صف را به ترتیب ثبت می‌خواند؛ فرم‌های ردشده فقط با درخواست صریح خوانده می‌شوند.
  static Future<List<Map<String, dynamic>>> getPendingRequests({
    bool includeLocationRejected = false,
  }) async {
    final db = await database;
    return await db.query(
      'pending_requests',
      where: includeLocationRejected ? null : 'location_rejection IS NULL',
      orderBy: 'id',
    );
  }

  /// دلیل رد شدن موقعیت را ذخیره می‌کند تا درخواست دوباره ارسال نشود.
  static Future<void> markLocationRejected(int id, String message) async {
    final db = await database;
    await db.update(
      'pending_requests',
      {'location_rejection': message},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// یک درخواست را با شناسه‌اش از صف حذف می‌کند.
  static Future<int> deletePendingRequest(int id) async {
    print('[LocalDb] deletePendingRequest: id=$id');
    final db = await database;
    return await db.delete(
      "pending_requests",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}
