import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_info/customer_info_state.dart';
import 'package:ocean_sys/view/RouteScanner/CustomerPages/bloc/customer_info/customer_info_event.dart';
import 'package:ocean_sys/data/repository/customer_info_repository.dart';
import 'package:ocean_sys/model/RouteScannerModel/customer_info_model.dart';

/// فهرست مشتریان اسکنر را بارگیری می‌کند و دادهٔ نشانگرهای نقشه را آماده می‌کند.
class CustomerInfoBloc extends Bloc<CustomerInfoEvent, CustomerInfoState> {
  final CustomerInfoRepository repository;

  CustomerInfoBloc(this.repository) : super(CustomerInfoInitial()) {
    on<CustomerInfoFetchData>(_onFetchData);
  }

  /// فهرست مشتریان را از مخزن می‌گیرد و نتیجهٔ بارگیری را به صفحه اعلام می‌کند.
  Future<void> _onFetchData(
    CustomerInfoFetchData event,
    Emitter<CustomerInfoState> emit,
  ) async {
    emit(CustomerInfoLoading());
    try {
      final customers = await repository.getCustomerInfo();
      emit(CustomerInfoLoaded(customers));
    } catch (e) {
      emit(CustomerInfoError("خطا در ارتباط با سرور: $e"));
    }
  }

  /// از مشتریان دارای نشانی و مختصات قابل‌خواندن، فهرست نقاط نقشه را می‌سازد.
  List<Map<String, dynamic>> getPoints(List<CustomerInfoModel> customers) {
    List<Map<String, dynamic>> customerPoints = [];
    for (var i = 0; i < customers.length; i++) {
      final customer = customers[i];
      if (customer.latitude != null &&
          customer.longitude != null &&
          customer.address != null) {
        final lat = double.tryParse(customer.latitude.toString());
        final lng = double.tryParse(customer.longitude.toString());

        // هر دو مختصات باید به عدد تبدیل شوند و هیچ‌کدام صفر نباشند.
        if (lat != null && lng != null && lat != 0.0 && lng != 0.0) {
          customerPoints.add({
            'index': i,
            'name': customer.customerBoard,
            'isvusit': customer.visited,
            'location': LatLng(lat, lng),
          });
        }
      }
    }
    return customerPoints;
  }
}
