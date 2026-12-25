/// داده‌های یک صفحه از نتایج و نشانهٔ ادامهٔ صفحه‌بندی را نگه می‌دارد.
class ScannerMonitorPageData<T> {
  final List<T> items;
  final int? nextPage;

  const ScannerMonitorPageData(this.items, this.nextPage);

  factory ScannerMonitorPageData.fromJson(Map<String, dynamic> data, T Function(Object?) decode) =>
      ScannerMonitorPageData((data['items'] as List).map(decode).toList(growable: false), data['next_page'] as int?);
}

/// یک نقطهٔ ثبت‌شدهٔ کاربر برای نمایش در گزارش پایش و نقشه.
class ScannerMonitorPoint {
  final int? customerCode;
  final String? customerName;
  final String? pointType;
  final double latitude;
  final double longitude;
  final DateTime recordedAt;

  ScannerMonitorPoint.fromJson(Map<String, dynamic> json)
    : customerCode = json['customer_code'] as int?,
      customerName = json['customer_name'] as String?,
      pointType = json['point_type'] as String?,
      latitude = (json['latitude'] as num).toDouble(),
      longitude = (json['longitude'] as num).toDouble(),
      recordedAt = DateTime.parse(json['recorded_at'] as String);

  String get typeLabel => switch (pointType) {
    'form' => 'ثبت فرم',
    'customer_correction' => 'اصلاح مختصات مشتری',
    'tracking' => 'رصد دوره‌ای',
    _ => 'نوع نامشخص',
  };

  String get title {
    final name = customerName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return customerCode == null ? 'بدون مشتری' : 'مشتری $customerCode';
  }

  String get timeLabel => [recordedAt.hour, recordedAt.minute, recordedAt.second]
      .map((value) => value.toString().padLeft(2, '0')).join(':');
}
