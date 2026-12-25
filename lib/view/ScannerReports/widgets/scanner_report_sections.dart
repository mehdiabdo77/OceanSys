part of '../scanner_report_page.dart';

/// کارت بازشوندهٔ یک بخش گزارش که می‌تواند در حالت بسته هم پیش‌نمایش نشان دهد.
class _ReportSectionCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool warning;
  final Widget? collapsedPreview;
  final WidgetBuilder builder;

  const _ReportSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.builder,
    this.warning = false,
    this.collapsedPreview,
  });

  @override
  State<_ReportSectionCard> createState() => _ReportSectionCardState();
}

/// باز و بسته بودن کارت و زمان نمایش پیش‌نمایش را مدیریت می‌کند.
class _ReportSectionCardState extends State<_ReportSectionCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final preview = widget.collapsedPreview;
    final tile = ExpansionTile(
      // ویجت بارگیری دادهٔ این بخش فقط هنگام باز شدن ساخته می‌شود.
      maintainState: false,
      onExpansionChanged: preview == null
          ? null
          : (expanded) => setState(() => _expanded = expanded),
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 14),
      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      leading: _ReportIcon(widget.icon, warning: widget.warning),
      title: Text(
        widget.title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        widget.subtitle,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          overflow: TextOverflow.visible,
        ),
      ),
      children: [
        const Divider(),
        Builder(builder: widget.builder),
      ],
    );
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: preview == null
          ? tile
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tile,
                Visibility(
                  visible: !_expanded,
                  maintainState: true,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: preview,
                  ),
                ),
              ],
            ),
    );
  }
}

/// آیکون استاندارد بخش گزارش با امکان نمایش رنگ هشدار.
class _ReportIcon extends StatelessWidget {
  final IconData icon;
  final bool warning;

  const _ReportIcon(this.icon, {this.warning = false});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: warning ? colors.errorContainer : colors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(
          icon,
          color: warning ? colors.error : colors.onPrimaryContainer,
          size: 21,
        ),
      ),
    );
  }
}

/// یک برچسب کوتاه برای نمایش اطلاعات یا وضعیت در کارت گزارش.
class _ReportTag extends StatelessWidget {
  final String text;
  final IconData? icon;

  const _ReportTag(this.text, {this.icon});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (icon != null) Icon(icon, size: 16, color: colors.error),
            Text(
              text,
              style: TextStyle(
                color: colors.onSurface,
                overflow: TextOverflow.visible,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// پیام و آیکون مناسب را زمانی نشان می‌دهد که یک بخش داده‌ای ندارد.
class _ReportEmpty extends StatelessWidget {
  final IconData icon;
  final String message;

  const _ReportEmpty({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: color, overflow: TextOverflow.visible),
          ),
        ],
      ),
    );
  }
}

const _customerFieldLabels = {
  'customer_name': 'نام مشتری',
  'customer_board': 'نام تابلو',
  'national_code': 'کد ملی',
  'phone': 'تلفن ثابت',
  'mobile': 'موبایل',
  'mobile2': 'موبایل دوم',
  'address': 'نشانی',
  'postal_code': 'کد پستی',
  'route': 'مسیر',
  'area': 'ناحیه',
  'zone': 'زون',
  'region': 'منطقه',
  'role_code': 'کد نقش مشتری',
  'store_area': 'متراژ فروشگاه (متر مربع)',
  'latitude': 'عرض جغرافیایی',
  'longitude': 'طول جغرافیایی',
  'customer_status': 'وضعیت در اطلاعات پایه',
};

/// اطلاعات پایهٔ مشتری را با برچسب‌های فارسی نمایش می‌دهد.
class _CustomerFields extends StatelessWidget {
  final ScannerReportDetail detail;

  const _CustomerFields({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailField('کد مشتری', detail.customer.code.toString()),
        for (final entry in _customerFieldLabels.entries)
          _DetailField(entry.value, detail.fields[entry.key]?.toString()),
        _DetailField(
          'تاریخ آخرین بازدید ثبت‌شده',
          _formatStoredDate(context, detail.fields['visit_date']),
        ),
        _DetailField(
          'گروه آخرین بازدید ثبت‌شده',
          detail.fields['visit_group_id']?.toString(),
        ),
      ],
    );
  }
}

/// آخرین ویرایش و دلیل غیرفعال‌سازی مشتری را در صورت وجود نمایش می‌دهد.
class _CustomerChanges extends StatelessWidget {
  final ScannerReportDetail detail;

  const _CustomerChanges({required this.detail});

