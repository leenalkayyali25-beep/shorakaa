import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../../data/models/brand_model.dart';
import '../../data/repos/brands_repo.dart';
import 'brands_state.dart';

class BrandsCubit extends Cubit<BrandsState> {
  final BrandsRepository repository;

  BrandsCubit(this.repository) : super(BrandsInitial());

  void fetchBrands() async {
    final Box<Brand> brandBox = Hive.box<Brand>('brandsBox');

    // 1. عرض الكاش فوراً
    if (brandBox.isNotEmpty) {
      emit(BrandsLoaded(brandBox.values.toList()));
    } else {
      emit(BrandsLoading());
    }

    try {
      // 2. التحديث من السيرفر في الخلفية
      final brands = await repository.getBrands();
      emit(BrandsLoaded(brands));
    } catch (e) {
      if (brandBox.isEmpty) {
        emit(BrandsError(e.toString()));
      }
    }
  }
}
