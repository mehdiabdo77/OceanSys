/// بدنهٔ درخواست نقطه شامل مختصات، نوع ثبت و در صورت نیاز کد مشتری.
class LatAndlongModel {
  final String? customerCode;
  final String pointType;
  final double lat;
  final double long;

  const LatAndlongModel.correction({
    required String customerCode,
    required this.lat,
    required this.long,
  }) : customerCode = customerCode, pointType = 'customer_correction';

  const LatAndlongModel.tracking({required this.lat, required this.long})
    : customerCode = null, pointType = 'tracking';

  Map<String, dynamic> toJson() {
    final map = {
      if (customerCode != null) 'customer_code': customerCode,
      'point_type': pointType,
      'lat': lat,
      'lng': long,
    };
    return map;
  }
}
