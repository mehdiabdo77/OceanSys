/// شمارهٔ فعلی صفحهٔ انتخاب‌شده در بخش اسکنر.
class MainState {
  final int currentIndex;

  MainState({this.currentIndex = 0});

  /// وضعیت جدید را با شمارهٔ صفحهٔ انتخاب‌شده می‌سازد.
  MainState copyWith({int? currentIndex}) {
    return MainState(currentIndex: currentIndex ?? this.currentIndex);
  }
}
