import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/view/auth/login_page.dart';
import 'package:ocean_sys/route_manager/names.dart';
import 'package:ocean_sys/view/main/menu_page.dart';
import 'package:ocean_sys/view/splash_screen.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/customer_page.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/customer_page_idit.dart';
import 'package:ocean_sys/view/RouteScanner/route_scanner.dart';
import 'package:ocean_sys/view/RouteScanner/map/map_page.dart';
import 'package:ocean_sys/view/manage%20_user/widgets/add_user_page.dart';

class Pages {
  Pages._();

  static final Map<String, WidgetBuilder> routes = {
    '/': (_) => const SplashScreen(),
    NamedRoute.loginPage: (_) => const LoginPage(),
    NamedRoute.mapPage: (_) => const MapPage(),
    NamedRoute.homepage: (_) => const MainScreen(),
    NamedRoute.customerPage: (_) => const CustomerPage(),
    NamedRoute.customerPageIdit: (_) => const CustomerPageIdit(),
    NamedRoute.menuPage: (_) => const MenuPage(),
    NamedRoute.addUserPage: (_) => const AddUserPage(),
  };
}
