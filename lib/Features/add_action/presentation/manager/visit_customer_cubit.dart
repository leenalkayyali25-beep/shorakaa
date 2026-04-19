import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:sales_rep2/Features/add_action/data/models/visit_customer.dart';
import 'visit_customer_state.dart';
import '../../data/repo/visit_customer_repo.dart';

class VisitCustomerCubit extends Cubit<VisitCustomerState> {
  final VisitCustomerRepository repository;

  static int? _persistedSelectedCustomerId;
  static String? _persistedSelectedCustomerName;
  static String? _persistedSelectedCustomerAddress;
  static String? _persistedSelectedCustomerPhone;
  static String? _persistedSelectedCustomerLat;
  static String? _persistedSelectedCustomerLng;
  static String? _persistedSelectedTaxNo;
  static String? _persistedSelectedCommercialNo;

  int? get selectedCustomerId => _persistedSelectedCustomerId;
  String? get selectedCustomerName => _persistedSelectedCustomerName;
  String? get selectedCustomerAddress => _persistedSelectedCustomerAddress;
  String? get selectedCustomerPhone => _persistedSelectedCustomerPhone;
  String? get selectedCustomerLat => _persistedSelectedCustomerLat;
  String? get selectedCustomerLng => _persistedSelectedCustomerLng;
  String? get selectedTaxNo => _persistedSelectedTaxNo;
  String? get selectedCommercialNo => _persistedSelectedCommercialNo;

  VisitCustomerCubit({required this.repository}) : super(VisitCustomerInitial());

  // 🔹 دالة لتصفير الاختيار الحالي
  void clearSelection() {
    _persistedSelectedCustomerId = null;
    _persistedSelectedCustomerName = null;
    _persistedSelectedCustomerAddress = null;
    _persistedSelectedCustomerPhone = null;
    _persistedSelectedCustomerLat = null;
    _persistedSelectedCustomerLng = null;
    _persistedSelectedTaxNo = null;
    _persistedSelectedCommercialNo = null;

    if (state is VisitCustomerLoaded) {
      final currentCustomers = (state as VisitCustomerLoaded).customers;
      emit(VisitCustomerLoaded(currentCustomers, selectedId: null));
    }
  }

  Future<void> fetchVisitCustomers() async {
    final Box<VisitCustomer> customerBox = Hive.box<VisitCustomer>('customersBox');

    if (customerBox.isNotEmpty) {
      final List<VisitCustomer> cachedCustomers = customerBox.values.toList();
      emit(VisitCustomerLoaded(cachedCustomers, selectedId: _persistedSelectedCustomerId));
    } else {
      emit(VisitCustomerLoading());
    }

    try {
      final customers = await repository.fetchVisitCustomers();
      emit(VisitCustomerLoaded(customers, selectedId: _persistedSelectedCustomerId));
    } catch (e) {
      if (customerBox.isEmpty) {
        emit(VisitCustomerError(e.toString()));
      }
    }
  }

  void selectCustomer(int customerId, String customerName, String customerAddress, 
      {String? customerPhone, String? lat, String? lng, String? taxNo, String? commercialNo}) {
    _persistedSelectedCustomerId = customerId;
    _persistedSelectedCustomerName = customerName;
    _persistedSelectedCustomerAddress = customerAddress;
    _persistedSelectedCustomerPhone = customerPhone;
    _persistedSelectedCustomerLat = lat;
    _persistedSelectedCustomerLng = lng;
    _persistedSelectedTaxNo = taxNo;
    _persistedSelectedCommercialNo = commercialNo;

    if (state is VisitCustomerLoaded) {
      final currentCustomers = (state as VisitCustomerLoaded).customers;
      emit(VisitCustomerLoaded(
        currentCustomers,
        selectedId: customerId,
      ));
    } else {
      emit(VisitCustomerSelected(customerId, customerName, customerAddress));
    }
  }
}
