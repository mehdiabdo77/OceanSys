/// نوع پایهٔ رویدادهای فرم‌های مشتری.
abstract class CustomerEditEvent {}

/// مقدار جدید گزینهٔ مراجعه به مشتری را می‌آورد.
class ToggleCustomerVisit extends CustomerEditEvent {
  final bool value;
  ToggleCustomerVisit(this.value);
}

/// مقدار جدید گزینهٔ حضور صاحب فروشگاه را می‌آورد.
class ToggleOwnerInShop extends CustomerEditEvent {
  final bool value;
  ToggleOwnerInShop(this.value);
}

/// مقدار جدید گزینهٔ همکاری مشتری را می‌آورد.
class ToggleCooperation extends CustomerEditEvent {
  final bool value;
  ToggleCooperation(this.value);
}

/// دلیل انتخاب‌شده برای غیرفعال‌سازی را مشخص می‌کند.
class SelectDisActive extends CustomerEditEvent {
  final String value;
  SelectDisActive(this.value);
}

/// انتخاب یک دستهٔ محصول را فعال یا لغو می‌کند.
class ToggleProduct extends CustomerEditEvent {
  final String product;
  ToggleProduct(this.product);
}

/// اطلاعات لازم برای ثبت دلیل و توضیح غیرفعال‌سازی را حمل می‌کند.
class SendDisActiveDescription extends CustomerEditEvent {
  final dynamic customerCode;
  final String selectedDisActive;
  final String description;
  final String? visitGroupId;
  SendDisActiveDescription(
    this.customerCode,
    this.selectedDisActive,
    this.description, {
    required this.visitGroupId,
  });
}

/// درخواست تکمیل بازدید برای مشتری و گروه بازدید مشخص.
class TaskComplete extends CustomerEditEvent {
  final dynamic customerCode;
  final String? visitGroupId;
  TaskComplete(this.customerCode, {required this.visitGroupId});
}

/// داده‌های فرم توضیحات CRM را برای ثبت حمل می‌کند.
class SendCRMCustomerDescription extends CustomerEditEvent {
  final dynamic customerCode;
  final String description;
  final bool isCustomerVisit;
  final bool isOwnerInShop;
  final bool isCooperation;
  final String? visitGroupId;
  SendCRMCustomerDescription(
    this.customerCode,
    this.description,
    this.isCustomerVisit,
    this.isOwnerInShop,
    this.isCooperation, {
    required this.visitGroupId,
  });
}

/// فهرست دسته‌های انتخاب‌شدهٔ مشتری را برای ثبت حمل می‌کند.
class SendProductCategoryCustomer extends CustomerEditEvent {
  final dynamic customerCode;
  final List<String> selectedProducts;
  final String? visitGroupId;
  SendProductCategoryCustomer(
    this.customerCode,
    this.selectedProducts, {
    required this.visitGroupId,
  });
}

/// فیلدهای ویرایش‌شدهٔ مشتری و شناسه‌های لازم برای ثبت را حمل می‌کند.
class SendEditCustomer extends CustomerEditEvent {
  final dynamic customerCode;
  final String? nationalCode;
  final int? roleCode;
  final String? postalCode;
  final String? customerBoard;
  final String? customerName;
  final String? address;
  final String? mobileNumber;
  final String? mobileNumber2;
  final String? phoneNumber;
  final int storeArea;
  final String? visitGroupId;
  SendEditCustomer({
    required this.customerCode,
    required this.visitGroupId,
    this.nationalCode,
    this.roleCode,
    this.postalCode,
    this.customerBoard,
    this.customerName,
    this.address,
    this.mobileNumber,
    this.mobileNumber2,
    this.phoneNumber,
    required this.storeArea,
  });
}
