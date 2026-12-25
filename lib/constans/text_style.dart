import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/constans/my_color.dart';

/// استایل‌های متن مشترک را تعریف می‌کند و آن‌ها را با تایپوگرافی تم هماهنگ می‌سازد.
class MyTextStyle {
  MyTextStyle._();

  static const fontFamily = 'dona';

  static const _base = TextStyle(fontFamily: fontFamily, height: 1.4);

  static final appBarStyle = _base.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: SolidColors.ink,
  );
  static final textBlack16 = appBarStyle.copyWith(fontSize: 18);
  static final headlineMedium = appBarStyle.copyWith(fontSize: 16);
  static final checkboxFont = _base.copyWith(fontSize: 14);
  static final bottomstyle = checkboxFont.copyWith(fontWeight: FontWeight.w700);
  static final textBlak12 = _base.copyWith(
    fontSize: 13,
    color: SolidColors.ink,
  );
  static final textSmall12 = _base.copyWith(
    fontSize: 12,
    color: SolidColors.mutedInk,
  );
  static final caption = textSmall12;
  static final lebelMap = textSmall12.copyWith(
    fontSize: 11,
    overflow: TextOverflow.ellipsis,
  );

  static TextTheme harmonize(TextTheme defaults) => defaults.copyWith(
    titleLarge: _withMetrics(defaults.titleLarge, textBlack16),
    titleMedium: _withMetrics(defaults.titleMedium, headlineMedium),
    bodyLarge: _withMetrics(
      defaults.bodyLarge,
      checkboxFont.copyWith(fontSize: 16),
    ),
    bodyMedium: _withMetrics(defaults.bodyMedium, checkboxFont),
    bodySmall: _withMetrics(defaults.bodySmall, textSmall12),
    labelLarge: _withMetrics(defaults.labelLarge, bottomstyle),
    labelMedium: _withMetrics(defaults.labelMedium, textBlak12),
    labelSmall: _withMetrics(defaults.labelSmall, textSmall12),
  );

  // Preserve Material's foreground colors and other defaults for themed widgets.
  static TextStyle _withMetrics(TextStyle? original, TextStyle style) =>
      (original ?? const TextStyle()).copyWith(
        fontFamily: style.fontFamily,
        fontSize: style.fontSize,
        fontWeight: style.fontWeight,
        height: style.height,
      );
}
