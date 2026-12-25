/// یک گزینهٔ قابل انتخاب در پرسش‌نامه با شناسهٔ سرور و نام نمایشی.
class QuestionnaireOption {
  final int id;
  final String name;

  const QuestionnaireOption({required this.id, required this.name});

  factory QuestionnaireOption.fromJson(Map<String, dynamic> json) {
    return QuestionnaireOption(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

/// فهرست گزینه‌های نوع مالکیت، نوع موقعیت، تردد مشتری و ظرفیت فروش.
class QuestionnaireOptions {
  final List<QuestionnaireOption> ownershipTypes;
  final List<QuestionnaireOption> locationTypes;
  final List<QuestionnaireOption> customerTraffics;
  final List<QuestionnaireOption> salesPotentials;

  const QuestionnaireOptions({
    required this.ownershipTypes,
    required this.locationTypes,
    required this.customerTraffics,
    required this.salesPotentials,
  });

  factory QuestionnaireOptions.fromJson(Map<String, dynamic> json) {
    List<QuestionnaireOption> readOptions(String key) => (json[key] as List)
        .map(
          (entry) =>
              QuestionnaireOption.fromJson(entry as Map<String, dynamic>),
        )
        .toList(growable: false);

    return QuestionnaireOptions(
      ownershipTypes: readOptions('ownership_types'),
      locationTypes: readOptions('location_types'),
      customerTraffics: readOptions('customer_traffics'),
      salesPotentials: readOptions('sales_potentials'),
    );
  }
}

/// پاسخ‌های پرسش‌نامه، کد مشتری و شناسهٔ گروه بازدید را برای ارسال نگه می‌دارد.
class QuestionnaireRequest {
  final int customerCode;
  final String visitGroupId;
  final String? storeType;
  final int? ownershipTypeId;
  final double? totalArea;
  final int? branchCount;
  final int? locationTypeId;
  final int? customerTrafficId;
  final bool? deliveryCapability;
  final int? salesPotentialId;
  final bool? hasShelf;
  final bool? hasRefrigerator;
  final String? inspectorNotes;

  const QuestionnaireRequest({
    required this.customerCode,
    required this.visitGroupId,
    this.storeType,
    this.ownershipTypeId,
    this.totalArea,
    this.branchCount,
    this.locationTypeId,
    this.customerTrafficId,
    this.deliveryCapability,
    this.salesPotentialId,
    this.hasShelf,
    this.hasRefrigerator,
    this.inspectorNotes,
  });

  Map<String, dynamic> toJson() => {
    'customer_code': customerCode,
    'VisitGroupID': visitGroupId,
    'store_type': storeType,
    'ownership_type_id': ownershipTypeId,
    'total_area': totalArea,
    'branch_count': branchCount,
    'location_type_id': locationTypeId,
    'customer_traffic_id': customerTrafficId,
    'delivery_capability': deliveryCapability,
    'sales_potential_id': salesPotentialId,
    'has_shelf': hasShelf,
    'has_refrigerator': hasRefrigerator,
    'inspector_notes': inspectorNotes,
  };
}
