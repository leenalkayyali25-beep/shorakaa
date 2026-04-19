// // lib/Features/home/views/widgets/HomeAppBar.dart
// import 'package:flutter/material.dart';
// import 'package:sales_rep2/core/constants/colors.dart';
// import 'package:sales_rep2/core/constants/theme.dart';
// import 'package:sales_rep2/core/utils/cache_helper.dart';
// import 'package:sales_rep2/Features/authintication/presentation/views/widgets/login_body_view.dart';
//
// class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final GlobalKey<ScaffoldState> scaffoldKey;
//   final String title;
//
//   const HomeAppBar({
//     super.key,
//     required this.scaffoldKey,
//     required this.title,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       automaticallyImplyLeading: false,
//       backgroundColor: Colors.white,
//       elevation: 0,
//       centerTitle: true,
//       title: Text(
//         title,
//         style: AppTheme.body.copyWith(
//           color: Colors.black,
//           fontSize: 16,
//         ),
//       ),
//       actions: [
//         IconButton(
//           icon: const Icon(
//             Icons.menu,
//             size: 28,
//             color: Colors.black,
//           ),
//           onPressed: () {
//             scaffoldKey.currentState?.openEndDrawer();
//           },
//         ),
//       ],
//     );
//   }
//
//   @override
//   Size get preferredSize => const Size.fromHeight(60);
// }
//
//
//
// class HomeScreen extends StatelessWidget {
//   HomeScreen({super.key});
//
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//
//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         key: _scaffoldKey,
//         backgroundColor: Colors.white,
//
//         endDrawer: Drawer(
//           child: Directionality(
//             textDirection: TextDirection.rtl,
//             child: ListView(
//               padding: EdgeInsets.zero,
//               children: [
//                 Container(
//                   height: 100, // ارتفاع أصغر من الافتراضي
//                   decoration: const BoxDecoration(
//                     color: kSecondaryColor,
//                     borderRadius: BorderRadius.only(
//                       bottomLeft: Radius.circular(30),
//                       bottomRight: Radius.circular(30),
//                     ),
//                   ),
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   child: Align(
//                     alignment: const Alignment(0, 0.5),
//                     child: Text(
//                       'القائمة',
//                       style: AppTheme.title.copyWith(
//                           color: Colors.black,
//                           fontSize: 18
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 ListTile(
//                   leading: const Icon(Icons.logout,size: 22,),
//                   title:  Text(
//                       'تسجيل خروج',
//                       style: AppTheme.body.copyWith(
//                           fontSize: 18
//                       )
//                   ),
//                   onTap: () async {
//                     Navigator.pop(context);
//                     await CacheHelper.removeData('seller_id');
//                     await CacheHelper.removeData('username');
//                     await CacheHelper.removeData('password');
//                     Navigator.pushAndRemoveUntil(
//                       context,
//                       MaterialPageRoute(builder: (_) => const LoginBodyView()),
//                           (route) => false,
//                     );
//                   },
//                 ),
//                 ListTile(
//                   leading: const Icon(Icons.refresh,size: 24,),
//                   title:  Text(
//                     'تحديث بيانات',
//                     style: AppTheme.body.copyWith(
//                         fontSize: 18
//                     ),
//                   ),
//                   onTap: () {
//                     Navigator.pop(context);
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('تم تحديث البيانات')),
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ),
//
//         body: SafeArea(
//           child: Column(
//             children: [
//
//               HomeAppBar(
//                 scaffoldKey: _scaffoldKey,
//                 title: "الرئيسية",
//               ),
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
// lib/Features/home/views/widgets/HomeAppBar.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // [تعديل] استيراد Bloc
import 'package:sales_rep2/Features/home/presentation/manager/company_cubit.dart'; // [تعديل] استيراد Cubit
import 'package:sales_rep2/Features/home/presentation/manager/company_state.dart'; // [تعديل] استيراد الحالات
import 'package:sales_rep2/core/constants/colors.dart';
import 'package:sales_rep2/core/constants/theme.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import 'package:sales_rep2/Features/authintication/presentation/views/widgets/login_body_view.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final String title;

  const HomeAppBar({
    super.key,
    required this.scaffoldKey,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: Text(
        title,
        style: AppTheme.body.copyWith(
          color: Colors.black,
          fontSize: 16,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.menu,
            size: 28,
            color: Colors.black,
          ),
          onPressed: () {
            scaffoldKey.currentState?.openEndDrawer();
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      //  إضافة BlocListener لمراقبة حالة التحديث وإظهار تنبيهات للمستخدم
      child: BlocListener<HomeCompanyCubit, HomeCompanyState>(
        listener: (context, state) {
          if (state is HomeCompanyLoading) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('جاري تحديث البيانات من السيرفر...')),
            );
          } else if (state is HomeCompanyLoaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم تحديث البيانات بنجاح'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is HomeCompanyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          endDrawer: Drawer(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Container(
                    height: 100,
                    decoration: const BoxDecoration(
                      color: kSecondaryColor,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Align(
                      alignment: const Alignment(0, 0.5),
                      child: Text(
                        'القائمة',
                        style: AppTheme.title.copyWith(
                            color: Colors.black, fontSize: 18),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, size: 22),
                    title: Text('تسجيل خروج',
                        style: AppTheme.body.copyWith(fontSize: 18)),
                    onTap: () async {
                      Navigator.pop(context);
                      await CacheHelper.removeData('seller_id');
                      await CacheHelper.removeData('username');
                      await CacheHelper.removeData('password');
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginBodyView()),
                            (route) => false,
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.refresh, size: 24),
                    title: Text(
                      'تحديث بيانات',
                      style: AppTheme.body.copyWith(fontSize: 18),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      context.read<HomeCompanyCubit>().refreshData();
                    },
                  ),
                ],
              ),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                HomeAppBar(
                  scaffoldKey: _scaffoldKey,
                  title: "الرئيسية",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}