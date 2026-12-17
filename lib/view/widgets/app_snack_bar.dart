import 'package:material_ui/material_ui.dart';

final appScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void showAppSnackBar(
  String title,
  String message, {
  Color? backgroundColor,
  Color? foregroundColor,
  Color? borderColor,
  double borderWidth = 1,
}) {
  // Calls can come from repositories or from listeners during a navigation.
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
