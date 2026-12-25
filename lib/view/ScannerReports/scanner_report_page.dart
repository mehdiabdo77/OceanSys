import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/data/repository/scanner_report_repository.dart';
import 'package:ocean_sys/model/RouteScannerModel/scanner_report_model.dart';
import 'package:ocean_sys/model/ScannerReports/scanner_monitor_model.dart';
import 'package:ocean_sys/view/ScannerReports/cubit/scanner_page_cubit.dart';

part 'widgets/scanner_report_sections.dart';
part 'widgets/scanner_report_photos.dart';

/// فهرست گزارش مشتریان را باز می‌کند و Cubit جست‌وجو را با مخزن گزارش می‌سازد.
class ScannerReportPage extends StatelessWidget {
  const ScannerReportPage({super.key, required this.repository});
  final ScannerReportRepository repository;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        ScannerPageCubit<ScannerReportCustomer>((search, _, request) async {
          final customers = await repository.customers(
            search,
            cancelToken: request,
          );
          return ScannerMonitorPageData(customers, null);
        }),
    child: _ScannerCustomerList(repository: repository),
  );
}

/// نمای جست‌وجو و انتخاب مشتری برای باز کردن پروندهٔ گزارش.
class _ScannerCustomerList extends StatefulWidget {
  final ScannerReportRepository repository;

  const _ScannerCustomerList({required this.repository});

  @override
  State<_ScannerCustomerList> createState() => _ScannerCustomerListState();
}

/// کادر جست‌وجو و رفتن از فهرست به صفحهٔ جزئیات مشتری را مدیریت می‌کند.
class _ScannerCustomerListState extends State<_ScannerCustomerList> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openCustomer(ScannerReportCustomer customer) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _CustomerDetailPage(
          customer: customer,
          repository: widget.repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScannerPageCubit<ScannerReportCustomer>>();
    final state = context
        .watch<ScannerPageCubit<ScannerReportCustomer>>()
        .state;
    final customers = state.items;
    final error = state.error;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('گزارش مشتریان'),
        ),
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
                        Text(
                          'پرونده‌های مشتریان',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _controller,
                          maxLength: 150,
                          textInputAction: TextInputAction.search,
                          onChanged: cubit.search,
                          onSubmitted: (_) => cubit.refresh(),
                          decoration: InputDecoration(
                            labelText: 'جست‌وجوی مشتری',
                            hintText: 'نام، تابلو، کد مشتری یا کد ملی',
                            counterText: '',
                            filled: true,
                            fillColor: colors.surfaceContainerLow,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _controller.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'پاک کردن جست‌وجو',
                                    onPressed: () {
                                      _controller.clear();
                                      cubit.search('');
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
                        ? Center(
                            child: _ReportError(
                              error: error,
                              onRetry: cubit.refresh,
                            ),
                          )
                        : state.loading
                        ? const Center(child: CircularProgressIndicator())
                        : RefreshIndicator(
                            onRefresh: cubit.refresh,
                            child: ListView.separated(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                              itemCount: customers.isEmpty
                                  ? 1
                                  : customers.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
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
                                  color: customer.isDeactivated
                                      ? colors.errorContainer
                                      : null,
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    leading: _ReportIcon(
                                      customer.isDeactivated
                                          ? Icons.block_outlined
                                          : Icons.storefront_outlined,
                                      warning: customer.isDeactivated,
                                    ),
                                    textColor: customer.isDeactivated
                                        ? colors.onErrorContainer
                                        : colors.onSurface,
                                    title: Text(
                                      customer.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      [
                                        'کد ${customer.code} · مسیر ${customer.route}',
                                        'آخرین اسکن: ${_dateTime(context, customer.lastScannedAt)}',
                                        if (customer.isDeactivated) 'غیرفعال',
                                      ].join('\n'),
                                      overflow: TextOverflow.visible,
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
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

/// صفحهٔ پروندهٔ یک مشتری شامل مشخصات، تغییرات، عکس‌ها و تاریخچه.
class _CustomerDetailPage extends StatefulWidget {
  final ScannerReportCustomer customer;
  final ScannerReportRepository repository;

  const _CustomerDetailPage({required this.customer, required this.repository});

  @override
  State<_CustomerDetailPage> createState() => _CustomerDetailPageState();
}

/// بارگیری جزئیات، تلاش مجدد و لغو درخواست هنگام بستن صفحه را مدیریت می‌کند.
class _CustomerDetailPageState extends State<_CustomerDetailPage> {
  CancelToken? _request;
  late Future<ScannerReportDetail> _detail;

  @override
  void initState() {
    super.initState();
    _detail = _fetch();
  }

  /// درخواست قبلی را لغو می‌کند و جزئیات را دوباره از مخزن گزارش می‌گیرد.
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
        appBar: AppBar(
          title: const Text('پروندهٔ مشتری'),
        ),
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
                    return Center(
                      child: _ReportError(
                        error: snapshot.error!,
                        onRetry: () => setState(() => _detail = _fetch()),
                      ),
                    );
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
                        subtitle:
                            'عکس‌های اخیر؛ برای دیدن همهٔ عکس‌ها بخش را باز کنید.',
                        collapsedPreview: _CustomerPhotos(
                          code: code,
                          repository: repository,
                          preview: true,
                        ),
                        builder: (_) =>
                            _CustomerPhotos(code: code, repository: repository),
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
                          builder: (_) => _ReportHistory(
                            code: code,
                            repository: repository,
                            section: section,
                          ),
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

/// خلاصهٔ مشخصات و وضعیت مشتری را بالای پرونده نمایش می‌دهد.
class _CustomerHeader extends StatelessWidget {
  final ScannerReportDetail detail;

  const _CustomerHeader({required this.detail});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final customer = detail.customer;
    final deactivated = customer.isDeactivated;
    final background = deactivated
        ? colors.errorContainer
        : colors.primaryContainer;
    final foreground = deactivated
        ? colors.onErrorContainer
        : colors.onPrimaryContainer;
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
                if (customer.route.trim().isNotEmpty)
                  _ReportTag('مسیر ${customer.route}'),
                if (deactivated)
                  const _ReportTag('غیرفعال', icon: Icons.block_outlined),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              customer.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (customer.name.trim().isNotEmpty &&
                customer.name.trim() != customer.title.trim())
              Text(customer.name),
            const SizedBox(height: 12),
            Text('آخرین اسکن: ${_dateTime(context, customer.lastScannedAt)}'),
            if (detail.fields['scanner_name'] case final String name
                when name.trim().isNotEmpty)
              Text('بازرس: $name'),
          ],
        ),
      ),
    );
  }
}

/// خطای دریافت گزارش و دکمهٔ تلاش مجدد را نمایش می‌دهد.
class _ReportError extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _ReportError({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final failure = error;
    final status = failure is DioException
        ? failure.response?.statusCode
        : null;
    final message = scannerReportError(error);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            overflow: TextOverflow.visible,
          ),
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
