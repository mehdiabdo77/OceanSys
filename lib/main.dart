import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/data/storage/app_storage.dart';
import 'package:ocean_sys/view/auth/cubit/login_cubit.dart';
import 'package:ocean_sys/cubit/user/user_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_info/customer_info_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_edit/customer_edit_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/bloc/main_bloc.dart';
import 'package:ocean_sys/data/repository/customer_repository.dart';
import 'package:ocean_sys/data/repository/user_repository.dart';
import 'package:ocean_sys/data/repository/customer_info_repository.dart';
import 'package:ocean_sys/data/repository/location_repository.dart';
import 'package:ocean_sys/data/repository/route_repository.dart';
import 'package:ocean_sys/view/route_manager/bloc/route_bloc.dart';
import 'package:ocean_sys/route_manager/pages.dart';
import 'package:ocean_sys/view/widgets/app_snack_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => CustomerRepository()),
        RepositoryProvider(create: (context) => UserRepository()),
        RepositoryProvider(create: (context) => CustomerInfoRepository()),
        RepositoryProvider(create: (context) => LocationRepository()),
        RepositoryProvider(create: (context) => RouteRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => LoginCubit()),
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
          BlocProvider(create: (context) => MainBloc()),
        ],
        child: MaterialApp(
          locale: const Locale('fa'),
          supportedLocales: const [Locale('fa'), Locale('en')],
          localizationsDelegates: const [
            // متریال پکیج material_ui برای ویجت‌های خود اپ.
            GlobalMaterialLocalizations.delegate,
            // متریال استاندارد Flutter برای ویجت‌های پکیج‌های جانبی
            // (مثل persian_datetime_picker) که روی package:flutter/material.dart
            // ساخته شده‌اند.
            // ignore: deprecated_member_use
            flutter_localizations.GlobalMaterialLocalizations.delegate,
            flutter_localizations.GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          debugShowCheckedModeBanner: false,
          routes: Pages.routes,
          scaffoldMessengerKey: appScaffoldMessengerKey,
          theme: ThemeData(
            fontFamily: "dona",
            textTheme: const TextTheme(
              titleLarge: TextStyle(color: Colors.black87, fontSize: 18),
              bodyLarge: TextStyle(
                color: Colors.white,
                fontSize: 15,
                overflow: TextOverflow.ellipsis,
                fontFamily: "dona",
              ),
              bodyMedium: TextStyle(
                color: Colors.black,
                fontSize: 12,
                overflow: TextOverflow.ellipsis,
                fontFamily: "dona",
              ),
              bodySmall: TextStyle(
                color: Colors.white,
                fontSize: 12,
                overflow: TextOverflow.ellipsis,
                fontFamily: "dona",
              ),
              labelMedium: TextStyle(
                color: Colors.black,
                fontSize: 13,
                overflow: TextOverflow.ellipsis,
                fontFamily: "dona",
              ),
              labelSmall: TextStyle(color: Colors.black87, fontSize: 10),
            ),
          ),
        ),
      ),
    );
  }
}
