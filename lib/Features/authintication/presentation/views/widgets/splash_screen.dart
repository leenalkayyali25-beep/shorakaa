import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sales_rep2/Features/authintication/presentation/views/widgets/login_body_view.dart';
import 'package:sales_rep2/Features/home/presentation/views/home_page.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../home/presentation/manager/company_cubit.dart';

class SplashScreenView extends StatefulWidget {
  const SplashScreenView({Key? key}) : super(key: key);

  @override
  State<SplashScreenView> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreenView> {

  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // 🔹 تقليل وقت الانتظار ليكون الدخول سريعاً جداً
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;

    final sellerId = CacheHelper.getData('seller_id');

    if (sellerId != null) {
      // نبدأ المزامنة وننتقل فوراً
      context.read<HomeCompanyCubit>().syncAllDataFirstTime();
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginBodyView()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: kContainerColor,
      body: Center(
        child: Image.asset(
          'assets/icons/logo.png',
          width: size.width * 0.4,
          height: size.height * 0.25,
        ),
      ),
    );
  }
}
