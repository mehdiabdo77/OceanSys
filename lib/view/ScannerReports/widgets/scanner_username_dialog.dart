import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/data/repository/scanner_report_repository.dart';
import 'package:ocean_sys/view/ScannerReports/cubit/scanner_page_cubit.dart';

/// گفت‌وگوی جست‌وجو و انتخاب نام کاربری برای صفحهٔ پایش اسکنر.
class ScannerUsernameDialog extends StatelessWidget {
  final ValueChanged<String> onSelected;
  const ScannerUsernameDialog({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScannerPageCubit<String>>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('انتخاب نام کاربری'),
        content: SizedBox(
          width: 420,
          height: 360,
          child: Column(
            children: [
              TextField(
                onChanged: cubit.search,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'جست‌وجوی نام کاربری',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: BlocBuilder<ScannerPageCubit<String>, ScannerPageState<String>>(
                builder: (context, state) {
                  if (state.items.isEmpty && !state.loading && state.error == null) {
                    return const Center(child: Text('نام کاربری با نقطهٔ ثبت‌شده یافت نشد.', textAlign: TextAlign.center));
                  }
                  return ListView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      for (final username in state.items)
                        ListTile(
                          leading: const Icon(Icons.person_outline),
                          title: Text(username, maxLines: 2, overflow: TextOverflow.ellipsis),
                          onTap: () => onSelected(username),
                        ),
                      if (state.loading)
                        const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                      else if (state.error case final error?) ...[
                        Padding(padding: const EdgeInsets.all(8), child: Text(scannerReportError(error), textAlign: TextAlign.center)),
                        TextButton(onPressed: cubit.more, child: const Text('تلاش مجدد')),
                      ] else if (state.nextPage != null)
                        TextButton(onPressed: cubit.more, child: const Text('نام‌های کاربری بیشتر')),
                    ],
                  );
                },
              )),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('انصراف'))],
      ),
    );
  }
}
