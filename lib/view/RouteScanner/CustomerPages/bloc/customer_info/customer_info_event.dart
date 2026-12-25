/// نوع پایهٔ رویدادهای بارگیری مشتریان.
abstract class CustomerInfoEvent {}

/// درخواست دریافت یا تازه‌سازی فهرست مشتریان.
class CustomerInfoFetchData extends CustomerInfoEvent {}
