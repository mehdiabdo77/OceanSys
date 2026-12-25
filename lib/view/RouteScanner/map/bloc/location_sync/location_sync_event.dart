/// نوع پایهٔ فرمان‌های دریافت و ارسال موقعیت.
abstract class LocationSyncEvent {}

/// فعال یا غیرفعال بودن ارسال دوره‌ای موقعیت را مشخص می‌کند.
class StartLocationSync extends LocationSyncEvent {
  final bool enabled;

  StartLocationSync({required this.enabled});
}

/// درخواست خواندن پیاپی GPS برای نقشه با تنظیمات فاصله و زمان.
class StartFastUpdates extends LocationSyncEvent {
  final Duration androidInterval;
  final int distanceFilter;
  StartFastUpdates({
    this.androidInterval = const Duration(seconds: 5),
    this.distanceFilter = 0,
  });
}

/// درخواست لغو اشتراک ذخیره‌شدهٔ دریافت سریع موقعیت.
class StopFastUpdates extends LocationSyncEvent {}

/// درخواست اصلاح مختصات مشتری با نقطهٔ انتخابی یا GPS گوشی.
class ChangeLocation extends LocationSyncEvent {
  final String customerCode;

  /// اگر مقداردهی شود، به‌جای موقعیت فعلی گوشی همین مختصات ارسال می‌شود
  /// (برای زمانی که کاربر موقعیت را دستی روی نقشه اصلاح می‌کند).
  final double? lat;
  final double? long;

  ChangeLocation(this.customerCode, {this.lat, this.long});
}

/// درخواست خواندن مختصات فعلی برای به‌روزرسانی نقشه، بدون ارسال به سرور.
class RequestCurrentLocation extends LocationSyncEvent {}

/// درخواست خواندن و ارسال موقعیت فعلی برای رهگیری کاربر.
class SendUserLocation extends LocationSyncEvent {}
