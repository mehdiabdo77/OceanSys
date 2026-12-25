import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';
import 'package:ocean_sys/constans/decrations.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/constans/text_style.dart';
import 'package:ocean_sys/model/UserModel/user_model.dart';
import 'package:ocean_sys/view/permissions/cubit/permission_cubit.dart';
import 'package:ocean_sys/view/permissions/cubit/permission_state.dart';
import 'package:ocean_sys/view/route_manager/widget/dialog_search_user.dart';

/// Cubit مورد نیاز برای فعال یا غیرفعال کردن حساب کاربران را در اختیار صفحه می‌گذارد.
class ChangeUserStatusPage extends StatelessWidget {
  const ChangeUserStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PermissionCubit()..loadData(),
      child: const ChangeUserStatusView(),
    );
  }
}

/// نمای جست‌وجو و انتخاب حساب برای مشاهده یا تغییر وضعیت آن.
class ChangeUserStatusView extends StatefulWidget {
  const ChangeUserStatusView({super.key});

  @override
  State<ChangeUserStatusView> createState() => _ChangeUserStatusViewState();
}

/// کاربر انتخاب‌شده را نگه می‌دارد و نتیجهٔ تغییر وضعیت حساب را نمایش می‌دهد.
class _ChangeUserStatusViewState extends State<ChangeUserStatusView> {
  UserModel? _selectedUser;
  final TextEditingController _userDisplayController = TextEditingController();

  @override
  void dispose() {
    _userDisplayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SolidColors.homepage,
      body: BlocConsumer<PermissionCubit, PermissionState>(
        listener: (context, state) {
          if (state is UserStatusUpdated) {
            showAppSnackBar(
              'موفق',
              state.message,
              backgroundColor: Colors.green.withValues(alpha: 0.8),
              foregroundColor: Colors.white,
            );
            setState(() {
              if (_selectedUser != null) {
                _selectedUser!.isActive = !(_selectedUser!.isActive == true);
              }
            });
          } else if (state is PermissionError) {
            showAppSnackBar(
              'خطا',
              state.message,
              backgroundColor: Colors.red.withValues(alpha: 0.8),
              foregroundColor: Colors.white,
            );
          }
        },
        builder: (context, state) {
          if (state is PermissionLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: MyDecorations.cardDecoration,
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('انتخاب کاربر', style: MyTextStyle.textBlack16),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _userDisplayController,
                        readOnly: true,
                        onTap: () async {
                          final user = await showDialog<UserModel>(
                            context: context,
                            builder: (context) => const DialogSearchUser(),
                          );
                          if (user != null) {
                            setState(() {
                              _selectedUser = user;
                              _userDisplayController.text =
                                  '${user.firstName ?? ''} ${user.lastName ?? ''} (${user.user ?? ''})';
                            });
                            if (mounted) {
                              context.read<PermissionCubit>().loadData();
                            }
                          }
                        },
                        style: MyTextStyle.textBlak12,
                        decoration: MyDecorations.inputDecoration.copyWith(
                          labelText: 'انتخاب کاربر',
                          labelStyle: MyTextStyle.textBlak12,
                          prefixIcon: const Icon(Icons.person_search),
                          hintStyle: MyTextStyle.textBlak12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_selectedUser != null)
                  Container(
                    decoration: MyDecorations.cardDecoration,
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('اطلاعات کاربر', style: MyTextStyle.textBlack16),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          'نام و نام خانوادگی',
                          '${_selectedUser!.firstName ?? ''} ${_selectedUser!.lastName ?? ''}',
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'نام کاربری',
                          _selectedUser!.user ?? 'ندارد',
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          'شناسه کاربر',
                          _selectedUser!.id?.toString() ?? 'ندارد',
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoRow(
                                'وضعیت فعلی',
                                _selectedUser!.isActive == true
                                    ? 'فعال'
                                    : 'غیرفعال',
                                color: _selectedUser!.isActive == true
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: state is PermissionUpdating
                              ? const Center(child: CircularProgressIndicator())
                              : ElevatedButton.icon(
                                  onPressed:
                                      _selectedUser != null &&
                                          _selectedUser!.user != null
                                      ? () {
                                          final nextState =
                                              !(_selectedUser!.isActive ==
                                                  true);
                                          context
                                              .read<PermissionCubit>()
                                              .updateUserStatus(
                                                username: _selectedUser!.user!,
                                                isActive: nextState,
                                              );
                                        }
                                      : null,
                                  icon: Icon(
                                    _selectedUser!.isActive == true
                                        ? Icons.person_off
                                        : Icons.person,
                                  ),
                                  style: MyDecorations.mainButtom.copyWith(
                                    backgroundColor: WidgetStateProperty.all(
                                      _selectedUser!.isActive == true
                                          ? Colors.red
                                          : SolidColors.accentColor,
                                    ),
                                  ),
                                  label: Text(
                                    _selectedUser!.isActive == true
                                        ? 'غیرفعال کردن کاربر'
                                        : 'فعال کردن کاربر',
                                  ),
                                ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    decoration: MyDecorations.cardDecoration,
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.person_search,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لطفاً ابتدا یک کاربر را انتخاب کنید',
                          style: MyTextStyle.textBlack16,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'برای انتخاب کاربر روی فیلد بالا کلیک کنید',
                          style: MyTextStyle.caption,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? color}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: MyTextStyle.textBlak12.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: MyTextStyle.textBlak12.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
