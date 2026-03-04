import 'package:flutter/material.dart';

import '../core/theme.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.margin = const EdgeInsets.only(bottom: 18),
    this.background,
    this.leading,
    this.showShadow = true,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Color? background;
  final Widget? leading;
  final bool showShadow;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final color = background ?? AppColors.card.withValues(alpha: 0.9);
    return Container(
      width: double.infinity,
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppShapes.cardRadius),
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: showShadow ? const [AppShapes.cardShadow] : null,
      ),
      child: Padding(
        padding: padding,
        child: leading == null
            ? child
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSoft,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(child: leading),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: child),
                ],
              ),
      ),
    );
  }
}
