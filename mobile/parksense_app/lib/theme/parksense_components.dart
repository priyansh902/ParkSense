import 'package:flutter/material.dart';

import 'parksense_colors.dart';
import 'parksense_spacing.dart';

class ParkSenseCard extends StatelessWidget {
  const ParkSenseCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ParkSenseSpacing.lg),
    this.borderColor,
    this.gradient,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Gradient? gradient;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(ParkSenseSpacing.cardRadius);
    final effectiveBorder = borderColor ?? ParkSenseColors.border;

    if (gradient != null) {
      return Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: radius,
          border: Border.all(color: effectiveBorder, width: 1),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      );
    }

    return Material(
      color: backgroundColor ?? ParkSenseColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: effectiveBorder, width: 1),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
