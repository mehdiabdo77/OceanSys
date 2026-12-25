import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ocean_sys/constans/decrations.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/constans/text_style.dart';
import 'package:ocean_sys/data/repository/customer_repository.dart';
import 'package:ocean_sys/model/RouteScannerModel/customer_info_model.dart';
import 'package:ocean_sys/model/RouteScannerModel/questionnaire_model.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_questionnaire/customer_questionnaire_cubit.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_questionnaire/customer_questionnaire_state.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/widget/questionnaire_photo_section.dart';

typedef QuestionnairePhotoPicker = Future<List<PlatformFile>> Function();

Future<List<PlatformFile>> _pickFromGallery() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    allowMultiple: true,
    withData: false,
  );
  return result?.files ?? <PlatformFile>[];
}

Future<List<PlatformFile>> _takeFromCamera() async {
  final photo = await ImagePicker().pickImage(
    source: ImageSource.camera,
    maxWidth: 2048,
    maxHeight: 2048,
    imageQuality: 90,
    requestFullMetadata: false,
  );
  if (photo == null) return [];
  return [
    PlatformFile(name: photo.name, size: await photo.length(), path: photo.path),
  ];
}

/// شناسه‌های بازدید را بررسی می‌کند، فرم را با Cubit باز می‌کند و نتیجه را اعلام می‌کند.
Future<void> openQuestionnairePage(
  BuildContext context,
  CustomerInfoModel customer, {
  QuestionnairePhotoPicker? pickPhotos,
  QuestionnairePhotoPicker? takePhoto,
}) async {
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
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => CustomerQuestionnaireCubit(repository)..loadOptions(),
        child: QuestionnairePage(
          customer: customer,
          customerCode: customerCode,
          visitGroupId: visitGroupId,
          pickPhotos: pickPhotos ?? _pickFromGallery,
          takePhoto: takePhoto ??
              (Platform.isAndroid || Platform.isIOS ? _takeFromCamera : null),
        ),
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

/// فرم پرسش‌نامهٔ مشتری با امکان افزودن عکس از گالری یا دوربین.
class QuestionnairePage extends StatefulWidget {
  final CustomerInfoModel customer;
  final int customerCode;
  final String visitGroupId;
  final QuestionnairePhotoPicker pickPhotos;
  final QuestionnairePhotoPicker? takePhoto;

  const QuestionnairePage({
    super.key,
    required this.customer,
    required this.customerCode,
    required this.visitGroupId,
    required this.pickPhotos,
    this.takePhoto,
  });

  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

/// ورودی‌ها، گزینه‌های انتخاب‌شده و عکس‌ها را تا واگذاری ثبت به Cubit نگه می‌دارد.
class _QuestionnairePageState extends State<QuestionnairePage> {
  static const _maxBytes = QuestionnairePhotoSection.maxPhotoMiB * 1024 * 1024;
  final _formKey = GlobalKey<FormState>();
  final _storeType = TextEditingController();
  final _totalArea = TextEditingController();
  final _branchCount = TextEditingController();
  final _inspectorNotes = TextEditingController();
  final _photos = <PlatformFile>[];
  bool _picking = false;
  String? _photoNotice;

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

  /// فقط عکس‌های غیرتکراری و دارای مسیر، قالب و حجم مجاز را به فرم اضافه می‌کند.
  Future<void> _pickPhotos(QuestionnairePhotoPicker picker, {bool camera = false}) async {
    if (_picking || _photos.length >= QuestionnairePhotoSection.maxPhotos) return;
    FocusScope.of(context).unfocus();
    setState(() => _picking = true);
    try {
      final files = await picker();
      if (!mounted || files.isEmpty) return;
      final selected = <PlatformFile>[];
      final seen = _photos.map((photo) => photo.path).toSet();
      var skipped = false;
      var overflow = false;
      for (final photo in files) {
        final path = photo.path;
        if (path == null || seen.contains(path)) {
          skipped = true;
          continue;
        }
        if (_photos.length + selected.length >= QuestionnairePhotoSection.maxPhotos) {
          overflow = true;
          break;
        }
        if (!const {'jpeg', 'jpg', 'png', 'webp'}.contains(photo.extension?.toLowerCase()) ||
            photo.size <= 0 || photo.size > _maxBytes) {
          skipped = true;
          continue;
        }
        seen.add(path);
        selected.add(photo);
      }
      setState(() {
        _photos.addAll(selected);
        _photoNotice = overflow
            ? 'ظرفیت تکمیل شد؛ همهٔ عکس‌های انتخاب‌شده اضافه نشدند.'
            : skipped
            ? 'عکس‌های تکراری، ناخوانا یا خارج از محدودیت اضافه نشدند.'
            : null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _photoNotice = camera
              ? 'دوربین باز نشد. دسترسی دوربین و تنظیمات دستگاه را بررسی کنید.'
              : 'انتخاب‌گر عکس باز نشد. دوباره تلاش کنید.';
        });
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  /// فرم را اعتبارسنجی می‌کند و پاسخ‌ها و مسیر عکس‌ها را برای ثبت به Cubit می‌دهد.
  void _submit() {
    if (_picking) return;
    final invalidFields = _formKey.currentState!.validateGranularly();
    if (invalidFields.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final field = invalidFields.first;
        if (field.mounted) {
          Scrollable.ensureVisible(field.context, duration: const Duration(milliseconds: 220), alignment: 0.15);
        }
      });
      return;
    }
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
      photoPaths: [for (final photo in _photos) photo.path!],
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
        final locked = busy || _picking;
        final options = state.options;
        final failed = state.status == CustomerQuestionnaireStatus.loadFailed;
        return PopScope(
          canPop: !locked,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: SolidColors.homepage,
              appBar: AppBar(
                leading: IconButton(
                  onPressed: locked ? null : () => Navigator.of(context).maybePop(),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const BackButtonIcon(),
                ),
                title: const Text('پرسش‌نامه مشتری'),
                backgroundColor: Colors.white,
              ),
              body: options == null
                  ? _loadingBody(context, failed)
                  : SafeArea(
                      bottom: false,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: SingleChildScrollView(
                            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _customerHeader(),
                                const SizedBox(height: 16),
                                QuestionnairePhotoSection(
                                  photos: _photos,
                                  picking: _picking,
                                  locked: locked,
                                  notice: _photoNotice,
                                  onAdd: () => _pickPhotos(widget.pickPhotos),
                                  onCamera: widget.takePhoto == null
                                      ? null
                                      : () => _pickPhotos(widget.takePhoto!, camera: true),
                                  onRemove: (index) => setState(() {
                                    _photos.removeAt(index);
                                    _photoNotice = null;
                                  }),
                                  onPreview: _previewPhoto,
                                ),
                                const SizedBox(height: 16),
                                _buildForm(options, locked),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
              bottomNavigationBar: options == null ? null : _submitBar(context, state, busy, locked),
            ),
          ),
        );
      },
    );
  }

  Widget _loadingBody(BuildContext context, bool failed) => Center(
    child: failed
        ? Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('گزینه‌های پرسش‌نامه دریافت نشد. دوباره تلاش کنید.', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: context.read<CustomerQuestionnaireCubit>().loadOptions,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('تلاش دوباره'),
                ),
              ],
            ),
          )
        : const CircularProgressIndicator(color: SolidColors.primaryColor),
  );

  Widget _customerHeader() {
    final customer = widget.customer;
    final name = customer.customerName?.toString().trim() ?? '';
    final board = customer.customerBoard?.toString().trim() ?? '';
    final route = customer.route?.toString().trim() ?? '';
    final title = board.isNotEmpty ? board : name.isNotEmpty ? name : 'مشتری';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF5FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.storefront_outlined, color: SolidColors.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: MyTextStyle.textBlack16, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(
                  ['کد مشتری ${widget.customerCode}', if (route.isNotEmpty) 'مسیر $route'].join('  ·  '),
                  style: MyTextStyle.textSmall12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitBar(BuildContext context, CustomerQuestionnaireState state, bool busy, bool locked) {
    final percent = state.uploadPercent;
    return Material(
      color: Colors.white,
      elevation: 4,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 608),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.submitError case final message?) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ),
                  const SizedBox(height: 8),
                ],
                if (busy) ...[
                  LinearProgressIndicator(
                    value: percent == null || percent >= 100 ? null : percent / 100,
                    color: SolidColors.primaryColor,
                  ),
                  const SizedBox(height: 10),
                ],
                FilledButton(
                  onPressed: locked ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: SolidColors.primaryColor,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(!busy ? 'ذخیره' : percent != null && percent < 100 ? 'ارسال عکس‌ها · $percent٪' : 'در حال ثبت…'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _previewPhoto(PlatformFile photo) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: const Color(0xFF101828),
            appBar: AppBar(title: const Text('پیش‌نمایش عکس')),
            body: SafeArea(
              child: Center(
                child: InteractiveViewer(
                  maxScale: 4,
                  child: Image.file(
                    File(photo.path!),
                    cacheWidth: 1600,
                    fit: BoxFit.contain,
                    semanticLabel: photo.name,
                    errorBuilder: (_, _, _) => const Text(
                      'پیش‌نمایش این عکس در دسترس نیست.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(QuestionnaireOptions options, bool busy) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('اطلاعات فروشگاه', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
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
