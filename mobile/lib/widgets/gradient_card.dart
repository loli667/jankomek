import 'package:flutter/material.dart';

import '../core/theme.dart';

class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.child,
    this.colors = const [AppColors.secondary, AppColors.primary],
    this.margin = const EdgeInsets.only(bottom: 18),
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 28,
  });

  final Widget child;
  final List<Color> colors;
  final EdgeInsets margin;
  final EdgeInsets padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: const [AppShapes.cardShadow],
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}
