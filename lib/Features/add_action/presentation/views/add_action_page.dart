import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sales_rep2/Features/Order/presentation/manager/order_manager/order_cubit.dart';
import 'package:sales_rep2/Features/home/data/models/filter_company_model.dart';
import 'package:sales_rep2/Features/home/presentation/manager/company_cubit.dart';
import 'package:sales_rep2/Features/home/presentation/views/home_page.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import 'package:sales_rep2/core/constants/theme.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';
import 'package:sales_rep2/core/utils/service_locater.dart';

import '../../../../core/services/location_service.dart';
import '../manager/customer_cubit.dart';
import '../manager/customer_state.dart';
import '../manager/visit_customer_cubit.dart';

import 'widgets/add_toggle.dart';
import 'widgets/customer_form.dart';
import 'widgets/visit_form.dart';

import '../../../Order/presentation/views/widgets/all_orders.dart';

class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  bool isVisit = true;

  final GlobalKey<AddCustomerFormState> customerFormKey =
  GlobalKey<AddCustomerFormState>();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // 🔹 تصفير أي اختيار سابق عند الدخول لصفحة الإضافة
    final cubit = context.read<VisitCustomerCubit>();
    cubit.clearSelection();
    
    Future.microtask(
          () => cubit.fetchVisitCustomers(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (isLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('يرجى الانتظار حتى اكتمال الإضافة')),
          );
        }
      },
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => getIt<AddCustomerCubit>(),
          ),
        ],
        child: Builder(
          builder: (context) {
            return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: Text(
                  'إضافة',
                  style: AppTheme.title.copyWith(
                    color: Colors.black,
                    fontSize: 18,
                  ),
                ),
                backgroundColor: Colors.white,
                elevation: 0,
                centerTitle: true,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 22,
                    color: Colors.black,
                  ),
                  onPressed: isLoading ? null : () => Navigator.pop(context),
                ),
              ),
              body: BlocListener<AddCustomerCubit, AddCustomerState>(
                listener: (context, state) {
                  if (state is AddCustomerLoading) {
                    setState(() => isLoading = true);
                  } else if (state is AddCustomerSuccess) {
                    setState(() => isLoading = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomePage()),
                      (route) => false,
                    );
                  } else if (state is AddCustomerFailure) {
                    setState(() => isLoading = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.error),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    children: [
                      AbsorbPointer(
                        absorbing: isLoading,
                        child: AddToggle(
                          isVisit: isVisit,
                          onChange: (value) {
                            setState(() {
                              isVisit = value;
                            });
                            if (value) {
                              context.read<VisitCustomerCubit>().fetchVisitCustomers();
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 20),

                      if (!isVisit)
                        AbsorbPointer(
                          absorbing: isLoading,
                          child: AddCustomerForm(key: customerFormKey)
                        ),

                      if (isVisit) 
                        AbsorbPointer(
                          absorbing: isLoading,
                          child: const AddVisitForm()
                        ),

                      const SizedBox(height: 70),
                    ],
                  ),
                ),
              ),

              bottomNavigationBar: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isLoading
                          ? null
                          : () async {
                        if (isVisit) {
                          final visitCubit = context.read<VisitCustomerCubit>();
                          final selectedCustomerId = visitCubit.selectedCustomerId;
                          final selectedCustomerName = visitCubit.selectedCustomerName;
                          final selectedCustomerAddress = visitCubit.selectedCustomerAddress;
                          // 🔹 جلب إحداثيات الموقع من الكيوبيت
                          final selectedLat = visitCubit.selectedCustomerLat;
                          final selectedLng = visitCubit.selectedCustomerLng;

                          if (selectedCustomerId == null ||
                              selectedCustomerName == null ||
                              selectedCustomerAddress == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('يجب اختيار عميل لبدء الزيارة')),
                            );
                            return;
                          }

                          try {
                            context.read<VisitCubit>().startVisitTimer(
                                selectedCustomerId, selectedCustomerName);

                            int currentDay = DateTime.now().weekday;
                            int myDaySystem = (currentDay == 7) ? 0 : currentDay;

                            final newVisit = CompanyVisit(
                              id: selectedCustomerId,
                              name: selectedCustomerName,
                              address: selectedCustomerAddress,
                              number: "",
                              mobileNumber: visitCubit.selectedCustomerPhone ?? "",
                              stand: false,
                              lat: selectedLat, // 🔹 تمرير الموقع الصحيح
                              lng: selectedLng, // 🔹 تمرير الموقع الصحيح
                              day: myDaySystem,
                              sort: 0,
                              visited: true,
                              bought: false,
                              actionTaken: true,
                            );

                            context.read<HomeCompanyCubit>().addVisit(newVisit);

                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => OrderProductsView(
                                    customerId: selectedCustomerId,
                                    customerName: selectedCustomerName,
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('حدث خطأ عند بدء الزيارة')),
                            );
                          }
                        } else {
                          final formState = customerFormKey.currentState;
                          if (formState != null && formState.validateForm()) {
                            final sellerIdRaw = CacheHelper.getData('seller_id');
                            final sellerId = int.tryParse(sellerIdRaw?.toString() ?? '0') ?? 0;

                            setState(() => isLoading = true);

                            final location = await LocationService.getCurrentLocation();
                            if (location == null) {
                              setState(() => isLoading = false);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('تعذر الحصول على الموقع الحالي')),
                                );
                              }
                              return;
                            }
                            
                            if (mounted) {
                              context.read<AddCustomerCubit>().addCustomer(
                                name: formState.customerName,
                                address: formState.address,
                                mobile: formState.mobile,
                                phone: formState.phone,
                                sellerId: sellerId,
                                stand: formState.stand,
                                lat: location.latitude,
                                lng: location.longitude,
                                days: formState.days,
                                buyerName: formState.buyerName,
                                taxNo: formState.taxNo,
                                commercialNo: formState.commercialNo,
                                fullAddress: formState.region,
                              );
                            }
                          }
                        }
                      },
                      icon: isLoading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(Icons.add, color: Colors.white),
                      label: Text(
                        isVisit ? 'بدء الزيارة' : 'إضافة العميل',
                        style: AppTheme.body.copyWith(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
        ),
      ),
    );
  }
}
