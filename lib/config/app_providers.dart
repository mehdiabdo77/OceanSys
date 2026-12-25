import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/data/repository/customer_info_repository.dart';
import 'package:ocean_sys/data/repository/customer_repository.dart';
import 'package:ocean_sys/data/repository/location_repository.dart';
import 'package:ocean_sys/data/repository/route_repository.dart';
import 'package:ocean_sys/data/repository/user_repository.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_edit/customer_edit_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_info/customer_info_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/bloc/main_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_bloc.dart';
import 'package:ocean_sys/view/auth/cubit/login_cubit.dart';
import 'package:ocean_sys/view/main/bloc/user_bloc.dart';
import 'package:ocean_sys/view/route_manager/bloc/route_bloc.dart';

/// مخزن‌ها و BLoCهای مشترک را می‌سازد تا صفحه‌های زیرمجموعه به آن‌ها دسترسی داشته باشند.
class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => CustomerRepository()),
        RepositoryProvider(create: (_) => UserRepository()),
        RepositoryProvider(create: (_) => CustomerInfoRepository()),
        RepositoryProvider(create: (_) => LocationRepository()),
        RepositoryProvider(create: (_) => RouteRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => LoginCubit()),
          BlocProvider(
            create: (context) => UserBloc(context.read<UserRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                CustomerInfoBloc(context.read<CustomerInfoRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                CustomerEditBloc(context.read<CustomerRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                LocationSyncBloc(context.read<LocationRepository>()),
          ),
          BlocProvider(
            create: (context) => RouteBloc(context.read<RouteRepository>()),
          ),
          BlocProvider(create: (_) => MainBloc()),
        ],
        child: child,
      ),
    );
  }
}
