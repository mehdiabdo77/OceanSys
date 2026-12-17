import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';

class ApiUrlConstant {
  ApiUrlConstant._();

  static String get baseUrl {
    final saved = AppStorage.instance.read(StorageKey.serverAddress)?.trim();
    if (saved == null || saved.isEmpty) return 'http://192.168.1.2:8282/';
    return saved.endsWith('/') ? saved : '$saved/';
  }

  static String get login => '${baseUrl}token';
  static String get userdata => '${baseUrl}getUserdata';
  static String get getAllUserdata => '${baseUrl}getAllUserdata';
  static String get getRoleList => '${baseUrl}get_role_list';
  static String get getPermissionList => '${baseUrl}get_permission_list';
  static String get register => '${baseUrl}register';
  static String get editPermissionUser => '${baseUrl}edit_permission_user';
  static String get editPermissionRole => '${baseUrl}edit_permission_role';
  static String get coustmoerinfo => '${baseUrl}getCustomerData';
  static String get disactiveCode => '${baseUrl}disActiveCustomer';
  static String get productCategory => '${baseUrl}ProductCategory';
  static String get crmCustomerDescription =>
      '${baseUrl}CRMCustomerDescription';
  static String get editCoustomerInfo => '${baseUrl}editcoustomerinfo';
  static String get questionnaire => '${baseUrl}questionnaire';
  static String get questionnaireOptions => '${baseUrl}questionnaire/options';
  static String get questionnaireWithPhotos =>
      '${baseUrl}questionnaire/with-photos';
  static String get scannerReportCustomers =>
      '${baseUrl}scanner-report/customers';
  static String scannerReportCustomer(int code) =>
      '$scannerReportCustomers/$code';
  static String scannerReportPhotos(int code) =>
      '${scannerReportCustomer(code)}/photos';
  static String scannerReportPhoto(int code, int photoId) =>
      '${scannerReportPhotos(code)}/$photoId/content';
  static String get latAndLong => '${baseUrl}point';
  static String get taskComplete => '${baseUrl}task_complete';
  static String get setRoute => '${baseUrl}set_rout';
  static String get deleteRoute => '${baseUrl}del_rout';

  static String get changeUserRole => '${baseUrl}change_user_role';
  static String get getAllRolesPermissions =>
      '${baseUrl}get_all_roles_permissions';

  static String updateUserStatus(String username) => '$baseUrl$username/status';

  // Scanner Report
  static String get scannerReportToken => login;

  static String get scannerReportAccess => '${baseUrl}scanner-report/access';

  static String scannerReportHistory(int code, String section) =>
      '${scannerReportCustomer(code)}/history/$section';

  // Scanner Monitor
  static String get scannerMonitorUsernames =>
      '${baseUrl}scanner-report/monitor/usernames';

  static String get scannerMonitorPoints =>
      '${baseUrl}scanner-report/monitor/points';
}
