abstract class LocationSyncEvent {}

class StartLocationSync extends LocationSyncEvent {
  final bool enabled;

  StartLocationSync({required this.enabled});
}

class StartFastUpdates extends LocationSyncEvent {
  final Duration androidInterval;
  final int distanceFilter;
  StartFastUpdates({
    this.androidInterval = const Duration(seconds: 5),
    this.distanceFilter = 0,
  });
}

class StopFastUpdates extends LocationSyncEvent {}

class ChangeLocation extends LocationSyncEvent {
  final String customerCode;

  /// اگر مقداردهی شود، به‌جای موقعیت فعلی گوشی همین مختصات ارسال می‌شود
  /// (برای زمانی که کاربر موقعیت را دستی روی نقشه اصلاح می‌کند).
  final double? lat;
  final double? long;

  ChangeLocation(this.customerCode, {this.lat, this.long});
}

class RequestCurrentLocation extends LocationSyncEvent {}

class SendUserLocation extends LocationSyncEvent {
  final String? customerCode;
  SendUserLocation([this.customerCode]);
}
