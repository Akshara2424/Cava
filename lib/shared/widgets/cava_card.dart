import 'package:flutter/material.dart';
import '../../core/theme.dart';

class CavaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool showGlow;

  const CavaCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 20,
    this.borderColor,
    this.onTap,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.black2,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: borderColor ?? AppColors.hotPink.withOpacity(0.25),
          ),
          boxShadow: showGlow
              ? [BoxShadow(color: AppColors.hotPink.withOpacity(0.1), blurRadius: 20, spreadRadius: 2)]
              : null,
        ),
        child: child,
      ),
    );
  }
}
