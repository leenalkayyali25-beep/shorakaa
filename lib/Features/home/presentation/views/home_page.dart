import 'dart:convert';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sales_rep2/Features/add_action/presentation/manager/visit_customer_cubit.dart';

import 'package:sales_rep2/Features/home/presentation/views/widgets/bottom_nav_bar.dart';
import 'package:sales_rep2/Features/home/presentation/views/widgets/companymappage.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import 'package:sales_rep2/core/function/canceled_dialog.dart';
import '../../../../core/constants/theme.dart';
import '../../../Order/presentation/views/widgets/all_orders.dart';
import '../../../add_action/presentation/views/add_action_page.dart';
import '../../../authintication/presentation/views/widgets/login_body_view.dart';
import '../../../charges_order/presentation/views/order_state.dart';
import '../../data/models/filter_company_model.dart';
import '../manager/company_cubit.dart';
import '../manager/company_state.dart';
import 'widgets/search_company.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/home_tabs.dart';
import 'widgets/company_card.dart';
import '../../../../core/utils/cache_helper.dart';

class HomePage extends StatefulWidget {
  final bool autoShowRefresh; // [جديد] وسيط لفتح الدايولوج تلقائياً

  const HomePage({super.key, this.autoShowRefresh = false});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 2;
  List<CompanyVisit> _allCompanies = [];
  List<CompanyVisit> _filteredCompanies = [];
  late String selectedDay;
  String? selectedArea = 'الكل';
  int selectedTabIndex = 3;
  bool _isLoadingShowing = false;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    selectedDay = _getCurrentDayName();
    context.read<HomeCompanyCubit>().fetchCompanies();

