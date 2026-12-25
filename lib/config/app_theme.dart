import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/constans/text_style.dart';

/// رنگ‌ها، تایپوگرافی و ظاهر پیش‌فرض اجزای برنامه را در تم روشن تعریف می‌کند.
class AppTheme {
  AppTheme._();

  static final ThemeData light = _buildLight();

  static ThemeData _buildLight() {
    final colors =
        ColorScheme.fromSeed(
          seedColor: SolidColors.primaryColor,
          brightness: Brightness.light,
        ).copyWith(
          primary: SolidColors.primaryColor,
          onPrimary: Colors.white,
          onSurface: SolidColors.ink,
          onSurfaceVariant: SolidColors.mutedInk,
        );
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: MyTextStyle.fontFamily,
      colorScheme: colors,
      scaffoldBackgroundColor: SolidColors.homepage,
      appBarTheme: AppBarThemeData(
        backgroundColor: SolidColors.appBorColor,
        foregroundColor: colors.onSurface,
        titleTextStyle: MyTextStyle.appBarStyle,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    return base.copyWith(textTheme: MyTextStyle.harmonize(base.textTheme));
  }
}
