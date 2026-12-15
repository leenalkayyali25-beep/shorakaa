import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sales_rep2/core/constants/colors.dart';
import '../../../../../core/constants/theme.dart';
import '../../../data/models/products_model.dart';

class ProductDetailModal extends StatefulWidget {
  final Product product;
  final void Function(Map<String, dynamic>)? onAdd;

  const ProductDetailModal({
    super.key,
    required this.product,
    this.onAdd,
  });

  @override
  State<ProductDetailModal> createState() => _ProductDetailModalState();
}

class _ProductDetailModalState extends State<ProductDetailModal> {
  int quantity = 1;
  late TextEditingController quantityController;

  int? selectedColorId;
  int? selectedUnitId;

  bool _isColorOpen = false;
  bool _isUnitOpen = false;

  @override
  void initState() {
    super.initState();
    quantityController = TextEditingController(text: quantity.toString());


    final colorFeature = widget.product.features
        .where((f) => f.name.contains('لون'))
        .toList();

    final unitFeature = widget.product.features
        .where((f) => f.name.contains('كمية'))
        .toList();

    if (colorFeature.isNotEmpty && colorFeature.first.items.isNotEmpty) {
      selectedColorId = colorFeature.first.items.first.id;
    }

    if (unitFeature.isNotEmpty && unitFeature.first.items.isNotEmpty) {
      selectedUnitId = unitFeature.first.items.first.id;
    }
  }


  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorFeature = widget.product.features
        .where((f) => f.name.contains('لون'))
        .toList();

    final unitFeature = widget.product.features
        .where((f) => f.name.contains('كمية'))
        .toList();

