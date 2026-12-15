import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/data/repository/scanner_report_repository.dart';
import 'package:ocean_sys/model/RouteScannerModel/scanner_report_model.dart';

part 'widget/scanner_report_sections.dart';
part 'widget/scanner_report_photos.dart';

class ScannerReportPage extends StatefulWidget {
  final ScannerReportRepository repository;

  const ScannerReportPage({super.key, required this.repository});

  @override
  State<ScannerReportPage> createState() => _ScannerReportPageState();
}

class _ScannerReportPageState extends State<ScannerReportPage> {
  final _controller = TextEditingController();
  Timer? _debounce;
  CancelToken? _request;
  List<ScannerReportCustomer>? _customers;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _request?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _searchChanged(String _) {
    _request?.cancel();
    _debounce?.cancel();
    setState(() {
      _customers = null;
      _error = null;
    });
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _load() async {
    _debounce?.cancel();
    _request?.cancel();
    final request = _request = CancelToken();
    setState(() => _error = null);
    try {
      final customers = await widget.repository.customers(
        _controller.text.trim(),
        cancelToken: request,
      );
      if (mounted && !request.isCancelled) {
        setState(() => _customers = customers);
      }
    } catch (error) {
      if (mounted && !request.isCancelled) {
        setState(() => _error = error);
      }
    }
  }

  void _openCustomer(ScannerReportCustomer customer) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => _CustomerDetailPage(
        customer: customer,
        repository: widget.repository,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final customers = _customers;
    final error = _error;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('گزارش اسکنر مسیر')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('پرونده‌های مشتریان', style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _controller,
                          maxLength: 150,
                          textInputAction: TextInputAction.search,
                          onChanged: _searchChanged,
                          onSubmitted: (_) => _load(),
                          decoration: InputDecoration(
                            labelText: 'جست‌وجوی مشتری',
                            hintText: 'نام، تابلو، کد مشتری یا کد ملی',
                            counterText: '',
                            filled: true,
                            fillColor: colors.surfaceContainerLow,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _controller.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'پاک کردن جست‌وجو',
                                    onPressed: () {
                                      _controller.clear();
                                      _searchChanged('');
                                    },
                                    icon: const Icon(Icons.clear),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: error != null
                        ? Center(child: _ReportError(error: error, onRetry: _load))
                        : customers == null
                        ? const Center(child: CircularProgressIndicator())
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.separated(
                              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                              itemCount: customers.isEmpty ? 1 : customers.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                if (customers.isEmpty) {
                                  return _ReportEmpty(
                                    icon: Icons.search_off,
                                    message: _controller.text.trim().isEmpty
                                        ? 'هنوز مشتری اسکن‌شده‌ای وجود ندارد.'
                                        : 'مشتری مطابق جست‌وجو پیدا نشد.',
                                  );
                                }
                                final customer = customers[index];
                                return Card.outlined(
                                  margin: EdgeInsets.zero,
                                  color: customer.isDeactivated ? colors.errorContainer : null,
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    leading: _ReportIcon(
                                      customer.isDeactivated ? Icons.block_outlined : Icons.storefront_outlined,
                                      warning: customer.isDeactivated,
                                    ),
                                    textColor: customer.isDeactivated ? colors.onErrorContainer : colors.onSurface,
                                    title: Text(customer.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    subtitle: Text([
                                      'کد ${customer.code} · مسیر ${customer.route}',
                                      'آخرین اسکن: ${_dateTime(context, customer.lastScannedAt)}',
                                      if (customer.isDeactivated) 'غیرفعال',
                                    ].join('\n'), overflow: TextOverflow.visible),
                                    trailing: const Icon(Icons.chevron_left),
                                    onTap: () => _openCustomer(customer),
                                  ),
                                );
                              },
                            ),
                          ),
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

class _CustomerDetailPage extends StatefulWidget {
  final ScannerReportCustomer customer;
  final ScannerReportRepository repository;

  const _CustomerDetailPage({required this.customer, required this.repository});

  @override
  State<_CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<_CustomerDetailPage> {
  CancelToken? _request;
  late Future<ScannerReportDetail> _detail;

  @override
  void initState() {
    super.initState();
    _detail = _fetch();
  }

  Future<ScannerReportDetail> _fetch() {
    _request?.cancel();
    final request = _request = CancelToken();
    return widget.repository.detail(widget.customer.code, cancelToken: request);
  }

  @override
  void dispose() {
    _request?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = widget.repository;
    final code = widget.customer.code;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('پروندهٔ مشتری')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: FutureBuilder<ScannerReportDetail>(
                future: _detail,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: _ReportError(
                      error: snapshot.error!,
                      onRetry: () => setState(() => _detail = _fetch()),
                    ));
                  }
                  final detail = snapshot.data!;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      _CustomerHeader(detail: detail),
                      const SizedBox(height: 16),
                      _ReportSectionCard(
                        icon: Icons.collections_outlined,
                        title: 'عکس‌های بازدید',
                        subtitle: 'عکس‌های اخیر؛ برای دیدن همهٔ عکس‌ها بخش را باز کنید.',
                        collapsedPreview: _CustomerPhotos(code: code, repository: repository, preview: true),
                        builder: (_) => _CustomerPhotos(code: code, repository: repository),
                      ),
                      _ReportSectionCard(
                        icon: Icons.badge_outlined,
                        title: 'اطلاعات مشتری',
                        subtitle: 'مشخصات، راه‌های تماس و نشانی',
                        builder: (_) => _CustomerFields(detail: detail),
                      ),
                      _ReportSectionCard(
                        icon: Icons.edit_note,
                        title: 'تغییرات ثبت‌شده',
                        subtitle: 'آخرین ویرایش و اطلاعات غیرفعال‌سازی',
                        warning: detail.customer.isDeactivated,
                        builder: (_) => _CustomerChanges(detail: detail),
                      ),
                      for (final section in ScannerReportSection.values)
                        _ReportSectionCard(
                          icon: section.icon,
                          title: section.title,
                          subtitle: section.subtitle,
                          builder: (_) => _ReportHistory(code: code, repository: repository, section: section),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomerHeader extends StatelessWidget {
  final ScannerReportDetail detail;

  const _CustomerHeader({required this.detail});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final customer = detail.customer;
    final deactivated = customer.isDeactivated;
    final background = deactivated ? colors.errorContainer : colors.primaryContainer;
    final foreground = deactivated ? colors.onErrorContainer : colors.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [background, Color.lerp(background, colors.surface, .35)!],
        ),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: foreground, overflow: TextOverflow.visible),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _ReportIcon(Icons.storefront_outlined, warning: deactivated),
                _ReportTag('کد ${customer.code}'),
                if (customer.route.trim().isNotEmpty) _ReportTag('مسیر ${customer.route}'),
                if (deactivated) const _ReportTag('غیرفعال', icon: Icons.block_outlined),
              ],
            ),
            const SizedBox(height: 12),
            Text(customer.title, style: theme.textTheme.headlineSmall?.copyWith(color: foreground, fontWeight: FontWeight.bold)),
            if (customer.name.trim().isNotEmpty && customer.name.trim() != customer.title.trim())
              Text(customer.name),
            const SizedBox(height: 12),
            Text('آخرین اسکن: ${_dateTime(context, customer.lastScannedAt)}'),
            if (detail.fields['scanner_name'] case final String name when name.trim().isNotEmpty)
              Text('بازرس: $name'),
          ],
        ),
      ),
    );
  }
}

class _ReportError extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _ReportError({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final failure = error;
    final status = failure is DioError ? failure.response?.statusCode : null;
    final message = switch (status) {
      401 => 'نشست شما معتبر نیست. دوباره وارد شوید.',
      403 => 'مجوز مشاهدهٔ گزارش اسکنر مسیر را ندارید.',
      404 => 'اطلاعات موردنظر پیدا نشد.',
      _ => 'دریافت اطلاعات ممکن نشد. اتصال به سرور را بررسی کنید.',
    };
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center, overflow: TextOverflow.visible),
          if (status != 401 && status != 403)
            TextButton(onPressed: onRetry, child: const Text('تلاش دوباره')),
        ],
      ),
    );
  }
}

String _dateTime(BuildContext context, DateTime date) {
  final localizations = MaterialLocalizations.of(context);
  return '${localizations.formatCompactDate(date)} · '
      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
}
