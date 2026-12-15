import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:sales_rep2/Features/Order/data/models/brand_model.dart';
import 'package:sales_rep2/Features/Order/data/models/create_order_model.dart';
import 'package:sales_rep2/Features/Order/data/models/sent_order_model.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/brands_cubit.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_cubit.dart';
import 'package:sales_rep2/Features/add_action/data/models/visit_customer.dart';
import 'package:sales_rep2/Features/categories/data/models/category_model.dart';
import 'package:sales_rep2/Features/home/data/models/filter_company_model.dart';
import 'package:sales_rep2/Features/products/data/models/feature_item_model.dart';
import 'package:sales_rep2/Features/products/data/models/product_features_model.dart';
import 'package:sales_rep2/Features/products/data/models/products_model.dart';

import 'package:sales_rep2/Features/add_action/presentation/manager/customer_cubit.dart';
import 'package:sales_rep2/Features/add_action/presentation/manager/visit_customer_cubit.dart';

import 'package:sales_rep2/Features/authintication/presentation/views/widgets/splash_screen.dart';
import 'package:sales_rep2/Features/home/presentation/manager/company_cubit.dart';

import 'package:sales_rep2/core/constants/theme.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import 'package:sales_rep2/core/utils/navigation_service.dart';
import 'package:sales_rep2/core/utils/service_locater.dart';
import 'package:sales_rep2/core/services/notification_service.dart';
import 'package:sales_rep2/core/services/local_notification_service.dart';

// 🔹 إضافة معالج الإشعارات في الخلفية
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await CacheHelper.init();

  await Hive.initFlutter();
  Hive.registerAdapter(BrandAdapter());
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(FeatureItemAdapter());
  Hive.registerAdapter(ProductFeatureAdapter());
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(VisitCustomerAdapter());
  Hive.registerAdapter(ProductOrderModelAdapter());
  Hive.registerAdapter(OrderModelAdapter());
  Hive.registerAdapter(CompanyVisitAdapter()); // 🔹 تسجيل محول زيارات الشركات

  Hive.registerAdapter(SentOrderResponseAdapter());
  Hive.registerAdapter(SentOrderModelAdapter());
  Hive.registerAdapter(SentProductModelAdapter());
  Hive.registerAdapter(SentPivotModelAdapter());
  Hive.registerAdapter(SentCustomerModelAdapter());

  await Hive.openBox<Product>('productsBox');
  await Hive.openBox<Brand>('brandsBox');
  await Hive.openBox<Category>('categoriesBox');
  await Hive.openBox<VisitCustomer>('customersBox');
  await Hive.openBox<OrderModel>('pendingOrdersBox');
  await Hive.openBox<CompanyVisit>('visitsBox'); // 🔹 فتح صندوق زيارات الشركات

  await Hive.openBox<SentOrderModel>('sentOrdersCacheBox');
  await Hive.openBox<String>('areasBox'); // 🔹 فتح صندوق المناطق

  await Firebase.initializeApp();
  
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await NotificationService.init();
  await LocalNotificationService.init();

  setupServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<VisitCustomerCubit>()),
        BlocProvider(create: (_) => getIt<AddCustomerCubit>()),
        BlocProvider(create: (_) => getIt<HomeCompanyCubit>()),
        BlocProvider(create: (_) => getIt<VisitCubit>()),
        BlocProvider(create: (_) => getIt<BrandsCubit>()),
      ],
      child: MaterialApp(
        navigatorKey: NavigationService.navigatorKey,
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar', 'EG'),
        supportedLocales: const [
          Locale('ar', 'EG'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          fontFamily: AppTheme.fontFamily,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const SplashScreenView(),
      ),
    );
  }
}