  @override
  Widget build(BuildContext context) {
    final edit = detail.edit;
    final deactivation = detail.deactivation;
    if (edit == null && deactivation == null) {
      return const _ReportEmpty(
        icon: Icons.edit_note,
        message: 'تغییری برای این مشتری ثبت نشده است.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (deactivation != null)
          _RecordPanel(
            title: 'غیرفعال‌سازی مشتری',
            submission: deactivation,
            warning: true,
            children: [
              _DetailField('دلیل', deactivation.reason),
              _DetailField('توضیحات', deactivation.description),
            ],
          ),
        if (edit != null)
          _RecordPanel(
            title: 'آخرین ویرایش ثبت‌شده',
            submission: edit,
            children: [
              if (edit.changes.isEmpty)
                const Text(
                  'مقادیر ثبت‌شده تفاوتی با اطلاعات پایهٔ فعلی ندارند.',
                  overflow: TextOverflow.visible,
                ),
              for (final change in edit.changes) ...[
                const Divider(),
                Text(
                  _customerFieldLabels[change.field] ?? change.field,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                _DetailField(
                  'اطلاعات پایه',
                  change.originalValue ?? 'ثبت نشده',
                ),
                _DetailField('مقدار ثبت‌شده', change.submittedValue),
              ],
            ],
          ),
      ],
    );
  }
}

/// برچسب و مقدار یک فیلد گزارش را نمایش می‌دهد و مقدار خالی را پنهان می‌کند.
class _DetailField extends StatelessWidget {
  final String label;
  final String? value;

  const _DetailField(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final contents = value?.trim();
    if (contents == null || contents.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: contents),
          ],
        ),
        style: TextStyle(color: colors.onSurface),
        overflow: TextOverflow.visible,
      ),
    );
  }
}

/// نمای مشترک رکوردهای گزارش، همراه با مشخصات ثبت و موقعیت در صورت وجود.
class _RecordPanel extends StatelessWidget {
  final String title;
  final ScannerReportSubmission submission;
  final bool warning;
  final List<Widget> children;

  const _RecordPanel({
    required this.title,
    required this.submission,
    this.warning = false,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = submission.createdAt;
    final point = submission.mapPoint;
    final captured = point?.capturedAt;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: warning ? colors.errorContainer : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: warning ? colors.onErrorContainer : colors.onSurface,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.visible,
          ),
          const SizedBox(height: 4),
          _DetailField('ثبت‌کننده', submission.submittedBy),
          _DetailField(
            'زمان ثبت',
            date == null ? null : _dateTime(context, date),
          ),
          _DetailField('گروه بازدید', submission.visitGroupId),
          if (point != null) ...[
            _DetailField(
              'عرض جغرافیایی محل ثبت فرم',
              point.latitude.toStringAsFixed(6),
            ),
            _DetailField(
              'طول جغرافیایی محل ثبت فرم',
              point.longitude.toStringAsFixed(6),
            ),
            if (captured != null)
              _DetailField(
                'زمان ثبت روی گوشی',
                _dateTime(context, captured.toLocal()),
              ),
          ],
          ...children,
        ],
      ),
    );
  }
}

/// عنوان، توضیح و آیکون نمایشی هر نوع تاریخچه را مشخص می‌کند.
extension on ScannerReportSection {
  IconData get icon => switch (this) {
    ScannerReportSection.products => Icons.shopping_bag_outlined,
    ScannerReportSection.crm => Icons.forum_outlined,
    ScannerReportSection.questionnaires => Icons.assignment_turned_in_outlined,
    ScannerReportSection.visits => Icons.history,
  };

  String get title => switch (this) {
    ScannerReportSection.products => 'خریدهای گزارش‌شده',
    ScannerReportSection.crm => 'فرم‌های CRM',
    ScannerReportSection.questionnaires => 'پرسش‌نامه‌های تکمیل‌شده',
    ScannerReportSection.visits => 'سوابق بازدید',
  };

  String get subtitle => switch (this) {
    ScannerReportSection.products =>
      'کالاهای اعلام‌شده در بازدید، نه فاکتور فروش',
    ScannerReportSection.crm => 'اطلاعات و توضیحات ثبت‌شده دربارهٔ مشتری',
    ScannerReportSection.questionnaires => 'پاسخ‌های فرم و عکس‌های مرتبط',
    ScannerReportSection.visits => 'زمان، بازرس و وضعیت بازدید',
  };
}

/// تاریخچهٔ بخش انتخاب‌شدهٔ پرونده را از مخزن می‌گیرد و رکوردها را نمایش می‌دهد.
class _ReportHistory extends StatelessWidget {
  final int code;
  final ScannerReportRepository repository;
  final ScannerReportSection section;

  const _ReportHistory({
    required this.code,
    required this.repository,
    required this.section,
  });

