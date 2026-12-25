import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/data/repository/scanner_report_repository.dart';
import 'package:ocean_sys/model/ScannerReports/scanner_monitor_model.dart';
import 'package:ocean_sys/view/ScannerReports/cubit/scanner_page_cubit.dart';
import 'package:ocean_sys/view/ScannerReports/widgets/scanner_monitor_map.dart';
import 'package:ocean_sys/view/ScannerReports/widgets/scanner_username_dialog.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

/// صفحهٔ پایش اسکنر برای مشاهدهٔ نقاط ثبت‌شدهٔ یک کاربر در روز انتخابی.
class ScannerMonitorPage extends StatefulWidget {
  final ScannerReportRepository repository;
  const ScannerMonitorPage({super.key, required this.repository});

  @override
  State<ScannerMonitorPage> createState() => _ScannerMonitorPageState();
}

/// روز و کاربر را نگه می‌دارد و فهرست کاربرها را بر اساس تاریخ انتخاب‌شده بار می‌کند.
class _ScannerMonitorPageState extends State<ScannerMonitorPage> {
  Jalali _day = Jalali.now();
  String? _username;

  String get _dayLabel =>
      '${_day.year}/${_day.month.toString().padLeft(2, '0')}/${_day.day.toString().padLeft(2, '0')}';

  Future<void> _chooseDay() async {
    // تغییر روز، انتخاب کاربر قبلی را پاک می‌کند؛ فهرست کاربران به تاریخ وابسته است.
    final picked = await showPersianDatePicker(
      context: context,
      initialDate: _day,
      firstDate: Jalali(1300),
      lastDate: Jalali.now(),
      textDirection: TextDirection.rtl,
    );
    if (!mounted ||
        picked == null ||
        (picked.year == _day.year &&
            picked.month == _day.month &&
            picked.day == _day.day))
      return;
    setState(() {
      _day = picked;
      _username = null;
    });
  }

  /// گفت‌وگوی انتخاب کاربر را با جست‌وجو و صفحه‌بندی نتایج همین روز باز می‌کند.
  Future<void> _chooseUser() async {
    final day = _day.toDateTime();
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => BlocProvider(
        create: (_) => ScannerPageCubit<String>(
          (search, page, request) =>
              widget.repository.usernames(day, search, page, request),
        ),
        child: ScannerUsernameDialog(
          onSelected: (value) => Navigator.of(dialogContext).pop(value),
        ),
      ),
    );
    if (mounted && selected != null) setState(() => _username = selected);
  }

  @override
  Widget build(BuildContext context) {
    final username = _username;
    final day = _day.toDateTime();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: SolidColors.whitecolor,
        appBar: AppBar(title: const Text('رصد اسکنر')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card.outlined(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.calendar_month_outlined),
                          title: const Text('تاریخ ثبت'),
                          subtitle: Text(_dayLabel),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _chooseDay,
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.person_search_outlined),
                          title: const Text('نام کاربری'),
                          subtitle: Text(username ?? 'انتخاب کاربر'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _chooseUser,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: username == null
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'تاریخ را مشخص کنید و یک نام کاربری را انتخاب کنید.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : BlocProvider(
                            key: ValueKey((_dayLabel, username)),
                            create: (_) =>
                                ScannerPageCubit<ScannerMonitorPoint>(
                                  (_, page, request) => widget.repository
                                      .points(day, username, page, request),
                                ),
                            child: _ScannerPoints(username: username),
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

/// وضعیت بارگیری نقاط، نقشه و فهرست نقاط کاربر را نشان می‌دهد.
class _ScannerPoints extends StatelessWidget {
  final String username;
  const _ScannerPoints({required this.username});

  void _details(BuildContext context, ScannerMonitorPoint point) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  point.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (point.customerCode case final code?)
                  Text('کد مشتری: $code'),
                Text('نوع نقطه: ${point.typeLabel}'),
                Text('نام کاربری: $username'),
                Text('ساعت ثبت (سرور): ${point.timeLabel}'),
                const SizedBox(height: 8),
                SelectableText(
                  'عرض: ${point.latitude.toStringAsFixed(6)}\nطول: ${point.longitude.toStringAsFixed(6)}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScannerPageCubit<ScannerMonitorPoint>>();
    return BlocBuilder<
      ScannerPageCubit<ScannerMonitorPoint>,
      ScannerPageState<ScannerMonitorPoint>
    >(
      builder: (context, state) {
        final points = state.items;
        final colors = Theme.of(context).colorScheme;
        return RefreshIndicator(
          onRefresh: cubit.refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: points.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                if (points.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ScannerMonitorMap(
                      points: points,
                      onPointTap: (point) => _details(context, point),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${points.length} نقطهٔ بارگیری‌شده · ردیابی زنده نیست',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                  ],
                );
              }
              if (index == points.length + 1) {
                if (state.loading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                if (state.error case final error?) {
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          scannerReportError(error),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      OutlinedButton(
                        onPressed: cubit.more,
                        child: const Text('تلاش مجدد'),
                      ),
                    ],
                  );
                }
                if (points.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'برای این تاریخ و کاربر نقطه‌ای ثبت نشده است.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return state.nextPage == null
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: cubit.more,
                        child: const Text('نقاط بیشتر'),
                      );
              }
              final point = points[index - 1];
              return Card.outlined(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(
                    point.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${point.typeLabel} · ساعت ${point.timeLabel}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _details(context, point),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
