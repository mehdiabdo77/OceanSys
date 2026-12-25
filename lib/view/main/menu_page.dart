import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/constans/permission_constans.dart';
import 'package:ocean_sys/constans/storage_const.dart';
import 'package:ocean_sys/constans/text_style.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/view/main/bloc/user_bloc.dart';
import 'package:ocean_sys/view/main/bloc/user_state.dart';
import 'package:ocean_sys/data/repository/scanner_report_repository.dart';
import 'package:ocean_sys/gen/assets.gen.dart';
import 'package:ocean_sys/data/repository/customer_repository.dart';
import 'package:ocean_sys/view/ScannerReports/cubit/scanner_access_cubit.dart';
import 'package:ocean_sys/view/ScannerReports/scanner_reports_page.dart';
import 'package:ocean_sys/view/manage%20_user/user_manager.dart';
import 'package:ocean_sys/view/route_manager/route_manager.dart';
import 'package:ocean_sys/view/widgets/menuWidget.dart';
import 'package:ocean_sys/view/RouteScanner/route_scanner.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_event.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_bloc.dart';
import 'package:ocean_sys/view/permissions/permissions_page.dart';
import 'package:ocean_sys/view/permissions/cubit/permission_cubit.dart';
import 'package:ocean_sys/data/services/dio_service.dart';

/// منوی اصلی که بخش‌های برنامه را بر اساس مجوزهای کاربر نشان می‌دهد.
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

/// بارگیری حساب را شروع می‌کند و فعال بودن ارسال دوره‌ای موقعیت را بر اساس مجوزها تعیین می‌کند.
class _MenuPageState extends State<MenuPage> {
  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(UserFetchData());
  }

  @override
  Widget build(BuildContext context) {
    // final cubit = context.read<ScannerAccessCubit>();
    return Scaffold(
      backgroundColor: SolidColors.homepage,
      appBar: AppBar(title: Text("Menu", style: MyTextStyle.appBarStyle)),
      body: BlocListener<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserLoaded) {
            final userBloc = context.read<UserBloc>();
            final canSyncLocation =
                userBloc.checkPermission(
                  PermissionConstans.customerScan,
                  state.user,
                ) ||
                userBloc.checkPermission(
                  PermissionConstans.newCustomer,
                  state.user,
                );

            context.read<LocationSyncBloc>().add(
              StartLocationSync(enabled: canSyncLocation),
            );
          }
        },
        child: BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            if (state is UserLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is UserError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<UserBloc>().add(UserFetchData());
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              );
            } else if (state is UserLoaded) {
              final userBloc = context.read<UserBloc>();
              return RefreshIndicator(
                onRefresh: () async {
                  userBloc.add(UserFetchData());
                },
                child: GridView.count(
                  crossAxisCount: 2,
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    if (userBloc.checkPermission(
                      PermissionConstans.customerScan,
                      state.user,
                    ))
                      MenuItem(
                        svgPath: Assets.icons.route.path,
                        title: "Route Manager",
                        subtitle: " اضافه کردن بازرسی مسیر ",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RouteManager(),
                            ),
                          );
                        },
                      ),
                    if (userBloc.checkPermission(
                      PermissionConstans.customerScan,
                      state.user,
                    ))
                      MenuItem(
                        svgPath: Assets.icons.customerScan.path,
                        title: "scan customer",
                        subtitle: "بازرسی مشتریان مسیر",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MainScreen(),
                            ),
                          );
                        },
                      ),
                    if (userBloc.checkPermission(
                      PermissionConstans.scannerReportView,
                      state.user,
                    ))
                      MenuItem(
                        svgPath: Assets.icons.customerScan.path,
                        title: 'گزارش اسکنر مسیر',
                        subtitle: 'جست‌وجو و مشاهدهٔ مشتریان اسکن‌شده',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                create: (_) => ScannerAccessCubit(
                                  ScannerReportRepository(
                                    dioService: DioService(),
                                    sessionToken: AppStorage.instance.read(
                                      StorageKey.token,
                                    ),
                                  ),
                                  sharedSession: true,
                                ),
                                child: const ScannerReportsPage(),
                              ),
                            ),
                          );
                        },
                      ),
                    if (userBloc.checkPermission(
                      PermissionConstans.uploadData,
                      state.user,
                    ))
                      MenuItem(
                        svgPath: Assets.icons.upload.path,
                        title: "upload data",
                        subtitle: "ارسال اطلاعات ارسال نشده",
                        onTap: () {
                          context
                              .read<CustomerRepository>()
                              .sendOfflineRequest();
                        },
                      ),
                    if (userBloc.checkPermission(
                      PermissionConstans.userManage,
                      state.user,
                    ))
                      MenuItem(
                        svgPath: Assets.icons.userManager.path,
                        title: "USER",
                        subtitle: "مدیریت کاربران (افزودن کاربر)",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const UserManager(),
                            ),
                          );
                        },
                      ),
                    if (userBloc.checkPermission(
                      PermissionConstans.newCustomer,
                      state.user,
                    ))
                      MenuItem(
                        svgPath: Assets.icons.storeAdd.path,
                        title: "New Customer",
                        subtitle: "اضافه کردن کاربران جدید",
                        isComingSoon: true,
                        onTap: () {},
                      ),
                    if (userBloc.checkPermission(
                      PermissionConstans.competitorPrices,
                      state.user,
                    ))
                      MenuItem(
                        svgPath: Assets.icons.competitorPrices.path,
                        title: 'Competitor Prices',
                        subtitle: 'استعلام قیمت رقبا',
                        isComingSoon: true,
                        onTap: () {},
                      ),
                    if (userBloc.checkPermission(
                      PermissionConstans.userManage,
                      state.user,
                    ))
                      MenuItem(
                        svgPath: Assets.icons.userManager.path,
                        title: 'User Permissions',
                        subtitle: 'مدیریت دسترسی‌ها',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BlocProvider(
                                create: (context) =>
                                    PermissionCubit()..loadData(),
                                child: const PermissionsPage(),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              );
            }
            return const Center(child: Text('Unknown state'));
          },
        ),
      ),
    );
  }
}
