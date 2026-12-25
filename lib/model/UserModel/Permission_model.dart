/// یک مجوز و اطلاعاتی که برای نمایش یا بررسی آن در برنامه لازم است.
class PermissionItemModel {
  String? name;
  dynamic hasAccess;

  PermissionItemModel({this.name, this.hasAccess});

  PermissionItemModel.fromJson(Map<String, dynamic> json) {
    name = json['code'];
    hasAccess = json['has_access'];
  }
}

/// وضعیت پاسخ و فهرست مجوزهای برگشتی از API را نگه می‌دارد.
class PermissionModel {
  bool? status;
  List<PermissionItemModel>? data;

  PermissionModel({this.status, this.data});

  PermissionModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {
        data!.add(PermissionItemModel.fromJson(v));
      });
    }
  }
}

// TODO بعدا بررسی کن که ایا منطقیه این دو تا رو تو یک فایل جداگانه در نظر بگیرم