    Widget customDivider() {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
        child: Divider(
          color: Colors.grey.shade300,
          thickness: 1,
        ),
      );
    }

    return Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // زر الإغلاق
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),

                  // صورة المنتج بحجم أقصى ضخم ووضوح كامل
                  Builder(
                    builder: (context) {
                      final imageSize = (MediaQuery.of(context).size.width * 0.85).clamp(240.0, 360.0);
                      return Center(
                        child: Container(
                          width: imageSize,
                          height: imageSize,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade200, width: 0.8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: CachedNetworkImage(
                              imageUrl: widget.product.image,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.image_not_supported, size: 70, color: Colors.grey),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  customDivider(),

              // اسم المنتج في الوسط
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    widget.product.name,
                    style: AppTheme.bodyBold.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // الأسعار
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        'سعر المفرق :',
                        style: AppTheme.body.copyWith(
                          color: Colors.black,
                          fontSize: 14
                        ),
                        textAlign: TextAlign.right

                    ),
                    Text(
                        '${widget.product.priceF} ${widget.product.priceType ?? 'ل.س'}',
                      style: AppTheme.body.copyWith(
                          color: Colors.black,
                          fontSize: 14
                      ),
                        textAlign: TextAlign.left,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2,),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        'سعر المستهلك : ',
                      style: AppTheme.body.copyWith(
                          color: Colors.black,
                          fontSize: 14
                      ),
                        textAlign: TextAlign.right,
                    ),
                    Text(
                        '${widget.product.price} ${widget.product.priceType ?? 'ل.س'}',
                      style: AppTheme.body.copyWith(
                          color: Colors.black,
                          fontSize: 14
                      ),
                        textAlign: TextAlign.left,
                    ),
                  ],
                ),
              ),

              customDivider(),

              // اللون
                  if (colorFeature.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('اللون', textAlign: TextAlign.right),
                              const SizedBox(width: 8),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _isColorOpen = !_isColorOpen;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: const Color(0xFFF3F3F3),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 17),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: const BorderSide(color: Color(0xFFD4D4D4), width: 1),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: const BorderSide(color: Color(0xFFD4D4D4), width: 1.2),
                                      ),
                                      suffixIcon: Icon(
                                        _isColorOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    child: Text(
                                      colorFeature.first.items
                                          .firstWhere((e) => e.id == selectedColorId,
                                          orElse: () => colorFeature.first.items.first)
                                          .name ?? 'اختر اللون',
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_isColorOpen)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFD4D4D4)),
                              ),
                              child: Column(
                                children: colorFeature.first.items.map((item) {
                                  return Column(
                                    children: [
                                      const Divider(
                                        height: 1,
                                        thickness: 0.6,
                                        color: Color(0xFFE0E0E0),
                                      ),
                                      Directionality(
                                        textDirection: TextDirection.rtl,
                                        child: RadioListTile<int>(
                                          title: Text(
                                            item.name,
                                            textAlign: TextAlign.right,
                                          ),
                                          value: item.id,
                                          groupValue: selectedColorId,
                                          activeColor: Colors.green.shade800,
                                          onChanged: (val) {
                                            setState(() {
                                              selectedColorId = val;
                                              _isColorOpen = false;
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),


                  // نوع الكمية
                  if (unitFeature.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('نوع الكمية', textAlign: TextAlign.right),
                              const SizedBox(width: 8),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _isUnitOpen = !_isUnitOpen;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: const Color(0xFFF3F3F3),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 17),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: const BorderSide(color: Color(0xFFD4D4D4), width: 1),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: const BorderSide(color: Color(0xFFD4D4D4), width: 1.2),
                                      ),
                                      suffixIcon: Icon(
                                        _isUnitOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    child: Text(
                                      unitFeature.first.items
                                          .firstWhere((e) => e.id == selectedUnitId,
                                          orElse: () => unitFeature.first.items.first)
                                          .name ?? 'اختر نوع الكمية',
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_isUnitOpen)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFD4D4D4)),
                              ),
                              child: Column(
                                children: unitFeature.first.items.map((item) {
                                  return Column(
                                    children: [
                                      const Divider(
                                        height: 1,
                                        thickness: 0.6,
                                        color: Color(0xFFE0E0E0),
                                      ),
                                      Directionality(
                                        textDirection: TextDirection.rtl,
                                        child: RadioListTile<int>(
                                          title: Text(
                                            item.name,
                                            textAlign: TextAlign.right,
                                          ),
                                          value: item.id,
                                          groupValue: selectedUnitId,
                                          activeColor: Colors.green.shade800,
                                          onChanged: (val) {
                                            setState(() {
                                              selectedUnitId = val;
                                              _isUnitOpen = false;
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),


                  // الكمية
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'الكمية:',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InputDecorator(
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide(color: Colors.grey.shade200, width: 1.2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide(color: Colors.grey.shade200, width: 1.2),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                      Icons.remove,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () {
                                    if (quantity > 1) {
                                      setState(() {
                                        quantity--;
                                        quantityController.text = quantity.toString();
                                      });
                                    }
                                  },
                                ),
                                // Text(
                                //   '$quantity',
                                //   style: const TextStyle(fontSize: 16),
                                // ),
                                // حقل الكتابة اليدوية
                                SizedBox(
                                  width: 50, // عرض مناسب للحقل
                                  child: TextField(
                                    controller: quantityController,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                    ),
                                    onChanged: (value) {
                                      int? val = int.tryParse(value);
                                      if (val != null && val > 0) {
                                        setState(() => quantity = val);
                                      }
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                      Icons.add,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      quantity++;
                                      quantityController.text = quantity.toString();
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),




                  const SizedBox(height: 24),

              /// زر الإضافة
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      String? selectedUnitName;
                      if (unitFeature.isNotEmpty && selectedUnitId != null) {
                        selectedUnitName = unitFeature.first.items
                            .firstWhere((e) => e.id == selectedUnitId,
                                orElse: () => unitFeature.first.items.first)
                            .name;
                      }

                      final item = {
                        "id": widget.product.id,
                        "name": widget.product.name,
                        "price": widget.product.price,
                        "priceF": widget.product.priceF,
                        "price_type": widget.product.priceType,
                        "quantity": quantity,
                        "colorId": selectedColorId,
                        "unitId": selectedUnitId,
                        "unitName": selectedUnitName, // إضافة اسم الوحدة
                      };

                      if (widget.onAdd != null) {
                        widget.onAdd!(item); // تمرير المنتج للسلة في CartPage
                      }

                      Navigator.pop(context); // إغلاق الـ dialog
                    },
                    child: Text(
                      'إضافة',
                      style: AppTheme.bodyBold.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
        ),
    );
  }
}
