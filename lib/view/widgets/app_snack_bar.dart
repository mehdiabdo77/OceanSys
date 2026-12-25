import 'package:material_ui/material_ui.dart';

final appScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// پس از آماده شدن فریم، پیام را از طریق پیام‌رسان سراسری برنامه نشان می‌دهد.
void showAppSnackBar(
  String title,
  String message, {
  Color? backgroundColor,
  Color? foregroundColor,
  Color? borderColor,
  double borderWidth = 1,
}) {
  // هنگام ناوبری هم ممکن است یک مخزن یا شنونده درخواست نمایش پیام بدهد.
  final binding = WidgetsBinding.instance;
  binding.addPostFrameCallback((_) {
    appScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        backgroundColor: backgroundColor,
        shape: borderColor == null
            ? null
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: borderColor, width: borderWidth),
              ),
        content: Text.rich(
          TextSpan(
            style: TextStyle(color: foregroundColor),
            children: [
              TextSpan(
                text: '$title\n',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: message),
            ],
          ),
        ),
      ),
    );
  });
  binding.ensureVisualUpdate();
}
