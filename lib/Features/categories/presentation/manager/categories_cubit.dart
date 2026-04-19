import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import '../../data/models/category_model.dart';
import '../../data/repos/categories_repo.dart';
import 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepository repo;

  CategoriesCubit(this.repo) : super(CategoriesInitial());

  Future<void> fetchCategories(int brandId) async {
    final Box<Category> categoryBox = Hive.box<Category>('categoriesBox');

    // 1. جلب الكاش وضمان عدم التكرار (Distinct by ID)
    final Map<int, Category> distinctCache = {};
    for (var cat in categoryBox.values) {
      if (cat.brandId == brandId) {
        distinctCache[cat.id] = cat;
      }
    }
    List<Category> cachedCategories = distinctCache.values.toList();

    if (cachedCategories.isNotEmpty) {
      emit(CategoriesLoaded(cachedCategories));
    } else {
      emit(CategoriesLoading());
    }

    try {
      // 2. تحديث البيانات من الإنترنت
      final List<Category> categories = await repo.getCategoriesByBrand(brandId);
      emit(CategoriesLoaded(categories));
    } catch (e) {
      if (cachedCategories.isEmpty) {
        emit(CategoriesError(e.toString()));
      }
    }
  }
}