    // [جديد] إذا تم فتح الصفحة من الإشعار، أظهر دايولوج التحديث
    if (widget.autoShowRefresh) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showRefreshConfirmDialog();
      });
    }
  }

  String _getCurrentDayName() {
    final days = {
      DateTime.sunday: 'الأحد',
      DateTime.monday: 'الاثنين',
      DateTime.tuesday: 'الثلاثاء',
      DateTime.wednesday: 'الأربعاء',
      DateTime.thursday: 'الخميس',
      DateTime.friday: 'الجمعة',
      DateTime.saturday: 'السبت',
    };
    return days[DateTime.now().weekday] ?? 'الأحد';
  }

  String _normalizeArabic(String text) {
    if (text.isEmpty) return '';
    return text
        .replaceAll(RegExp(r'[\u064B-\u0652]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ال', '')
        .replaceAll(RegExp(r'\s+'), '')
        .toLowerCase()
        .trim();
  }

  void _searchCompany(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        _applyTabFilter();
      } else {
        final normalizedSearch = _normalizeArabic(value);
        _filteredCompanies = _allCompanies.where((company) {
          return _normalizeArabic(company.name).contains(normalizedSearch);
        }).toList();
      }
    });
  }

  void _onTabTapped(int index) {
    if (index == 0) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersPage()));
      return;
    }
    if (index == 2) {
      setState(() {
        currentIndex = index;
      });
    }
  }

  void _onAddPressed() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPage()));
  }

  void _filterCompaniesByDay(String day, [String? area]) {
    setState(() {
      selectedDay = day;
      if (area != null) selectedArea = area;
      _applyTabFilter();
    });
  }

  void _applyTabFilter() {
    final dayMap = {
      'السبت': 6, 'الأحد': 0, 'الاثنين': 1, 'الثلاثاء': 2, 'الأربعاء': 3, 'الخميس': 4, 'الجمعة': 5,
    };
    final int dayFilter = dayMap[selectedDay] ?? 0;

    List<CompanyVisit> temp = _allCompanies.where((company) => company.day == dayFilter).toList();

    if (selectedArea != null && selectedArea != 'الكل') {
      final normalizedSelectedArea = _normalizeArabic(selectedArea!);
      temp = temp.where((company) {
        final normalizedAddress = _normalizeArabic(company.address);
        return normalizedAddress.contains(normalizedSelectedArea);
      }).toList();
    }

    switch (selectedTabIndex) {
      case 0: temp = temp.where((c) => c.visited && !c.bought && c.actionTaken).toList(); break;
      case 1: temp = temp.where((c) =>  !c.actionTaken).toList(); break;
      case 2: temp = temp.where((c) => c.bought).toList(); break;
      case 3: default: break;
    }

    setState(() {
      _filteredCompanies = temp;
    });
  }

  void _restoreCompaniesState() {
    final today = DateTime.now().toString().split(' ').first;
    for (var company in _allCompanies) {
      final key = 'company_daily_${company.id}_${company.day}';
      final dataString = CacheHelper.getData(key);

      if (dataString != null) {
        final data = jsonDecode(dataString);
        if (data['date'] == today) {
          company.visited = data['visited'] ?? false;
          company.bought = data['bought'] ?? false;
          company.actionTaken = data['actionTaken'] ?? false;
        } else {
          company.visited = false;
          company.bought = false;
          company.actionTaken = false;
        }
      }
    }
  }

  void _saveCompanyState(CompanyVisit company) {
    final today = DateTime.now().toString().split(' ').first;
    final key = 'company_daily_${company.id}_${company.day}';
    CacheHelper.saveData(key: key, value: jsonEncode({
      'visited': company.visited,
      'bought': company.bought,
      'actionTaken': company.actionTaken,
      'date': today,
    }));
  }

  int _countCompaniesForTab(int tabIndex) {
    final dayMap = {
      'السبت': 6, 'الأحد': 0, 'الاثنين': 1, 'الثلاثاء': 2, 'الأربعاء': 3, 'الخميس': 4, 'الجمعة': 5,
    };
    final int dayFilter = dayMap[selectedDay] ?? 0;
    final todayCompanies = _allCompanies.where((company) => company.day == dayFilter).toList();

    switch (tabIndex) {
      case 0: return todayCompanies.where((c) => c.visited && !c.bought && c.actionTaken).length;
      case 1: return todayCompanies.where((c) => !c.actionTaken).length;
      case 2: return todayCompanies.where((c) => c.bought).length;
      case 3: default: return todayCompanies.length;
    }
  }

  void _showRefreshConfirmDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.5),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: ScaleTransition(
            scale: anim1,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Dialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'تحديث البيانات',
                        style: AppTheme.bodyBold.copyWith(fontSize: 18, color: Colors.black),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'عند تحديث البيانات سيتم فقدان جميع البيانات المحفوظة',
                        textAlign: TextAlign.center,
                        style: AppTheme.body.copyWith(fontSize: 15, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 30),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                side: BorderSide(color: Colors.grey.shade400),
                              ),
                              child: Text(
                                'إلغاء',
                                style: AppTheme.bodyBold.copyWith(color: Colors.grey.shade600),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                context.read<HomeCompanyCubit>().refreshData();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Text(
                                'تحديث',
                                style: AppTheme.bodyBold.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showLoadingDialog() {
    if (_isLoadingShowing) return;
    _isLoadingShowing = true;
    if (kDebugMode) print('UI: إظهار دايولوج التحميل');
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (context) => const LoadingDialog(),
    ).then((_) {
      _isLoadingShowing = false;
    });
  }

  void _popLoading() {
    if (_isLoadingShowing) {
      if (kDebugMode) print('UI: إغلاق دايولوج التحميل...');
      Navigator.of(context, rootNavigator: true).pop();
      _isLoadingShowing = false;
    }
  }

  void _showSuccessDialog() {
    if (kDebugMode) print('UI: إظهار دايولوج النجاح');
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.green, size: 60),
                const SizedBox(height: 20),
                Text("تم تحديث البيانات بنجاح", style: AppTheme.bodyBold),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text("موافق", style: AppTheme.body.copyWith(color: Colors.white)),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.white,
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                height: 100,
                decoration: const BoxDecoration(
                  color: kSecondaryColor,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Align(
                  alignment: const Alignment(0, 0.5),
                  child: Text('القائمة', style: AppTheme.title.copyWith(color: Colors.black, fontSize: 18)),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout, size: 22),
                title: Text('تسجيل خروج', style: AppTheme.body.copyWith(fontSize: 18)),
                onTap: () async {
                  Navigator.pop(context);
                  await CacheHelper.removeData('seller_id');
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginBodyView()), (route) => false);
                },
              ),
              ListTile(
                leading: const Icon(Icons.refresh, size: 24),
                title: Text('تحديث بيانات', style: AppTheme.body.copyWith(fontSize: 18)),
                onTap: () {
                  Navigator.pop(context);
                  _showRefreshConfirmDialog();
                },
              ),
            ],
          ),
        ),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: Text("الرئيسية", style: AppTheme.bodyBold.copyWith(color: Colors.black, fontSize: 20)),
          leading: IconButton(
            icon: const Icon(Icons.menu, color: Colors.black, size: 28),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Expanded(child: SearchCompany(onChanged: _searchCompany)),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () async {
                        final selected = await showModalBottomSheet<List<String>>(
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          context: context,
                          builder: (_) => Directionality(
                            textDirection: TextDirection.rtl,
                            child: FilterBottomSheet(initialSelectedDay: selectedDay, initialSelectedArea: selectedArea ?? 'الكل'),
                          ),
                        );
                        if (selected != null && selected.length == 2) {
                          _filterCompaniesByDay(selected[0], selected[1]);
                        }
                      },
                      child: Container(
                        width: 70, height: 53,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade200),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: const Icon(Icons.filter_alt_outlined, size: 29, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              HomeTabs(
                selectedIndex: selectedTabIndex,
                onTabChanged: (index) {
                  setState(() {
                    selectedTabIndex = index;
                    _applyTabFilter();
                  });
                },
                tabCounts: List.generate(4, (i) => _countCompaniesForTab(i)),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: BlocConsumer<HomeCompanyCubit, HomeCompanyState>(
                  listener: (context, state) {
                    if (kDebugMode) print('UI Listener: استلام حالة جديدة -> $state');

                    if (state is HomeCompanyLoading) {
                      _showLoadingDialog();
                    } else if (state is HomeCompanyLoaded) {
                      _popLoading();
                      _allCompanies = state.companies;
                      _restoreCompaniesState();
                      _applyTabFilter();
                    } else if (state is HomeRefreshSuccess) {
                      _popLoading();
                      // تأخير بسيط لضمان إغلاق الدايولوج السابق قبل فتح الجديد
                      Future.delayed(const Duration(milliseconds: 100), () {
                        _showSuccessDialog();
                      });
                    } else if (state is HomeCompanyError) {
                      _popLoading();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.message), backgroundColor: Colors.red),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is HomeCompanyLoading && _allCompanies.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (_filteredCompanies.isEmpty) {
                      return Center(child: Text('لا توجد زيارات متاحة', style: AppTheme.body.copyWith(fontSize: 16, color: Colors.grey)));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredCompanies.length,
                      itemBuilder: (context, index) {
                        final company = _filteredCompanies[index];
                        return CompanyCard(
                          title: company.name,
                          titleWidget: Row(
                            children: [
                              Expanded(child: Text(company.name, style: AppTheme.title.copyWith(fontSize: 18))),
                              if (company.stand == true) const Icon(Icons.star, color: Colors.orange, size: 18),
                            ],
                          ),
                          location: company.address,
                          showActions: true,
                          isDisabled: company.actionTaken,
                          onAddPressed: company.actionTaken ? null : () async {
                            // 🔹 تحديث بيانات العميل في Cubit قبل الانتقال
                            context.read<VisitCustomerCubit>().selectCustomer(
                              company.id,
                              company.name,
                              company.address,
                              customerPhone: company.mobileNumber,
                            );

                            final bought = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OrderProductsView(customerId: company.id, customerName: company.name),
                              ),
                            );

                            setState(() {
                              company.visited = true;
                              company.bought = bought == true;
                              company.actionTaken = true;
                              selectedTabIndex = bought == true ? 2 : 0;
                              _applyTabFilter();
                            });

                            _saveCompanyState(company);

                            context.read<HomeCompanyCubit>().updateVisitState(
                              company.id,
                              visited: true,
                              bought: bought == true,
                              actionTaken: true,
                            );
                          },
                          onLocationPressed: () {
                            final lat = double.tryParse(company.lat ?? '');
                            final lng = double.tryParse(company.lng ?? '');

                            if (lat != null && lng != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => CompanyMapPage(company: company)),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('لا توجد إحداثيات متاحة لهذا العميل')),
                              );
                            }
                          },
                          onClosePressed: company.actionTaken ? null : () {
                            showReasonDialog(
                              context: context,
                              cartItems: [],
                              closePage: false,
                              onMoveToTab: () {
                                setState(() {
                                  company.visited = true;
                                  company.bought = false;
                                  company.actionTaken = true;
                                  selectedTabIndex = 0;
                                  _applyTabFilter();
                                });

                                _saveCompanyState(company);

                                context.read<HomeCompanyCubit>().updateVisitState(
                                  company.id,
                                  visited: true,
                                  bought: false,
                                  actionTaken: true,
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavBar(
          currentIndex: currentIndex,
          onTabSelected: _onTabTapped,
          onAddPressed: _onAddPressed,
        ),
      ),
    );
  }
}

class LoadingDialog extends StatelessWidget {
  const LoadingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: kPrimaryColor),
              const SizedBox(height: 20),
              Text("جاري تحديث البيانات...", style: AppTheme.body),
            ],
          ),
        ),
      ),
    );
  }
}
