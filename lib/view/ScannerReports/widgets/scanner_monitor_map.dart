import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import 'package:ocean_sys/config/scanner_report_config.dart';
import 'package:ocean_sys/model/ScannerReports/scanner_monitor_model.dart';

/// نقاط پایش را روی نقشه نشان می‌دهد و انتخاب هر نشانگر را به صفحه خبر می‌دهد.
class ScannerMonitorMap extends StatefulWidget {
  final List<ScannerMonitorPoint> points;
  final ValueChanged<ScannerMonitorPoint> onPointTap;

  const ScannerMonitorMap({
    super.key,
    required this.points,
    required this.onPointTap,
  });

  @override
  State<ScannerMonitorMap> createState() => _ScannerMonitorMapState();
}

/// کنترل نقشه، محدودهٔ نمایش نقاط و آماده‌بودن نقشه برای جابه‌جایی را مدیریت می‌کند.
class _ScannerMonitorMapState extends State<ScannerMonitorMap> {
  final _map = MapController();
  bool _ready = false;
  static const _tileUrl = ScannerReportConfig.tileUrl;
  static const _attribution = ScannerReportConfig.tileAttribution;
  static final _showTiles =
      _tileUrl.startsWith('https://') && _attribution.trim().isNotEmpty;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  LatLng _position(ScannerMonitorPoint point) => LatLng(
    point.latitude.clamp(-85.05112878, 85.05112878).toDouble(),
    point.longitude,
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final points = widget.points;
    if (points.isEmpty) return const SizedBox.shrink();
    final positions = points.map(_position).toList(growable: false);
    final fit = positions.every((point) => point == positions.first)
        ? null
        : CameraFit.coordinates(
            coordinates: positions,
            padding: const EdgeInsets.fromLTRB(28, 56, 28, 38),
            maxZoom: 17,
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 300,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: positions.first,
                initialZoom: 16,
                initialCameraFit: fit,
                maxZoom: 19,
                onMapReady: () {
                  if (mounted) setState(() => _ready = true);
                },
                backgroundColor: colors.surfaceContainerHigh,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                if (_showTiles)
                  TileLayer(
                    urlTemplate: _tileUrl,
                    userAgentPackageName: 'marina360',
                  ),
                MarkerLayer(
                  markers: [
                    for (final point in points.reversed)
                      Marker(
                        point: _position(point),
                        width: 48,
                        height: 48,
                        alignment: Alignment.topCenter,
                        child: IconButton(
                          tooltip: point.title,
                          color: colors.error,
                          icon: const Icon(
                            Icons.location_on,
                            size: 32,
                            shadows: [
                              Shadow(color: Colors.white, blurRadius: 4),
                            ],
                          ),
                          onPressed: () => widget.onPointTap(point),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: IconButton.filledTonal(
                tooltip: 'نمایش همهٔ نقاط بارگیری‌شده',
                onPressed: !_ready
                    ? null
                    : () {
                        if (fit == null) {
                          _map.move(positions.first, 16);
                        } else {
                          _map.fitCamera(fit);
                        }
                      },
                icon: const Icon(Icons.fit_screen_outlined),
              ),
            ),
            PositionedDirectional(
              bottom: 6,
              start: 8,
              end: 8,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: Text(
                      _showTiles ? _attribution : 'نقاط بدون نقشهٔ زمینه',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
