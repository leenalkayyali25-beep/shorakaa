// lib/Features/products/presentation/views/widgets/product_card.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sales_rep2/Features/products/presentation/views/widgets/product_details.dart';
import 'package:sales_rep2/core/constants/theme.dart';
import '../../../data/models/products_model.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final void Function(Map<String, dynamic>)? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  // دالة لفتح تفاصيل المنتج
  void _showProductDetails(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        insetPadding: const EdgeInsets.all(17),
        child: ProductDetailModal(
          product: product,
          onAdd: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.grey.shade50),
        ),
        elevation: 4,
        shadowColor: Colors.grey.shade50,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _showProductDetails(context), // جعل الكارد بالكامل يفتح التفاصيل
          child: Container(
            padding: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // صورة المنتج مكبرة لأقصى حد بوضوح ضخم
                Expanded(
                  flex: 9,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: CachedNetworkImage(
                          imageUrl: product.image,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          errorWidget: (context, url, error) => const Icon(
                            Icons.image_not_supported,
                            size: 52,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                
                // اسم المنتج
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),

                // سعر المفرق
                _buildPriceRow("المفرق :", "${product.priceF} ${product.priceType ?? 'ل.س'}"),
                const SizedBox(height: 2),

                // سعر المستهلك
                _buildPriceRow("المستهلك :", "${product.price} ${product.priceType ?? 'ل.س'}"),
                
                const SizedBox(height: 8),

                // زر إضافة (شكلي الآن لأن الكارد بالكامل أصبح قابلاً للضغط)
                Container(
                  width: double.infinity,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.add,
                      size: 22,
                      color: Colors.black87,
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

  // دالة مساعدة لبناء صفوف الأسعار
  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: AppTheme.body.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        Text(
          value,
          style: AppTheme.body.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
