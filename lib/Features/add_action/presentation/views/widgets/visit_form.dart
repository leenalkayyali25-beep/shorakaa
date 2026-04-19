import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import 'package:sales_rep2/core/constants/theme.dart';
import '../../../../home/presentation/views/widgets/company_card.dart';
import '../../../data/models/visit_customer.dart';
import '../../manager/visit_customer_cubit.dart';
import '../../manager/visit_customer_state.dart';

class AddVisitForm extends StatefulWidget {
  const AddVisitForm({super.key});

  @override
  State<AddVisitForm> createState() => _AddVisitFormState();
}

class _AddVisitFormState extends State<AddVisitForm> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();


  String searchText = '';
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    // جلب العملاء عند بداية الصفحة
    Future.microtask(() => context.read<VisitCustomerCubit>().fetchVisitCustomers());
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _selectCustomerField(),
            const SizedBox(height: 20),

            BlocBuilder<VisitCustomerCubit, VisitCustomerState>(
              builder: (context, state) {
                if (state is VisitCustomerLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is VisitCustomerLoaded) {


                  final filteredCustomers = searchText.isEmpty
                      ? state.customers
                      : state.customers
                      .where((c) => c.name.toLowerCase().contains(searchText.toLowerCase()))
                      .toList();

                  if (filteredCustomers.isEmpty) {
                    return Center(
                      child: Text(
                        'لا يوجد عملاء مطابقين للبحث',
                        style: AppTheme.body.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredCustomers.length,
                    itemBuilder: (context, index) {
                      final customer = filteredCustomers[index];
                      final isSelected = state.selectedId == customer.id;

                      return GestureDetector(
                        onTap: () {
                          context.read<VisitCustomerCubit>().selectCustomer(
                            customer.id,
                            customer.name,
                            customer.address,
                            customerPhone: customer.mobileNumber,
                            lat: customer.lat,
                            lng: customer.lng,
                            taxNo: customer.taxNo,
                            commercialNo: customer.commercialNo,
                          );

                          // إغلاق لوحة المفاتيح
                          FocusScope.of(context).unfocus();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 100),
                          margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),

                            // border: Border.all(
                            //     color: isSelected ? kPrimaryColor : Colors.transparent,
                            //     width: 1
                            // ),
                            // 🔹 التعديل: تغيير خلفية الكارد المختار بشكل طفيف
                           // color: isSelected ? kPrimaryColor.withOpacity(0.05) : Colors.transparent,
                          ),
                          child: CompanyCard(
                            title: customer.name,
                            titleWidget: Row(
                              children: [
                                if (customer.stand == true)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 5),
                                    child: Icon(Icons.star, color: Colors.orange, size: 18),
                                  ),
                                Expanded(
                                  child: Text(
                                    customer.name,
                                    style: AppTheme.title.copyWith(
                                      fontSize: 17,
                                      color: isSelected ? kPrimaryColor : Colors.black,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                // أيقونة الخريطة
                                IconButton(
                                  icon:  Icon(
                                      Icons.location_on_outlined,
                                      color: Colors.grey[700],
                                      size: 26
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PlaceholderPage(customer: customer),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            location: customer.address,
                          ),
                        ),
                      );
                    },
                  );
                } else if (state is VisitCustomerError) {
                  return Center(child: Text(state.message));
                }
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectCustomerField() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4D4D4), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchController,
              style: AppTheme.body.copyWith(fontSize: 15, color: Colors.black),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: 'ابحث عن العميل...',
                hintStyle: AppTheme.body.copyWith(fontSize: 15, color: Colors.grey),
                border: InputBorder.none,
              ),
            ),
          ),
          const Icon(
            Icons.search_rounded,
            color: Colors.grey,
            size: 24,
          ),
        ],
      ),
    );
  }
}

// صفحة الخريطة (لا تغيير فيها)
class PlaceholderPage extends StatelessWidget {
  final VisitCustomer customer;
  const PlaceholderPage({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    final double? lat = double.tryParse(customer.lat ?? '');
    final double? lng = double.tryParse(customer.lng ?? '');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          customer.name,
          style: AppTheme.title.copyWith(color: Colors.black, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 22, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: (lat != null && lng != null)
          ? FlutterMap(
        options: MapOptions(initialCenter: LatLng(lat, lng), initialZoom: 16),
        children: [
          TileLayer(

            urlTemplate: "https://{s}.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png",
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.yourcompany.yourapp',

          ),

          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(lat, lng),
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.location_on_sharp,
                  color: kPrimaryColor,
                  size: 40,
                ),
              ),
            ],
          ),
        ],
      )
          : Center(
        child: Text(
          "لا يوجد موقع متاح لهذا العميل",
          style: AppTheme.body.copyWith(fontSize: 16, color: Colors.grey),
        ),
      ),
    );
  }
}
