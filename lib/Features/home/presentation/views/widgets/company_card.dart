
import 'package:flutter/material.dart';
import 'package:sales_rep2/core/constants/theme.dart';

class CompanyCard extends StatelessWidget {
  final String title;
  final String location;
  final Widget? titleWidget;
  final bool showActions;
  final bool isDisabled;

  // Callbacks (كلهم اختياري)
  final VoidCallback? onAddPressed;
  final VoidCallback? onLocationPressed;
  final VoidCallback? onClosePressed;

  const CompanyCard({
    super.key,
    required this.title,
    required this.location,
    this.showActions = false,
    this.onAddPressed,
    this.onLocationPressed,
    this.onClosePressed,
    this.titleWidget,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            titleWidget != null
                ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: DefaultTextStyle(
                    style: AppTheme.title.copyWith(fontSize: 16, color: Colors.black),
                    child: titleWidget!,
                  ),
                ),
              ],
            )
                : Text(
              title,
              style: AppTheme.title.copyWith(
                fontSize: 17,
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 6),

            // الموقع
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location,
                    style: AppTheme.body.copyWith(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            if (showActions) ...[
              const SizedBox(height: 12),
              Divider(
                height: 1,
                thickness: 0.8,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 12),

              // الأيقونات
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ActionIcon(
                    icon: Icons.add,
                    color: Colors.green,
                    onTap: isDisabled ? null : onAddPressed,
                  ),
                  _ActionIcon(
                    icon: Icons.map_outlined,
                    color: Colors.blue,
                    onTap: onLocationPressed,
                  ),
                  _ActionIcon(
                    icon: Icons.close,
                    color: Colors.red,
                    onTap: isDisabled ? null : onClosePressed,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _ActionIcon({
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onTap == null;

    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(isDisabled ? 0.08 : 0.15),
        ),
        child: Icon(
          icon,
          size: 22,
          color: isDisabled ? Colors.grey : color,
        ),
      ),
    );
  }
}