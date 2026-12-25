/// آخرین عرض و طول جغرافیایی را برای وضعیت محلی نقشه نگه می‌دارد.
class LocationSyncState {
  final double lat;
  final double long;

  LocationSyncState({this.lat = 0.0, this.long = 0.0});

  /// وضعیت تازه‌ای می‌سازد و مختصات تغییرنکرده را نگه می‌دارد.
  LocationSyncState copyWith({
    double? lat,
    double? long,
  }) {
    return LocationSyncState(
      lat: lat ?? this.lat,
      long: long ?? this.long,
    );
  }
}
