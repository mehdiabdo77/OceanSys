import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_event.dart';
import 'package:ocean_sys/view/RouteScanner/map/bloc/location_sync/location_sync_state.dart';
import 'package:ocean_sys/data/repository/location_repository.dart';
import 'package:ocean_sys/model/point_model.dart';

/// خواندن GPS، به‌روزرسانی نقشه و ارسال موقعیت کاربر یا اصلاح مختصات مشتری را هماهنگ می‌کند.
class LocationSyncBloc extends Bloc<LocationSyncEvent, LocationSyncState> {
  final LocationRepository repository;

  Timer? _syncTimer;
  StreamSubscription<Position>? _positionSub;

  LocationSyncBloc(this.repository) : super(LocationSyncState()) {
    on<StartLocationSync>(_onStartLocationSync);
    on<StartFastUpdates>(_onStartFastUpdates);
    on<StopFastUpdates>(_onStopFastUpdates);
    on<ChangeLocation>(_onChangeLocation);
    on<RequestCurrentLocation>(_onRequestCurrentLocation);
    on<SendUserLocation>(_onSendUserLocation);
  }

  /// زمان‌بندی قبلی را لغو می‌کند و در صورت فعال بودن، هر ده دقیقه رویداد ارسال می‌سازد.
  Future<void> _onStartLocationSync(
    StartLocationSync event,
    Emitter<LocationSyncState> emit,
  ) async {
    _syncTimer?.cancel();
    if (!event.enabled) {
      print("Location sync disabled");
      return;
    }

    _syncTimer = Timer.periodic(const Duration(minutes: 10), (_) {
      if (!isClosed) add(SendUserLocation());
    });
  }

  /// پس از گرفتن مجوز، موقعیت‌های پیاپی را برای به‌روزرسانی وضعیت نقشه می‌خواند.
  Future<void> _onStartFastUpdates(
    StartFastUpdates event,
    Emitter<LocationSyncState> emit,
  ) async {
    if (_positionSub != null) return;

    if (!await _ensurePermission()) return;

    LocationSettings settings = const LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 0,
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      settings = AndroidSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: event.distanceFilter,
        intervalDuration: event.androidInterval,
        forceLocationManager: false,
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      settings = AppleSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
        pauseLocationUpdatesAutomatically: true,
      );
    }

    final stream = Geolocator.getPositionStream(locationSettings: settings)
        .handleError((error) {
          print('Location stream error: $error');
        });

    // اشتراک را نگه می‌داریم تا بعداً بتوانیم آن را لغو کنیم.
    _positionSub = stream.listen(null);

    // هر مختصات دریافتی را به وضعیت تازه‌ای برای نقشه تبدیل می‌کنیم.
    await emit.forEach<Position>(
      stream,
      onData: (pos) => state.copyWith(lat: pos.latitude, long: pos.longitude),
    );
  }

  /// اشتراک ذخیره‌شدهٔ به‌روزرسانی سریع موقعیت را لغو می‌کند.
  void _onStopFastUpdates(
    StopFastUpdates event,
    Emitter<LocationSyncState> emit,
  ) {
    _positionSub?.cancel();
    _positionSub = null;
  }

  /// مختصات انتخاب‌شده یا GPS را به‌عنوان اصلاح موقعیت همین مشتری می‌فرستد.
  Future<void> _onChangeLocation(
    ChangeLocation event,
    Emitter<LocationSyncState> emit,
  ) async {
    var lat = event.lat;
    var long = event.long;

    // اگر مختصات دستی داده نشده باشد، موقعیت فعلی گوشی خوانده می‌شود
    if (lat == null || long == null || (lat == 0.0 && long == 0.0)) {
      final position = await _getCurrentPosition();
      if (position == null) return;
      lat = position.latitude;
      long = position.longitude;
    }

    if (emit.isDone) return;
    emit(state.copyWith(lat: lat, long: long));
    await repository.sendUserLocation(
      LatAndlongModel.correction(
        customerCode: event.customerCode,
        lat: lat,
        long: long,
      ),
    );
  }

  /// خواندن یک‌بارهٔ موقعیت برای نقشه را بدون درخواست به API آغاز می‌کند.
  Future<void> _onRequestCurrentLocation(
    RequestCurrentLocation event,
    Emitter<LocationSyncState> emit,
  ) async {
    await _updateCurrentLocation(emit);
  }

  /// موقعیت فعلی گوشی را می‌خواند و به‌عنوان نقطهٔ رهگیری کاربر می‌فرستد.
  Future<void> _onSendUserLocation(
    SendUserLocation event,
    Emitter<LocationSyncState> emit,
  ) async {
    final position = await _getCurrentPosition();
    if (position == null || emit.isDone) return;
    emit(state.copyWith(lat: position.latitude, long: position.longitude));
    await repository.sendUserLocation(
      LatAndlongModel.tracking(lat: position.latitude, long: position.longitude),
    );
  }

  /// اگر GPS مختصات برگرداند، آن را فقط در وضعیت محلی قرار می‌دهد.
  Future<void> _updateCurrentLocation(Emitter<LocationSyncState> emit) async {
    final position = await _getCurrentPosition();
    if (position != null) {
      emit(state.copyWith(lat: position.latitude, long: position.longitude));
    }
  }

  /// مجوز فعلی را بررسی می‌کند و اگر رد شده باشد، از سیستم درخواست مجوز می‌کند.
  Future<bool> _ensurePermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// موقعیت فعلی را با مهلت مشخص می‌خواند؛ نبود مجوز یا خطای GPS را با مقدار تهی برمی‌گرداند.
  Future<Position?> _getCurrentPosition() async {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 5,
      timeLimit: Duration(seconds: 20),
    );

    try {
      if (!await _ensurePermission()) return null;
      return await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
    } catch (_) {
      return null;
    }
  }

  /// فاصلهٔ موقعیت فعلی ثبت‌شده در بلوک تا مختصات مقصد را به کیلومتر نمایش می‌دهد.
  String getDistanceInKm(dynamic endLat, dynamic endLng) {
    if (endLat == " " || endLng == " ") {
      return "فاقد لت و لانگ";
    }

    final distance =
        Geolocator.distanceBetween(endLat, endLng, state.lat, state.long) /
        1000;
    return " KM ${distance.toStringAsFixed(3)}";
  }

  /// هنگام بستن بلوک، زمان‌بند و اشتراک ذخیره‌شدهٔ موقعیت را لغو می‌کند.
  @override
  Future<void> close() {
    _syncTimer?.cancel();
    _positionSub?.cancel();
    return super.close();
  }
}
