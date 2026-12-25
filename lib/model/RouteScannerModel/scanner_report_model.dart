/// اطلاعات خلاصهٔ مشتری برای نمایش در فهرست گزارش‌ها.
class ScannerReportCustomer {
  final int code;
  final String name;
  final String board;
  final String? nationalCode;
  final String route;
  final DateTime lastScannedAt;
  final bool isDeactivated;

  ScannerReportCustomer.fromJson(Map<String, dynamic> json)
    : code = json['customer_code'] as int,
      name = json['customer_name'] as String,
      board = json['customer_board'] as String,
      nationalCode = json['national_code'] as String?,
      route = json['route'] as String,
      lastScannedAt = DateTime.parse(json['last_scanned_at'] as String),
      isDeactivated = json['is_deactivated'] as bool;

  String get title => board.trim().isNotEmpty
      ? board
      : name.trim().isNotEmpty
      ? name
      : 'مشتری $code';
}

/// پروندهٔ مشتری شامل مشخصات و، در صورت وجود، آخرین ویرایش و غیرفعال‌سازی.
class ScannerReportDetail {
  final ScannerReportCustomer customer;
  final Map<String, dynamic> fields;
  final ScannerReportDeactivation? deactivation;
  final ScannerReportEdit? edit;

  ScannerReportDetail.fromJson(Map<String, dynamic> json)
    : customer = ScannerReportCustomer.fromJson(json),
      fields = Map.unmodifiable(json),
      deactivation = json['deactivation'] == null
          ? null
          : ScannerReportDeactivation.fromJson(
              json['deactivation'] as Map<String, dynamic>,
            ),
      edit = json['edit'] == null
          ? null
          : ScannerReportEdit.fromJson(json['edit'] as Map<String, dynamic>);
}

/// عرض و طول جغرافیایی محل ثبت فرم و زمان اختیاری دریافت موقعیت.
class ScannerReportFormPoint {
  final double latitude;
  final double longitude;
  final DateTime? capturedAt;

  ScannerReportFormPoint.fromJson(Map<String, dynamic> json)
    : latitude = (json['latitude'] as num).toDouble(),
      longitude = (json['longitude'] as num).toDouble(),
      capturedAt = DateTime.tryParse(json['captured_at']?.toString() ?? '');
}

/// فیلدهای مشترک ثبت فرم: زمان، ثبت‌کننده، گروه بازدید و موقعیت احتمالی.
class ScannerReportSubmission {
  final DateTime? createdAt;
  final String? submittedBy;
  final String? visitGroupId;
  final ScannerReportFormPoint? mapPoint;

  ScannerReportSubmission.fromJson(Map<String, dynamic> json)
    : createdAt = DateTime.tryParse(json['created_at']?.toString() ?? ''),
      submittedBy = json['submitted_by'] as String?,
      visitGroupId = json['visit_group_id'] as String?,
      mapPoint = switch (json['map_point']) {
        final Map<String, dynamic> point => ScannerReportFormPoint.fromJson(
          point,
        ),
        _ => null,
      };
}

/// دلیل و توضیح غیرفعال‌سازی مشتری را کنار اطلاعات ثبت فرم نگه می‌دارد.
class ScannerReportDeactivation extends ScannerReportSubmission {
  final String reason;
  final String? description;

  ScannerReportDeactivation.fromJson(super.json)
    : reason = json['reason'] as String,
      description = json['description'] as String?,
      super.fromJson();
}

/// فهرست فیلدهای تغییرکرده در یک ویرایش و اطلاعات ثبت همان ویرایش.
class ScannerReportEdit extends ScannerReportSubmission {
  final List<ScannerReportEditedField> changes;

  ScannerReportEdit.fromJson(super.json)
    : changes = (json['changes'] as List<dynamic>)
          .map(
            (item) =>
                ScannerReportEditedField.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false),
      super.fromJson();
}

/// یک فیلد تغییرکرده به‌همراه مقدار قبلی و مقدار ثبت‌شده.
class ScannerReportEditedField {
  final String field;
  final String? originalValue;
  final String submittedValue;

  ScannerReportEditedField.fromJson(Map<String, dynamic> json)
    : field = json['field'] as String,
      originalValue = json['original_value'] as String?,
      submittedValue = json['submitted_value'] as String;
}

// The enum names match the API's history section paths and item kinds.
/// بخش‌های قابل دریافت از تاریخچهٔ گزارش مشتری.
enum ScannerReportSection { products, crm, questionnaires, visits }

/// یک ردیف تاریخچه شامل شناسه، بخش گزارش، فیلدها و اطلاعات ثبت.
class ScannerReportRecord extends ScannerReportSubmission {
  final int id;
  final ScannerReportSection section;
  final Map<String, dynamic> fields;

  ScannerReportRecord.fromJson(super.json)
    : id = json['id'] as int,
      section = ScannerReportSection.values.byName(json['kind'] as String),
      fields = Map.unmodifiable(json),
      super.fromJson();
}

/// مشخصات عکس بازدید برای نمایش در گزارش؛ خود فایل جداگانه دریافت می‌شود.
class ScannerReportPhoto {
  final int id;
  final int? questionnaireId;
  final DateTime visitDate;
  final String route;
  final String uploader;

  ScannerReportPhoto.fromJson(Map<String, dynamic> json)
    : id = json['photo_id'] as int,
      questionnaireId = json['questionnaire_id'] as int?,
      visitDate = DateTime.parse(json['visit_date'] as String),
      route = json['route'] as String,
      uploader = json['uploader_name'] as String;
}

/// یک صفحه از نتایج گزارش و شناسهٔ مرزی لازم برای گرفتن رکوردهای قدیمی‌تر.
class ScannerReportSlice<T> {
  final List<T> items;
  final int? nextBeforeId;

  ScannerReportSlice.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) decode,
  ) : items = (json['items'] as List<dynamic>)
          .map((item) => decode(item as Map<String, dynamic>))
          .toList(growable: false),
      nextBeforeId = json['next_before_id'] as int?;
}
