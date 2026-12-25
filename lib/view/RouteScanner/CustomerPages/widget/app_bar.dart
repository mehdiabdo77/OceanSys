import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/select_location_page.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_edit/customer_edit_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_edit/customer_edit_event.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_info/customer_info_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_info/customer_info_event.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_info/customer_info_state.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_event.dart';

/// نوار بالای پرونده با دو عملیات مستقل: تکمیل بازدید و اصلاح مختصات مشتری.
AppBar customAppBar(BuildContext context, int? index) {
  return AppBar(
    elevation: 0,
    backgroundColor: SolidColors.appBorColor,
    actions: [
      IconButton(
        onPressed: () async {
          final customerInfoBloc = context.read<CustomerInfoBloc>();
          final customerEditBloc = context.read<CustomerEditBloc>();
          if (customerInfoBloc.state is CustomerInfoLoaded &&
              index != null &&
              index <
                  (customerInfoBloc.state as CustomerInfoLoaded)
                      .customers
                      .length) {
            final customer =
                (customerInfoBloc.state as CustomerInfoLoaded).customers[index];
            // تکمیل بازدید فقط وضعیت آن را تغییر می‌دهد و مختصاتی نمی‌فرستد.
            customerEditBloc.add(
              TaskComplete(
                customer.customerCode.toString(),
                visitGroupId: customer.visitGroupId,
              ),
            );
            if (context.mounted) {
              customerInfoBloc.add(CustomerInfoFetchData());
            }
          }
        },
        icon: const Icon(Icons.check_circle_outline, size: 28),
        color: SolidColors.accentColor,
      ),
      IconButton(
        onPressed: () async {
          final customerInfoBloc = context.read<CustomerInfoBloc>();
          final locationSyncBloc = context.read<LocationSyncBloc>();
          if (customerInfoBloc.state is CustomerInfoLoaded &&
              index != null &&
              index <
                  (customerInfoBloc.state as CustomerInfoLoaded)
                      .customers
                      .length) {
            final customer =
                (customerInfoBloc.state as CustomerInfoLoaded).customers[index];

            // نقشه از GPS شروع می‌شود؛ اگر در دسترس نباشد، از مختصات مشتری یا مرکز پیش‌فرض استفاده می‌کند.
            final locationState = locationSyncBloc.state;
            final gpsLat = locationState.lat;
            final gpsLong = locationState.long;
            final hasGps = gpsLat != 0.0 && gpsLong != 0.0;

            final customerLat = double.tryParse(customer.latitude.toString());
            final customerLong = double.tryParse(customer.longitude.toString());
            final hasCustomerLocation =
                customerLat != null &&
                customerLong != null &&
                customerLat != 0.0 &&
                customerLong != 0.0;

            final initialPosition = hasGps
                ? LatLng(gpsLat, gpsLong)
                : hasCustomerLocation
                ? LatLng(customerLat, customerLong)
                : const LatLng(35.6892, 51.3890);

            final selected = await Navigator.push<LatLng>(
              context,
              MaterialPageRoute(
                builder: (context) => SelectLocationPage(
                  customerName: customer.customerBoard.toString(),
                  initialPosition: initialPosition,
                ),
              ),
            );

            if (selected != null) {
              locationSyncBloc.add(
                ChangeLocation(
                  customer.customerCode.toString(),
                  lat: selected.latitude,
                  long: selected.longitude,
                ),
              );
            }
          }
        },
        icon: const Icon(Icons.location_on_outlined, size: 28),
        color: SolidColors.primaryColor,
      ),
      const SizedBox(width: 8),
    ],
  );
}