  @override
  Widget build(BuildContext context) {
    return _PagedRecords<ScannerReportRecord>(
      fetch: (beforeId, token) => repository.history(
        code,
        section,
        beforeId: beforeId,
        cancelToken: token,
      ),
      empty: _ReportEmpty(
        icon: section.icon,
        message: 'رکوردی در این بخش ثبت نشده است.',
      ),
      moreLabel: 'سوابق بیشتر',
      builder: (context, records) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final record in records) _record(context, record)],
      ),
    );
  }

  Widget _record(BuildContext context, ScannerReportRecord record) {
    final fields = record.fields;
    String? value(String key) => fields[key]?.toString();
    String? yesNo(String key) => switch (fields[key]) {
      true => 'بله',
      false => 'خیر',
      _ => null,
    };
    final photoCount = fields['photo_count'] as int? ?? 0;
    final visitStatus = switch (fields['visit_status']) {
      1 => 'اتمام بازدید ثبت شده',
      2 => 'اطلاعات بازدید ثبت شده',
      _ => value('visit_status'),
    };
    return _RecordPanel(
      title: switch (record.section) {
        ScannerReportSection.products => value('sku') ?? 'محصول ${record.id}',
        ScannerReportSection.crm => 'فرم CRM ${record.id}',
        ScannerReportSection.questionnaires => 'پرسش‌نامه ${record.id}',
        ScannerReportSection.visits => 'بازدید ${record.id}',
      },
      submission: record,
      children: switch (record.section) {
        ScannerReportSection.products => [],
        ScannerReportSection.crm => [
          _DetailField('مشتری بازدید شد', yesNo('is_customer_visit')),
          _DetailField('مالک در فروشگاه بود', yesNo('is_owner_in_shop')),
          _DetailField('همکاری', yesNo('is_cooperation')),
          _DetailField('توضیحات', value('description')),
        ],
        ScannerReportSection.questionnaires => [
          _DetailField('شناسهٔ بازدید', value('visit_id')),
          _DetailField('نوع فروشگاه', value('store_type')),
          _DetailField('نوع مالکیت', value('ownership_type')),
          _DetailField('مساحت (متر مربع)', value('total_area')),
          _DetailField('تعداد شعب', value('branch_count')),
          _DetailField('نوع محل', value('location_type')),
          _DetailField('میزان مراجعه', value('customer_traffic')),
          _DetailField('پتانسیل فروش', value('sales_potential')),
          _DetailField('امکان ارسال', yesNo('delivery_capability')),
          _DetailField('قفسه دارد', yesNo('has_shelf')),
          _DetailField('یخچال دارد', yesNo('has_refrigerator')),
          _DetailField('توضیحات بازرس', value('inspector_notes')),
          if (photoCount > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.photo_outlined),
                label: Text('عکس‌های این فرم ($photoCount)'),
                onPressed: () => _openQuestionnairePhotos(context, record.id),
              ),
            ),
        ],
        ScannerReportSection.visits => [
          _DetailField(
            'تاریخ بازدید',
            _formatStoredDate(context, fields['visit_date']),
          ),
          _DetailField('وضعیت بازدید', visitStatus),
          _DetailField(
            'ویرایش مشتری در این بازدید ثبت شد',
            yesNo('edit_status'),
          ),
        ],
      },
    );
  }

  void _openQuestionnairePhotos(BuildContext context, int id) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(title: Text('عکس‌های پرسش‌نامه $id')),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _CustomerPhotos(
                    code: code,
                    repository: repository,
                    questionnaireId: id,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// نمایش عمومی نتایج صفحه‌بندی‌شده با امکان دریافت نتایج بیشتر.
class _PagedRecords<T> extends StatefulWidget {
  final Future<ScannerReportSlice<T>> Function(int? beforeId, CancelToken token)
  fetch;
  final Widget Function(BuildContext context, List<T> items) builder;
  final Widget empty;
  final String? moreLabel;

  const _PagedRecords({
    required this.fetch,
    required this.builder,
    required this.empty,
    this.moreLabel,
  });

  @override
  State<_PagedRecords<T>> createState() => _PagedRecordsState<T>();
}

/// نتایج دریافت‌شده، نشانگر صفحهٔ بعد و وضعیت خطا یا بارگیری را نگه می‌دارد.
class _PagedRecordsState<T> extends State<_PagedRecords<T>> {
  final _items = <T>[];
  CancelToken? _request;
  int? _beforeId;
  Object? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _request?.cancel();
    super.dispose();
  }

  /// صفحهٔ بعد را با شناسهٔ مرزی می‌گیرد و رکوردهای تازه را به فهرست اضافه می‌کند.
  Future<void> _load() async {
    if (_loading) return;
    final request = _request = CancelToken();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.fetch(_beforeId, request);
      if (!mounted || request.isCancelled) return;
      setState(() {
        _items.addAll(page.items);
        _beforeId = page.nextBeforeId;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request.isCancelled) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_items.isNotEmpty) widget.builder(context, _items),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator.adaptive()),
          )
        else if (_error case final error?)
          _ReportError(error: error, onRetry: _load)
        else if (_items.isEmpty)
          widget.empty
        else if (_beforeId != null && widget.moreLabel != null)
          Center(
            child: TextButton(onPressed: _load, child: Text(widget.moreLabel!)),
          ),
      ],
    );
  }
}

String? _formatStoredDate(BuildContext context, Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  return date == null ? null : _dateTime(context, date);
}
