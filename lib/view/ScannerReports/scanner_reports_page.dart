import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/constans/text_style.dart';
import 'package:ocean_sys/view/ScannerReports/cubit/scanner_access_cubit.dart';
import 'package:ocean_sys/view/ScannerReports/scanner_monitor_page.dart';
import 'package:ocean_sys/view/ScannerReports/scanner_report_page.dart';

/// ورودی گزارش‌های اسکنر؛ بر اساس وضعیت دسترسی، فرم ورود یا منوی گزارش را نشان می‌دهد.
class ScannerReportsPage extends StatelessWidget {
  const ScannerReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScannerAccessCubit>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<ScannerAccessCubit, ScannerAccessState>(
        builder: (context, state) => Scaffold(
          backgroundColor: SolidColors.homepage,
          appBar: AppBar(
            title: const Text('گزارش‌ها'),
            actions: [
              if (!cubit.sharedSession &&
                  state.status == ScannerAccessStatus.allowed)
                IconButton(
                  tooltip: 'خروج از حساب اسکنر',
                  onPressed: cubit.signOut,
                  icon: const Icon(Icons.logout),
                ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: switch (state.status) {
                  ScannerAccessStatus.unconfigured => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'نشانی سرویس گزارش‌های اسکنر تنظیم نشده است.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  ScannerAccessStatus.loading =>
                    const CircularProgressIndicator(),
                  ScannerAccessStatus.error => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          state.message!,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      OutlinedButton(
                        onPressed: cubit.check,
                        child: const Text('بررسی مجدد دسترسی'),
                      ),
                    ],
                  ),
                  ScannerAccessStatus.login => _ScannerSignIn(
                    message: state.message,
                  ),
                  ScannerAccessStatus.allowed => ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.analytics_outlined,
                              color: colors.onPrimaryContainer,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'گزارش‌های اسکنر مسیر',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'پروندهٔ مشتریان و نقاط ثبت‌شده را از اینجا بررسی کنید.',
                              style: MyTextStyle.textBlak12.copyWith(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _ReportDestination(
                        title: 'گزارش مشتریان',
                        subtitle: 'مشخصات، فرم‌ها، سوابق بازدید و عکس‌ها',
                        icon: Icons.assignment_outlined,
                        onTap: () => _open(
                          context,
                          (_) =>
                              ScannerReportPage(repository: cubit.repository),
                        ),
                      ),
                      _ReportDestination(
                        title: 'رصد اسکنر',
                        subtitle: 'نقاط ثبت‌شده بر اساس تاریخ و نام کاربری',
                        icon: Icons.pin_drop_outlined,
                        onTap: () => _open(
                          context,
                          (_) =>
                              ScannerMonitorPage(repository: cubit.repository),
                        ),
                      ),
                    ],
                  ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// صفحهٔ گزارش را باز می‌کند و هنگام بازگشت، بررسی دسترسی را به Cubit می‌سپارد.
  Future<void> _open(BuildContext context, WidgetBuilder builder) async {
    final cubit = context.read<ScannerAccessCubit>();
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: builder));
    if (context.mounted) await cubit.check();
  }
}

/// کارت قابل‌انتخاب یکی از مقصدهای منوی گزارش، مانند پرونده‌ها یا پایش.
class _ReportDestination extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ReportDestination({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: CircleAvatar(child: Icon(icon)),
      title: Text(title),
      subtitle: Text(subtitle, overflow: TextOverflow.visible),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

/// فرم ورود به نشست گزارش اسکنر.
class _ScannerSignIn extends StatefulWidget {
  final String? message;
  const _ScannerSignIn({this.message});

  @override
  State<_ScannerSignIn> createState() => _ScannerSignInState();
}

/// ورودی‌های فرم ورود گزارش را نگه می‌دارد و ورود را به Cubit دسترسی می‌سپارد.
class _ScannerSignInState extends State<_ScannerSignIn> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  /// فقط پس از معتبر بودن فرم، نام کاربری و رمز را به Cubit می‌دهد.
  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<ScannerAccessCubit>().signIn(
      _username.text.trim(),
      _password.text,
    );
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'ورود به حساب اسکنر',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('از حساب دارای مجوز گزارش‌های اسکنر استفاده کنید.'),
          ),
          TextFormField(
            controller: _username,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'نام کاربری اسکنر',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'نام کاربری را وارد کنید.'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _password,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            onFieldSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'رمز عبور اسکنر',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value == null || value.isEmpty
                ? 'رمز عبور را وارد کنید.'
                : null,
          ),
          if (widget.message != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                widget.message!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('ورود')),
        ],
      ),
    ),
  );
}
