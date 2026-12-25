import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';
import 'package:ocean_sys/model/UserModel/user_model.dart';
import 'package:ocean_sys/model/permission_list_model.dart';
import 'package:ocean_sys/model/role_model.dart';
import 'cubit/permission_cubit.dart';
import 'cubit/permission_state.dart';
import 'widgets/users_tab.dart';
import 'widgets/roles_tab.dart';

/// صفحهٔ مدیریت دسترسی با تب‌های کاربران و نقش‌ها.
class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

/// تب فعال، فیلترها و وضعیت دریافت اطلاعات مدیریت دسترسی را در صفحه هماهنگ می‌کند.
class _PermissionsPageState extends State<PermissionsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _userFilterStatus = 'all'; // 'all', 'active', 'inactive'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('فیلتر کاربران'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text('همه کاربران'),
                value: 'all',
                groupValue: _userFilterStatus,
                onChanged: (val) {
                  setState(() {
                    _userFilterStatus = val!;
                  });
                  Navigator.pop(ctx);
                },
              ),
              RadioListTile<String>(
                title: const Text('فقط کاربران فعال'),
                value: 'active',
                groupValue: _userFilterStatus,
                onChanged: (val) {
                  setState(() {
                    _userFilterStatus = val!;
                  });
                  Navigator.pop(ctx);
                },
              ),
              RadioListTile<String>(
                title: const Text('فقط کاربران غیرفعال'),
                value: 'inactive',
                groupValue: _userFilterStatus,
                onChanged: (val) {
                  setState(() {
                    _userFilterStatus = val!;
                  });
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SolidColors.appBorColor,
      appBar: AppBar(
        backgroundColor: SolidColors.appBorColor,
        title: const Text('مدیریت دسترسی‌ها'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: () => _showFilterDialog(context),
            tooltip: 'فیلتر کاربران',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'کاربران'),
            Tab(text: 'نقش‌ها'),
          ],
        ),
      ),
      body: BlocConsumer<PermissionCubit, PermissionState>(
        listener: (context, state) {
          if (state is UserStatusUpdated || state is UserRoleUpdated) {
            showAppSnackBar(
              'موفق',
              state is UserStatusUpdated
                  ? state.message
                  : (state as UserRoleUpdated).message,
              backgroundColor: Colors.green.withValues(alpha: 0.8),
              foregroundColor: Colors.white,
            );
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
          if (state is PermissionLoading || state is PermissionUpdating) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PermissionError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<PermissionCubit>().loadData(),
                    child: const Text('تلاش مجدد'),
                  ),
                ],
              ),
            );
          } else if (state is PermissionLoaded ||
              state is PermissionUpdated ||
              state is UserStatusUpdated ||
              state is UserRoleUpdated) {
            late final List<UserModel> users;
            late final List<RoleModel> roles;
            late final List<PermissionListModel> permissions;
            if (state is PermissionLoaded) {
              users = state.users;
              roles = state.roles;
              permissions = state.permissions;
            } else if (state is PermissionUpdated ||
                state is UserStatusUpdated ||
                state is UserRoleUpdated) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              controller: _tabController,
              children: [
                UsersTab(
                  users: users,
                  permissions: permissions,
                  roles: roles,
                  filterStatus: _userFilterStatus,
                ),
                RolesTab(roles: roles, permissions: permissions),
              ],
            );
          } else if (state is PermissionInitial) {
            context.read<PermissionCubit>().loadData();
            return const Center(child: CircularProgressIndicator());
          }
          return const SizedBox();
        },
      ),
    );
  }
}
