import 'package:ocean_sys/model/UserModel/Permission_model.dart';

/// مشخصات حساب، نقش، وضعیت فعال بودن و مجوزها را از پاسخ API نگه می‌دارد.
class UserModel {
  int? id;
  String? user;
  String? firstName;
  String? lastName;
  bool? isActive;
  PermissionModel? permission;

  UserModel();

  UserModel.fromjeson(Map<String, dynamic> element) {
    id = element['id'];
    user = element['username'];
    firstName = element['first_name'];
    lastName = element['last_name'];
    isActive = element['is_active'];
    permission = element['permission'] != null
        ? PermissionModel.fromJson(element['permission'])
        : null;
  }
}
