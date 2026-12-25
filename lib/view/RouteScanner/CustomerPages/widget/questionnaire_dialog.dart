import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/constans/decrations.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/constans/text_style.dart';
import 'package:ocean_sys/data/repository/customer_repository.dart';
import 'package:ocean_sys/model/RouteScannerModel/customer_info_model.dart';
import 'package:ocean_sys/model/RouteScannerModel/questionnaire_model.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_questionnaire/customer_questionnaire_cubit.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_questionnaire/customer_questionnaire_state.dart';

/// فرم محاوره‌ای پرسش‌نامه را با Cubit باز می‌کند و تفاوت ثبت سرور و ذخیرهٔ آفلاین را اعلام می‌کند.
Future<void> showQuestionnaireDialog(
  BuildContext context,
  CustomerInfoModel customer,
) async {
  final visitGroupId = customer.visitGroupId;
  final customerCode = int.tryParse(customer.customerCode.toString());
  if (visitGroupId == null || customerCode == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'شناسهٔ مشتری یا گروه بازدید در دسترس نیست. فهرست مشتریان را تازه‌سازی کنید.',
        ),
      ),
    );
    return;
  }

  final repository = context.read<CustomerRepository>();
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider(
      create: (_) => CustomerQuestionnaireCubit(repository)..loadOptions(),
      child: _QuestionnaireDialog(
        customerCode: customerCode,
        visitGroupId: visitGroupId,
      ),
    ),
  );
  if (saved != null && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'پرسش‌نامه ثبت شد.'
              : 'پرسش‌نامه آفلاین ذخیره شد؛ موقعیت هنگام ارسال بررسی می‌شود.',
        ),
      ),
    );
  }
}

/// فرم محاوره‌ای پرسش‌نامه برای یک مشتری و گروه بازدید مشخص، بدون بخش عکس.
class _QuestionnaireDialog extends StatefulWidget {
  final int customerCode;
  final String visitGroupId;

  const _QuestionnaireDialog({
    required this.customerCode,
    required this.visitGroupId,
  });

  @override
  State<_QuestionnaireDialog> createState() => _QuestionnaireDialogState();
}

/// متن‌ها و گزینه‌های فرم را نگه می‌دارد و از وضعیت Cubit برای نمایش نتیجه استفاده می‌کند.
class _QuestionnaireDialogState extends State<_QuestionnaireDialog> {
  final _formKey = GlobalKey<FormState>();
  final _storeType = TextEditingController();
  final _totalArea = TextEditingController();
  final _branchCount = TextEditingController();
  final _inspectorNotes = TextEditingController();

  int? _ownershipTypeId;
  int? _locationTypeId;
  int? _customerTrafficId;
  int? _salesPotentialId;
  bool? _deliveryCapability;
  bool? _hasShelf;
  bool? _hasRefrigerator;

  @override
  void dispose() {
    _storeType.dispose();
    _totalArea.dispose();
    _branchCount.dispose();
    _inspectorNotes.dispose();
    super.dispose();
  }

