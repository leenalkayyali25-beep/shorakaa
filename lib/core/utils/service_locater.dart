// lib/core/utils/service_locator.dart
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:sales_rep2/Features/Order/data/repos/repos/order_repo.dart';
import 'package:sales_rep2/Features/Order/data/repos/repos/order_repo_impl.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_cubit.dart';


import '../../Features/Order/data/repos/barnds_repo_impl.dart';
import '../../Features/Order/data/repos/brands_repo.dart';
import '../../Features/Order/presentation/manager/brands_cubit.dart';

import '../../Features/add_action/data/repo/customer_repo.dart';
import '../../Features/add_action/data/repo/customer_repo_impl.dart';
import '../../Features/add_action/presentation/manager/customer_cubit.dart';

import '../../Features/add_action/data/repo/visit_customer_repo.dart';
import '../../Features/add_action/data/repo/visit_customer_repo_impl.dart';
import '../../Features/add_action/presentation/manager/visit_customer_cubit.dart';


import '../../Features/authintication/data/repos/auth_repo_impl.dart';
import '../../Features/categories/data/repos/categories_repo.dart';
import '../../Features/categories/data/repos/categories_repo_impl.dart';
import '../../Features/categories/presentation/manager/categories_cubit.dart';
import '../../Features/home/data/repos/repos_company/company_repo.dart';
import '../../Features/home/data/repos/repos_company/company_repo_impl.dart';
import '../../Features/home/presentation/manager/company_cubit.dart';

import '../../Features/products/data/repos/products_repo.dart';
import '../../Features/products/data/repos/products_repo_impl.dart';
import '../../Features/products/presentation/manager/product_cubit.dart';



import 'api_service.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  final dio = Dio();
  getIt.registerSingleton<Dio>(dio);

  // ApiService
  getIt.registerSingleton<ApiService>(ApiService(dio));

  // Auth
  getIt.registerSingleton<LoginRepoImpl>(
      LoginRepoImpl(getIt.get<ApiService>()));

  // Brands
  getIt.registerSingleton<BrandsRepository>(
      BrandsRepositoryImpl(getIt.get<ApiService>()));
  getIt.registerFactory<BrandsCubit>(() =>
      BrandsCubit(getIt.get<BrandsRepository>()));

  // Categories
  getIt.registerSingleton<CategoriesRepository>(
      CategoriesRepositoryImpl(getIt.get<ApiService>()));
  getIt.registerFactory<CategoriesCubit>(() =>
      CategoriesCubit(getIt.get<CategoriesRepository>()));

  // Products
  getIt.registerSingleton<ProductsRepo>(ProductsRepoImpl(getIt.get<Dio>()));
  getIt.registerFactory<ProductsCubit>(() =>
      ProductsCubit(getIt.get<ProductsRepo>()));


  // Customer
  getIt.registerSingleton<AddCustomerRepository>(
      AddCustomerRepositoryImpl(getIt.get<Dio>()));
  getIt.registerFactory<AddCustomerCubit>(() =>
      AddCustomerCubit(getIt.get<AddCustomerRepository>()));

// Visit Customer
  getIt.registerSingleton<VisitCustomerRepository>(
      VisitCustomerRepositoryImpl(getIt.get<Dio>()));
  getIt.registerFactory<VisitCustomerCubit>(() =>
      VisitCustomerCubit(repository: getIt.get<VisitCustomerRepository>()));



  // Home Company (الشركات)
  getIt.registerSingleton<HomeCompanyRepository>(
    HomeCompanyRepositoryImpl(getIt.get<Dio>()),
  );
  getIt.registerFactory<HomeCompanyCubit>(
        () => HomeCompanyCubit(repository: getIt.get<HomeCompanyRepository>()),
  );

  getIt.registerSingleton<VisitRepository>(
      VisitRepositoryImpl(getIt.get<Dio>()));

  getIt.registerFactory<VisitCubit>(() =>
      VisitCubit(getIt.get<VisitRepository>()));


}


