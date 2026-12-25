/// اطلاعات شناسایی بازدید را برای درخواست تکمیل آن نگه می‌دارد.
class TaskComplete {
  final String customerCode;

  TaskComplete({required this.customerCode});

  Map<String, dynamic> toJson() => {"customer_code": customerCode};
}
