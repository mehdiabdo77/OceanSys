import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/app.dart';
import 'package:ocean_sys/config/app_providers.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';

/// قبل از ساخت رابط کاربری، تنظیمات محلی را می‌خواند و فراهم‌کننده‌های برنامه را آماده می‌کند.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.initialize();
  runApp(const AppProviders(child: MyApp()));
}