  /// پاسخ‌های معتبر را به مدل درخواست تبدیل می‌کند و ثبت را به Cubit می‌سپارد.
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<CustomerQuestionnaireCubit>().submit(
      QuestionnaireRequest(
        customerCode: widget.customerCode,
        visitGroupId: widget.visitGroupId,
        storeType: _textOrNull(_storeType),
        ownershipTypeId: _ownershipTypeId,
        totalArea: double.tryParse(_normalizeNumber(_totalArea.text)),
        branchCount: int.tryParse(_normalizeNumber(_branchCount.text)),
        locationTypeId: _locationTypeId,
        customerTrafficId: _customerTrafficId,
        deliveryCapability: _deliveryCapability,
        salesPotentialId: _salesPotentialId,
        hasShelf: _hasShelf,
        hasRefrigerator: _hasRefrigerator,
        inspectorNotes: _textOrNull(_inspectorNotes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CustomerQuestionnaireCubit, CustomerQuestionnaireState>(
      listener: (context, state) {
        if (state.status == CustomerQuestionnaireStatus.saved) {
          Navigator.of(context).pop(true);
        } else if (state.status == CustomerQuestionnaireStatus.queued) {
          Navigator.of(context).pop(false);
        }
      },
      builder: (context, state) {
        final busy = state.status == CustomerQuestionnaireStatus.submitting;
        final options = state.options;
        return PopScope(
          canPop: !busy,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text('پرسش‌نامه', style: MyTextStyle.textBlack16),
              scrollable: true,
              content: SizedBox(
                width: 420,
                child: options != null
                    ? _buildForm(options, busy)
                    : state.status == CustomerQuestionnaireStatus.loadFailed
                    ? const Text(
                        'گزینه‌های پرسش‌نامه دریافت نشد. دوباره تلاش کنید.',
                      )
                    : const Center(
                        child: CircularProgressIndicator(
                          color: SolidColors.primaryColor,
                        ),
                      ),
              ),
              actionsPadding: const EdgeInsets.all(16),
              actions: [
                if (state.submitError case final message?)
                  Text(
                    message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                TextButton(
                  onPressed: busy ? null : () => Navigator.of(context).pop(),
                  child: const Text('انصراف'),
                ),
                if (state.status == CustomerQuestionnaireStatus.loadFailed)
                  ElevatedButton(
                    onPressed: context
                        .read<CustomerQuestionnaireCubit>()
                        .loadOptions,
                    style: MyDecorations.mainButtom,
                    child: Text('تلاش دوباره', style: MyTextStyle.bottomstyle),
                  ),
                if (options != null)
                  ElevatedButton(
                    onPressed: busy ? null : _submit,
                    style: MyDecorations.mainButtom,
                    child: Text(
                      busy ? 'در حال ثبت…' : 'ذخیره',
                      style: MyTextStyle.bottomstyle,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildForm(QuestionnaireOptions options, bool busy) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'تکمیل فیلدهای پرسش‌نامه اختیاری است.',
            style: MyTextStyle.textSmall12,
          ),
          const SizedBox(height: 12),
          _input('نوع فروشگاه', _storeType, busy, maxLength: 50),
          _lookup(
            'وضعیت مالکیت',
            options.ownershipTypes,
            busy,
            (value) => _ownershipTypeId = value,
          ),
          _input(
            'مساحت کل (مترمربع)',
            _totalArea,
            busy,
            keyboard: const TextInputType.numberWithOptions(decimal: true),
            validator: _validateArea,
          ),
          _input(
            'تعداد شعب',
            _branchCount,
            busy,
            keyboard: TextInputType.number,
            validator: _validateBranchCount,
          ),
          _lookup(
            'نوع محل فعالیت',
            options.locationTypes,
            busy,
            (value) => _locationTypeId = value,
          ),
          _lookup(
            'میزان مراجعهٔ مشتریان',
            options.customerTraffics,
            busy,
            (value) => _customerTrafficId = value,
          ),
          _yesNo(
            'امکان ارسال کالا',
            busy,
            (value) => _deliveryCapability = value,
          ),
          _lookup(
            'پتانسیل فروش',
            options.salesPotentials,
            busy,
            (value) => _salesPotentialId = value,
          ),
          _yesNo('قفسه دارد؟', busy, (value) => _hasShelf = value),
          _yesNo('یخچال دارد؟', busy, (value) => _hasRefrigerator = value),
          _input(
            'توضیحات بازرس',
            _inspectorNotes,
            busy,
            maxLength: 1000,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _input(
    String label,
    TextEditingController controller,
    bool busy, {
    int? maxLength,
    int maxLines = 1,
    TextInputType? keyboard,
    FormFieldValidator<String>? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      enabled: !busy,
      maxLength: maxLength,
      maxLines: maxLines,
      keyboardType: keyboard,
      validator: validator,
      style: MyTextStyle.textBlak12,
      decoration: MyDecorations.inputDecoration.copyWith(
        labelText: label,
        errorMaxLines: 3,
      ),
    ),
  );

  Widget _lookup(
    String label,
    List<QuestionnaireOption> options,
    bool busy,
    ValueChanged<int?> onChanged,
  ) => _dropdown<int>(
    label,
    [
      for (final option in options)
        DropdownMenuItem(
          value: option.id,
          child: Text(option.name, overflow: TextOverflow.ellipsis),
        ),
    ],
    busy,
    onChanged,
  );

  Widget _yesNo(String label, bool busy, ValueChanged<bool?> onChanged) =>
      _dropdown<bool>(
        label,
        const [
          DropdownMenuItem(value: true, child: Text('بله')),
          DropdownMenuItem(value: false, child: Text('خیر')),
        ],
        busy,
        onChanged,
      );

  Widget _dropdown<T>(
    String label,
    List<DropdownMenuItem<T>> items,
    bool busy,
    ValueChanged<T?> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<T>(
      isExpanded: true,
      decoration: MyDecorations.inputDecoration.copyWith(labelText: label),
      style: MyTextStyle.textBlak12,
      items: [
        DropdownMenuItem<T>(
          child: Text(
            items.isEmpty ? 'گزینه‌ای تعریف نشده است' : 'انتخاب نشده',
          ),
        ),
        ...items,
      ],
      onChanged: busy || items.isEmpty ? null : onChanged,
    ),
  );

  String? _textOrNull(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  String _normalizeNumber(String raw) => raw
      .trim()
      .replaceAllMapped(
        RegExp('[۰-۹٠-٩]'),
        (match) => '${match[0]!.codeUnitAt(0) & 15}',
      )
      .replaceAll(RegExp('[٫,]'), '.');

  String? _validateArea(String? input) {
    final text = _normalizeNumber(input ?? '');
    if (text.isEmpty) return null;
    final area = double.tryParse(text);
    if (!RegExp(r'^(?:[0-9]+(?:\.[0-9]{0,2})?|\.[0-9]{1,2})$').hasMatch(text) ||
        area == null ||
        area > 99999999.99) {
      return 'مساحت باید عددی نامنفی با حداکثر دو رقم اعشار باشد.';
    }
    return null;
  }

  String? _validateBranchCount(String? input) {
    final text = _normalizeNumber(input ?? '');
    if (text.isEmpty) return null;
    final count = int.tryParse(text);
    if (!RegExp(r'^[0-9]+$').hasMatch(text) ||
        count == null ||
        count < 1 ||
        count > 2147483647) {
      return 'تعداد شعب باید عدد صحیح و حداقل یک باشد.';
    }
    return null;
  }
}
