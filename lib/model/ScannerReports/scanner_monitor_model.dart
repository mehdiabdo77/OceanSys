class ScannerMonitorPageData<T> {
  final List<T> items;
  final int? nextPage;

  const ScannerMonitorPageData(this.items, this.nextPage);

  factory ScannerMonitorPageData.fromJson(Map<String, dynamic> data, T Function(Object?) decode) =>
      ScannerMonitorPageData((data['items'] as List).map(decode).toList(growable: false), data['next_page'] as int?);
}

class ScannerMonitorPoint {
  final int customerCode;
  final String? customerName;
  final double latitude;
  final double longitude;
  final DateTime recordedAt;

  ScannerMonitorPoint.fromJson(Map<String, dynamic> json)
    : customerCode = json['customer_code'] as int,
      customerName = json['customer_name'] as String?,
      latitude = (json['latitude'] as num).toDouble(),
      longitude = (json['longitude'] as num).toDouble(),
      recordedAt = DateTime.parse(json['recorded_at'] as String);

  String get title {
    final name = customerName?.trim();
    return name == null || name.isEmpty ? 'مشتری $customerCode' : name;
  }

  String get timeLabel => [recordedAt.hour, recordedAt.minute, recordedAt.second]
      .map((value) => value.toString().padLeft(2, '0')).join(':');
}
