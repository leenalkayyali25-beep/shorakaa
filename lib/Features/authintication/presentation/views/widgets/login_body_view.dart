// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../../../../core/constants/colors.dart';
// import '../../../../../core/utils/cache_helper.dart';
// import '../../../../../core/utils/service_locater.dart';
// import '../../../../home/presentation/views/home_page.dart';
// import '../../../data/repos/auth_repo_impl.dart';
// import '../../manager/authentication_cubit.dart';
// import '../../manager/authentication_state.dart';
// import 'custom_text_field.dart';
//
// class LoginBodyView extends StatefulWidget {
//   const LoginBodyView({Key? key}) : super(key: key);
//
//   @override
//   State<LoginBodyView> createState() => _LoginBodyViewState();
// }
//
// class _LoginBodyViewState extends State<LoginBodyView> {
//   final TextEditingController usernameController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//
//     return BlocProvider(
//       create: (_) => LoginCubit(getIt<LoginRepoImpl>()),
//       child: BlocListener<LoginCubit, LoginState>(
//         listener: (context, state) async {
//           if (state is LoginLoading) {
//             print('جاري تسجيل الدخول ...');
//           } else if (state is LoginSuccess) {
//             print(' تسجيل الدخول ناجح!');
//
//             final seller = state.data['seller'];
//             final username = seller['username'] ?? '';
//             final sellerId = seller['id']?.toString() ?? '';
//
//             // حفظ البيانات في الكاش
//             await CacheHelper.saveData(key: 'username', value: username);
//             await CacheHelper.saveData(key: 'password', value: passwordController.text.trim());
//             await CacheHelper.saveData(key: 'seller_id', value: sellerId);
//
//             // الانتقال للشاشة الرئيسية
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => const HomePage()),
//             );
//           } else if (state is LoginError) {
//             print('حدث خطأ أثناء تسجيل الدخول: ${state.message}');
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text(state.message)),
//             );
//           }
//         },
//         child: Directionality(
//           textDirection: TextDirection.rtl,
//           child: Scaffold(
//             resizeToAvoidBottomInset: true,
//             body: SingleChildScrollView(
//               child: Padding(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: size.width * 0.08,
//                   vertical: size.height * 0.05,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     // شعار
//                     Center(
//                       child: Image.asset(
//                         'assets/icons/logo.png',
//                         width: size.width * 0.5,
//                         height: size.height * 0.30,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'تسجيل دخول',
//                       style: TextStyle(
//                         fontWeight: FontWeight.w700,
//                         fontSize: 24,
//                         fontFamily: 'Almarai',
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 6),
//                     const Text(
//                       'يرجى إدخال بيانات تسجيل الدخول',
//                       style: TextStyle(
//                         fontWeight: FontWeight.w700,
//                         fontSize: 16,
//                         fontFamily: 'Almarai',
//                         color: Color(0xFF7C7C7C),
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     SizedBox(height: size.height * 0.03),
//                     // اسم المستخدم
//                     const Text(
//                       'اسم المستخدم',
//                       style: TextStyle(
//                         fontFamily: 'Almarai',
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     CustomTextField(
//                       controller: usernameController,
//                       hint: 'اسم المستخدم',
//                     ),
//                     SizedBox(height: size.height * 0.02),
//                     // كلمة المرور
//                     const Text(
//                       'كلمة المرور',
//                       style: TextStyle(
//                         fontFamily: 'Almarai',
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     CustomTextField(
//                       controller: passwordController,
//                       hint: 'كلمة المرور',
//                       isPassword: true,
//                     ),
//                     SizedBox(height: size.height * 0.15),
//                     // زر تسجيل الدخول
//                     SizedBox(
//                       height: 48,
//                       child: BlocBuilder<LoginCubit, LoginState>(
//                         builder: (context, state) {
//                           bool isLoading = state is LoginLoading;
//                           return ElevatedButton(
//                             onPressed: isLoading
//                                 ? null
//                                 : () {
//                               final username = usernameController.text.trim();
//                               final password = passwordController.text.trim();
//
//                               if (username.isEmpty || password.isEmpty) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                       content: Text('يرجى إدخال اسم المستخدم وكلمة المرور')),
//                                 );
//                                 return;
//                               }
//
//                               context.read<LoginCubit>().login(username, password);
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: kPrimaryColor,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                             child: isLoading
//                                 ? const CircularProgressIndicator(
//                               color: Colors.white,
//                               strokeWidth: 2,
//                             )
//                                 : const Text(
//                               'تسجيل دخول',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w400,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/utils/cache_helper.dart';
import '../../../../../core/utils/service_locater.dart';
import '../../../../home/presentation/manager/company_cubit.dart';
import '../../../../home/presentation/views/home_page.dart';
import '../../../data/repos/auth_repo_impl.dart';
import '../../manager/authentication_cubit.dart';
import '../../manager/authentication_state.dart';
import 'custom_text_field.dart';

class LoginBodyView extends StatefulWidget {
  const LoginBodyView({Key? key}) : super(key: key);

  @override
  State<LoginBodyView> createState() => _LoginBodyViewState();
}

class _LoginBodyViewState extends State<LoginBodyView> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return BlocProvider(
      create: (_) => LoginCubit(getIt<LoginRepoImpl>()),
      child: BlocListener<LoginCubit, LoginState>(
        listener: (context, state) async {
          if (state is LoginLoading) {
            print('جاري تسجيل الدخول ...');
          } else if (state is LoginSuccess) {
            print(' تسجيل الدخول ناجح!');

            final seller = state.data['seller'];
            final username = seller['username'] ?? '';
            final sellerId = seller['id']?.toString() ?? '';

            // حفظ البيانات في الكاش
            await CacheHelper.saveData(key: 'username', value: username);
            await CacheHelper.saveData(key: 'password', value: passwordController.text.trim());
            await CacheHelper.saveData(key: 'seller_id', value: sellerId);

            // الانتقال للشاشة الرئيسية
            // Navigator.pushReplacement(
            //   context,
            //   MaterialPageRoute(
            //     builder: (_) => BlocProvider(
            //       create: (_) {
            //         final cubit = getIt<CompanyCubit>();
            //         cubit.fetchCompanies(6); // اليوم الافتراضي "السبت"
            //         return cubit;
            //       },
            //       child: const HomePage(),
            //     ),
            //   ),
            // );
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => HomePage(),
            ));

          } else if (state is LoginError) {
            print('حدث خطأ أثناء تسجيل الدخول: ${state.message}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.08,
                  vertical: size.height * 0.05,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // شعار
                    Center(
                      child: Image.asset(
                        'assets/icons/logo.png',
                        width: size.width * 0.5,
                        height: size.height * 0.30,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'تسجيل دخول',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                        fontFamily: 'Almarai',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'يرجى إدخال بيانات تسجيل الدخول',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        fontFamily: 'Almarai',
                        color: Color(0xFF7C7C7C),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: size.height * 0.03),
                    // اسم المستخدم
                    const Text(
                      'اسم المستخدم',
                      style: TextStyle(
                        fontFamily: 'Almarai',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    CustomTextField(
                      controller: usernameController,
                      hint: 'اسم المستخدم',
                    ),
                    SizedBox(height: size.height * 0.02),
                    // كلمة المرور
                    const Text(
                      'كلمة المرور',
                      style: TextStyle(
                        fontFamily: 'Almarai',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    CustomTextField(
                      controller: passwordController,
                      hint: 'كلمة المرور',
                      isPassword: true,
                    ),
                    SizedBox(height: size.height * 0.15),
                    // زر تسجيل الدخول
                    SizedBox(
                      height: 48,
                      child: BlocBuilder<LoginCubit, LoginState>(
                        builder: (context, state) {
                          bool isLoading = state is LoginLoading;
                          return ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () {
                              final username = usernameController.text.trim();
                              final password = passwordController.text.trim();

                              if (username.isEmpty || password.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('يرجى إدخال اسم المستخدم وكلمة المرور')),
                                );
                                return;
                              }

                              context.read<LoginCubit>().login(username, password);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            )
                                : const Text(
                              'تسجيل دخول',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
