import 'package:flutter/material.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/theme.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../../core/services/location_service.dart';
import 'map_page.dart';

class AddCustomerForm extends StatefulWidget {
  const AddCustomerForm({super.key});

  @override
  State<AddCustomerForm> createState() => AddCustomerFormState();
}

class AddCustomerFormState extends State<AddCustomerForm> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isDaysOpen = false;
  bool _isStandOpen = false;

  final _customerName = TextEditingController();
  final _buyerName = TextEditingController();
  final _address = TextEditingController();
  final _region = TextEditingController();
  final _mobile = TextEditingController();
  final _phone = TextEditingController();
  final _taxNo = TextEditingController();
  final _commercialNo = TextEditingController();

  double? selectedLat;
  double? selectedLng;

  final List<String> _allDays = [
    'السبت','الأحد','الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة'
  ];
  List<String> selectedDays = [];

  final List<String> standOptions = ['نعم', 'لا'];
  String? _standValue;

  final _customerFocus = FocusNode();
  final _buyerFocus = FocusNode();
  final _addressFocus = FocusNode();
  final _regionFocus = FocusNode();
  final _mobileFocus = FocusNode();
  final _taxFocus = FocusNode();
  final _commercialFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _setCurrentLocation();
  }

  Future<void> _setCurrentLocation() async {
    try {
      final position = await LocationService.getCurrentLocation();
      if (position != null) {
        final address = await LocationService.getAddressFromLatLng(
          position.latitude,
          position.longitude,
        );
        setState(() {
          selectedLat = position.latitude;
          selectedLng = position.longitude;
        });
      }
    } catch (e) {
      debugPrint('تعذر الحصول على الموقع أو تحويله لعنوان: $e');
    }
  }

  @override
  void dispose() {
    _customerName.dispose();
    _buyerName.dispose();
    _address.dispose();
    _region.dispose();
    _mobile.dispose();
    _phone.dispose();
    _taxNo.dispose();
    _commercialNo.dispose();

    _customerFocus.dispose();
    _buyerFocus.dispose();
    _addressFocus.dispose();
    _regionFocus.dispose();
    _mobileFocus.dispose();
    _taxFocus.dispose();
    _commercialFocus.dispose();
    super.dispose();
  }

  String get customerName => _customerName.text.trim();
  String get buyerName => _buyerName.text.trim();
  String get address => _address.text.trim();
  String get region => _region.text.trim();
  String get mobile => _mobile.text.trim();
  String get phone => _phone.text.trim();
  String get taxNo => _taxNo.text.trim();
  String get commercialNo => _commercialNo.text.trim();
  
  List<int> get days => selectedDays.map((day) {
        switch (day) {
          case 'الأحد': return 0;
          case 'الاثنين': return 1;
          case 'الثلاثاء': return 2;
          case 'الأربعاء': return 3;
          case 'الخميس': return 4;
          case 'الجمعة': return 5;
          case 'السبت': return 6;
          default: return 0;
        }
      }).toList();

  String? get standValue => _standValue;
  int get stand => _standValue == 'نعم' ? 1 : 0;
  double? get lat => selectedLat;
  double? get lng => selectedLng;
  bool validateForm() => formKey.currentState?.validate() ?? false;

  Future<void> _openMapForSelection() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapSelectionPage(
          initialLat: selectedLat,
          initialLng: selectedLng,
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      selectedLat = result['lat'];
      selectedLng = result['lng'];

      final addr = result['address']?.toString();
      if (addr != null && addr.isNotEmpty) {
        _address.text = addr;
      }
    });
  }

  OutlineInputBorder _fixedBorder({Color color = const Color(0xFFD4D4D4), double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: color, width: width),
    );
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
            _input(
              label: 'اسم العميل',
              hint: 'اكتب اسم الشركة',
              controller: _customerName,
              focusNode: _customerFocus,
              validator: _requiredValidator,
            ),
            _input(
                label: 'اسم مسؤول المشتريات',
                hint: 'اكتب اسم العميل',
                controller: _buyerName,
                focusNode: _buyerFocus,
                validator: _requiredValidator
            ),
            _addressInput(),
            _input(
              label: 'المنطقة',
              hint: 'اكتب المنطقة',
              controller: _region,
              focusNode: _regionFocus,
              validator: _requiredValidator,
            ),
            _daysPicker(),
            _input(label: 'رقم الموبايل', hint: 'ادخل رقم الموبايل', controller: _mobile, focusNode: _mobileFocus, keyboardType: TextInputType.phone, validator: _mobileValidator),
            _input(label: 'رقم الهاتف', hint: 'ادخل رقم الهاتف', controller: _phone, keyboardType: TextInputType.phone),
            _input(label: 'الرقم الضريبي', hint: 'ادخل الرقم الضريبي', controller: _taxNo, focusNode: _taxFocus),
            _input(label: 'السجل التجاري', hint: 'ادخل رقم السجل التجاري', controller: _commercialNo, focusNode: _commercialFocus),
            _standPicker(),
          ],
        ),
      ),
    );
  }

  Widget _addressInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom:13,left:2,right:2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('العنوان', style: AppTheme.bodyBold.copyWith(color:Colors.black,fontSize: 16)),
          const SizedBox(height: 12),
          TextFormField(
            controller: _address,
            focusNode: _addressFocus,
            validator: _requiredValidator,
            readOnly: false,
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              hintText: 'العنوان',
              hintStyle: AppTheme.body.copyWith(color:Colors.grey,fontSize: 15),
              filled: true,
              fillColor: const Color(0xFFF3F3F3),
              suffixIcon: IconButton(
                icon: const Icon(Icons.location_on,color:Colors.grey),
                onPressed: _openMapForSelection,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal:12, vertical:14),
              enabledBorder: _fixedBorder(),
              focusedBorder: _fixedBorder(),
              errorBorder: _fixedBorder(color: kPrimaryColor),
              focusedErrorBorder: _fixedBorder(color: kPrimaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input({
    required String label,
    required String hint,
    required TextEditingController controller,
    FocusNode? focusNode,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, left: 2, right: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.bodyBold.copyWith(
              color: Colors.black,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            validator: validator,
            keyboardType: keyboardType,
            readOnly: readOnly,
            onTap: onTap,
            textAlign: TextAlign.right,
            cursorColor: Colors.grey.shade600,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTheme.body.copyWith(color: Colors.grey, fontSize: 15),
              filled: true,
              fillColor: const Color(0xFFF3F3F3),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              enabledBorder: _fixedBorder(),
              focusedBorder: _fixedBorder(),
              errorBorder: _fixedBorder(color: kPrimaryColor),
              focusedErrorBorder: _fixedBorder(color: kPrimaryColor),
            ),
          )
        ],
      ),
    );
  }

  Widget _daysPicker() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, left: 2, right: 2),
      child: FormField<List<String>>(
        initialValue: selectedDays,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'يجب اختيار يوم واحد على الأقل';
          }
          return null;
        },
        builder: (state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('أيام الزيارة', style: AppTheme.bodyBold.copyWith(fontSize: 16, color: Colors.black)),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => setState(() => _isDaysOpen = !_isDaysOpen),
                borderRadius: BorderRadius.circular(20),
                child: InputDecorator(
                  isEmpty: selectedDays.isEmpty,
                  decoration: InputDecoration(
                    hintText: 'اختر أيام الزيارة',
                    hintStyle: AppTheme.body.copyWith(color: Colors.grey, fontSize: 15),
                    filled: true,
                    fillColor: const Color(0xFFF3F3F3),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    enabledBorder: _fixedBorder(),
                    focusedBorder: _fixedBorder(),
                    errorBorder: _fixedBorder(color: kPrimaryColor),
                    focusedErrorBorder: _fixedBorder(color: kPrimaryColor),
                    errorText: state.errorText,
                    suffixIcon: Icon(_isDaysOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.grey),
                  ),
                  child: Text(
                    selectedDays.isEmpty ? 'اختر أيام الزيارة' : selectedDays.join('، '),
                    style: AppTheme.body.copyWith(fontSize: 15, color: selectedDays.isEmpty ? Colors.grey : Colors.black),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
              if (_isDaysOpen)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD4D4D4)),
                  ),
                  child: Column(
                    children: _allDays.map((day) => Column(
                      children: [
                        const Divider(height: 1, thickness: 0.6, color: Color(0xFFE0E0E0)),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: CheckboxListTile(
                            title: Text(day, textAlign: TextAlign.right),
                            value: selectedDays.contains(day),
                            controlAffinity: ListTileControlAffinity.trailing,
                            activeColor: Colors.green.shade800,
                            checkColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                            onChanged: (value) {
                              setState(() {
                                if (value == true) selectedDays.add(day);
                                else selectedDays.remove(day);
                                state.didChange(selectedDays);
                              });
                            },
                          ),
                        ),
                      ],
                    )).toList(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _standPicker() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, left: 2, right: 2),
      child: FormField<String>(
        initialValue: _standValue,
        validator: (value) {
          if (value == null || value.isEmpty) return 'هذا الحقل مطلوب';
          return null;
        },
        builder: (state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('هل يوجد ستاند؟', style: AppTheme.bodyBold.copyWith(fontSize: 16, color: Colors.black)),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => setState(() => _isStandOpen = !_isStandOpen),
                borderRadius: BorderRadius.circular(20),
                child: InputDecorator(
                  isEmpty: _standValue == null,
                  decoration: InputDecoration(
                    hintText: 'اختر قيمة',
                    hintStyle: AppTheme.body.copyWith(color: Colors.grey, fontSize: 15),
                    filled: true,
                    fillColor: const Color(0xFFF3F3F3),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    enabledBorder: _fixedBorder(),
                    focusedBorder: _fixedBorder(),
                    errorBorder: _fixedBorder(color: kPrimaryColor),
                    focusedErrorBorder: _fixedBorder(color: kPrimaryColor),
                    errorText: state.errorText,
                    suffixIcon: Icon(_isStandOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.grey),
                  ),
                  child: Text(
                    _standValue ?? '',
                    style: AppTheme.body.copyWith(fontSize: 15, color: _standValue == null ? Colors.grey : Colors.black),
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
              if (_isStandOpen)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD4D4D4)),
                  ),
                  child: Column(
                    children: standOptions.map((option) => Column(
                      children: [
                        const Divider(height: 1, thickness: 0.6, color: Color(0xFFE0E0E0)),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: RadioListTile<String>(
                            title: Text(option, textAlign: TextAlign.right),
                            value: option,
                            groupValue: _standValue,
                            activeColor: Colors.green.shade800,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                            onChanged: (value) {
                              setState(() {
                                _standValue = value;
                                _isStandOpen = false;
                                state.didChange(value);
                              });
                            },
                          ),
                        ),
                      ],
                    )).toList(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'هذا الحقل مطلوب';
    return null;
  }

  String? _mobileValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'هذا الحقل مطلوب';
    final trimmed = value.trim();
    if (trimmed.length != 10 || int.tryParse(trimmed) == null) {
      return 'رقم الموبايل يجب أن يكون 10 أرقام صحيحة';
    }
    return null;
  }
}
