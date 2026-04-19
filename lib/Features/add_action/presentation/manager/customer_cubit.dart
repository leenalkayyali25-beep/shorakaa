import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/location_service.dart';
import '../../data/repo/customer_repo.dart';
import 'customer_state.dart';

class AddCustomerCubit extends Cubit<AddCustomerState> {
  final AddCustomerRepository repository;

  double? lat;
  double? lng;


  Future<void> fetchCurrentLocation() async {
    try {
      final position = await LocationService.getCurrentLocation();
      lat = position.latitude;
      lng = position.longitude;
    } catch (e) {
      emit(AddCustomerFailure(error: e.toString()));
    }
  }


  AddCustomerCubit(this.repository) : super(AddCustomerInitial());

  Future<void> addCustomer({
    required String name,
    required String address,
    required String mobile,
    required String phone,
    required int sellerId,
    required int stand,
    required double lat,
    required double lng,
    required List<int> days,
    String? buyerName,
    String? taxNo,
    String? commercialNo,
    String? fullAddress,
  }) async {
    try {
      emit(AddCustomerLoading());
      final result = await repository.addCustomer(
        name: name,
        address: address,
        mobile: mobile,
        phone: phone,
        sellerId: sellerId,
        stand: stand,
        lat: lat,
        lng: lng,
        days: days,
        buyerName: buyerName,
        taxNo: taxNo,
        commercialNo: commercialNo,
        fullAddress: fullAddress,
      );
      emit(AddCustomerSuccess(message: result.msg));
    } catch (e) {
      emit(AddCustomerFailure(error: e.toString()));
    }
  }
}
