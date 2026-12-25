import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:ocean_sys/constans/my_color.dart';
import 'package:ocean_sys/constans/text_style.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_bloc.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_event.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_state.dart';

/// صفحه‌ای که کاربر پیش از ثبت، موقعیتی که قرار است ارسال شود را روی نقشه
/// می‌بیند، می‌تواند آن را دستی اصلاح کند و در نهایت تایید کند.
///
/// خروجی صفحه یک [LatLng] تاییدشده است یا `null` در صورت انصراف.
class SelectLocationPage extends StatefulWidget {
  final String customerName;
  final LatLng initialPosition;

  const SelectLocationPage({
    super.key,
    required this.customerName,
    required this.initialPosition,
  });

  @override
  State<SelectLocationPage> createState() => _SelectLocationPageState();
}

/// نقطهٔ انتخابی، موقعیت گوشی و جابه‌جایی دستی نقشه را مستقل از هم مدیریت می‌کند.
class _SelectLocationPageState extends State<SelectLocationPage> {
  final MapController _mapController = MapController();

  /// نقطه‌ی وسط نقشه (همان موقعیتی که ثبت می‌شود)
  late final ValueNotifier<LatLng> _selected;

  /// موقعیت فعلی گوشی (برای نمایش نقطه مرجع و دکمه «موقعیت من»)
  LatLng? _gpsPosition;

  /// اگر کاربر خودش نقشه را جابه‌جا یا لمس کند، دیگر موقعیت GPS جای پین را عوض نمی‌کند
  bool _userMoved = false;

  @override
  void initState() {
    super.initState();
    _selected = ValueNotifier<LatLng>(widget.initialPosition);

    // گرفتن موقعیت دقیق فعلی گوشی بعد از آماده شدن نقشه
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<LocationSyncBloc>();

      // اگر از قبل موقعیت معتبری در استیت هست، همان را نشان بده
      final current = bloc.state;
      if (current.lat != 0.0 && current.long != 0.0) {
        final gps = LatLng(current.lat, current.long);
        setState(() => _gpsPosition = gps);
        if (!_userMoved) {
          _selected.value = gps;
          _goTo(gps);
        }
      }

      // و در هر صورت یک موقعیت تازه هم درخواست کن
      bloc.add(RequestCurrentLocation());
    });
  }

  @override
  void dispose() {
    _selected.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _goTo(LatLng point) {
    _mapController.move(point, _mapController.camera.zoom);
  }

  /// رفتن به موقعیتی که GPS گوشی اعلام کرده است
  void _goToGps() {
    final gps = _gpsPosition;
    if (gps == null) return;
    _userMoved = false;
    _selected.value = gps;
    _goTo(gps);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: SolidColors.appBorColor,
        title: Text('تایید موقعیت مکانی', style: MyTextStyle.appBarStyle),
      ),
      body: BlocListener<LocationSyncBloc, LocationSyncState>(
        listenWhen: (previous, current) =>
            current.lat != previous.lat || current.long != previous.long,
        listener: (context, state) {
          if (state.lat == 0.0 || state.long == 0.0) return;
          final gps = LatLng(state.lat, state.long);
          setState(() => _gpsPosition = gps);

          // تا وقتی کاربر دستی چیزی را جابه‌جا نکرده، پین را روی موقعیت گوشی می‌بریم
          if (_userMoved) return;
          _selected.value = gps;
          _goTo(gps);
        },
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _selected.value,
                initialZoom: 17.0,
                onTap: (tapPosition, point) {
                  _userMoved = true;
                  _selected.value = point;
                  _mapController.move(point, _mapController.camera.zoom);
                },
                onPositionChanged: (camera, hasGesture) {
                  if (hasGesture) _userMoved = true;
                  _selected.value = camera.center;
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://mt1.google.com/vt/lyrs=r&x={x}&y={y}&z={z}',
                  userAgentPackageName: 'com.yourcompany.ocean_sys',
                  tileProvider: NetworkTileProvider(),
                ),
                // نقطه‌ای که GPS گوشی می‌گوید (با لمس، پین روی آن می‌رود)
                if (_gpsPosition != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _gpsPosition!,
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _goToGps,
                          child: Center(
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: SolidColors.accentColor,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            // پین ثابت در مرکز صفحه؛ نقطه‌ی وسط نقشه همان موقعیتی است که ثبت می‌شود
            IgnorePointer(
              child: Center(
                child: Transform.translate(
                  offset: const Offset(0, -26),
                  child: Icon(
                    Icons.location_on,
                    size: 52,
                    color: SolidColors.primaryColor,
                    shadows: const [
                      Shadow(
                        color: Colors.black38,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // راهنمای بالای صفحه
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: SolidColors.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'نقطه‌ی وسط نقشه محل ثبت موقعیت است. '
                        'در صورت نبود دقت، نقشه را جابه‌جا کنید یا نقطه مورد نظر را لمس کنید.',
                        style: MyTextStyle.textBlak12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // دکمه بازگشت به موقعیت GPS
            if (_gpsPosition != null)
              Positioned(
                right: 12,
                bottom: 160,
                child: FloatingActionButton.small(
                  heroTag: 'myLocation',
                  backgroundColor: Colors.white,
                  tooltip: 'موقعیت من',
                  onPressed: _goToGps,
                  child: Icon(
                    Icons.my_location,
                    color: SolidColors.primaryColor,
                  ),
                ),
              ),

            // کارت پایین: مختصات + دکمه‌ها
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.customerName,
                      style: MyTextStyle.headlineMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ValueListenableBuilder<LatLng>(
                            valueListenable: _selected,
                            builder: (context, value, child) {
                              return Text(
                                '${value.latitude.toStringAsFixed(6)}, '
                                '${value.longitude.toStringAsFixed(6)}',
                                style: MyTextStyle.textBlak12,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(color: Colors.grey[300]!),
                            ),
                            child: Text(
                              'انصراف',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                Navigator.pop(context, _selected.value),
                            icon: const Icon(Icons.check, size: 20),
                            label: const Text('تایید و ثبت'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              backgroundColor: SolidColors.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
