import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_edit/customer_edit_state.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_edit/customer_edit_event.dart';
import 'package:ocean_sys/data/repository/customer_repository.dart';

/// انتخاب‌ها و ورودی فرم‌های مشتری را مدیریت می‌کند و ثبت آن‌ها را به مخزن می‌سپارد.
class CustomerEditBloc extends Bloc<CustomerEditEvent, CustomerEditState> {
  final CustomerRepository repository;

  final TextEditingController nationalCode = TextEditingController();
  final TextEditingController roleCode = TextEditingController();
  final TextEditingController postalCode = TextEditingController();
  final TextEditingController customername = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController customerboard = TextEditingController();
  final TextEditingController mobileNumber = TextEditingController();
  final TextEditingController mobileNumber2 = TextEditingController();
  final TextEditingController phoneNumber = TextEditingController();
  final TextEditingController storeArea = TextEditingController();
  final TextEditingController crmCustomerDescription = TextEditingController();
  final TextEditingController disActiveDescription = TextEditingController();

  CustomerEditBloc(this.repository) : super(CustomerEditState()) {
    on<ToggleCustomerVisit>(_onToggleCustomerVisit);
    on<ToggleOwnerInShop>(_onToggleOwnerInShop);
    on<ToggleCooperation>(_onToggleCooperation);
    on<SelectDisActive>(_onSelectDisActive);
    on<ToggleProduct>(_onToggleProduct);
    on<SendDisActiveDescription>(_onSendDisActiveDescription);
    on<TaskComplete>(_onTaskComplete);
    on<SendCRMCustomerDescription>(_onSendCRMCustomerDescription);
    on<SendProductCategoryCustomer>(_onSendProductCategoryCustomer);
    on<SendEditCustomer>(_onSendEditCustomer);
  }

  /// مشخص می‌کند مراجعه به مشتری انجام شده است یا نه.
  void _onToggleCustomerVisit(
    ToggleCustomerVisit event,
    Emitter<CustomerEditState> emit,
  ) {
    emit(state.copyWith(isCustomerVisit: event.value));
  }

  /// وضعیت حضور صاحب فروشگاه را در فرم تغییر می‌دهد.
  void _onToggleOwnerInShop(
    ToggleOwnerInShop event,
    Emitter<CustomerEditState> emit,
  ) {
    emit(state.copyWith(isOwnerInShop: event.value));
  }

  /// وضعیت همکاری مشتری را در فرم تغییر می‌دهد.
  void _onToggleCooperation(
    ToggleCooperation event,
    Emitter<CustomerEditState> emit,
  ) {
    emit(state.copyWith(isCooperation: event.value));
  }

  /// دلیل انتخاب‌شده برای غیرفعال‌سازی را در فرم نگه می‌دارد.
  void _onSelectDisActive(
    SelectDisActive event,
    Emitter<CustomerEditState> emit,
  ) {
    emit(state.copyWith(selectedDisActive: event.value));
  }

  /// دستهٔ محصول را به فهرست انتخاب‌ها اضافه می‌کند یا از آن برمی‌دارد.
  void _onToggleProduct(
    ToggleProduct event,
    Emitter<CustomerEditState> emit,
  ) {
    final products = List<String>.from(state.selectedProducts);
    if (products.contains(event.product)) {
      products.remove(event.product);
    } else {
      products.add(event.product);
    }
    emit(state.copyWith(selectedProducts: products));
  }

  /// دلیل و توضیح غیرفعال‌سازی را برای ثبت به مخزن تحویل می‌دهد.
  Future<void> _onSendDisActiveDescription(
    SendDisActiveDescription event,
    Emitter<CustomerEditState> emit,
  ) async {
    await repository.sendDisActiveDescription(
      event.customerCode,
      event.selectedDisActive,
      event.description,
      visitGroupId: event.visitGroupId,
    );
  }

  /// فقط ثبت تکمیل بازدید را به مخزن می‌سپارد؛ این رویداد فرمِ نیازمند GPS نیست.
  Future<void> _onTaskComplete(
    TaskComplete event,
    Emitter<CustomerEditState> emit,
  ) async {
    await repository.taskComplete(
      event.customerCode,
      visitGroupId: event.visitGroupId,
    );
  }

  /// توضیح CRM و انتخاب‌های فرم را برای ثبت به مخزن تحویل می‌دهد.
  Future<void> _onSendCRMCustomerDescription(
    SendCRMCustomerDescription event,
    Emitter<CustomerEditState> emit,
  ) async {
    await repository.sendCRMCustomerDescription(
      event.customerCode,
      event.description,
      event.isCustomerVisit,
      event.isOwnerInShop,
      event.isCooperation,
      visitGroupId: event.visitGroupId,
    );
  }

  /// فهرست دسته‌های انتخاب‌شده را برای ثبت به مخزن تحویل می‌دهد.
  Future<void> _onSendProductCategoryCustomer(
    SendProductCategoryCustomer event,
    Emitter<CustomerEditState> emit,
  ) async {
    await repository.sendProductCategoryCustomer(
      event.customerCode,
      event.selectedProducts,
      visitGroupId: event.visitGroupId,
    );
  }

  /// فیلدهای ویرایش‌شده را همراه کد مشتری و گروه بازدید به مخزن می‌سپارد.
  Future<void> _onSendEditCustomer(
    SendEditCustomer event,
    Emitter<CustomerEditState> emit,
  ) async {
    await repository.sendEditCustomer(
      customerCode: event.customerCode,
      visitGroupId: event.visitGroupId,
      nationalCode: event.nationalCode,
      roleCode: event.roleCode,
      postalCode: event.postalCode,
      customerBoard: event.customerBoard,
      customerName: event.customerName,
      address: event.address,
      mobileNumber: event.mobileNumber,
      mobileNumber2: event.mobileNumber2,
      phoneNumber: event.phoneNumber,
      storeArea: event.storeArea,
    );
  }

  /// پیش از بستن بلوک، کنترلرهای فیلدهای متنی را آزاد می‌کند.
  @override
  Future<void> close() {
    nationalCode.dispose();
    roleCode.dispose();
    postalCode.dispose();
    customername.dispose();
    address.dispose();
    customerboard.dispose();
    mobileNumber.dispose();
    mobileNumber2.dispose();
    phoneNumber.dispose();
    storeArea.dispose();
    crmCustomerDescription.dispose();
    disActiveDescription.dispose();
    return super.close();
  }
}
