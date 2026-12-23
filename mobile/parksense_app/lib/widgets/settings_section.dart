import 'package:flutter/material.dart';

import '../theme/parksense_colors.dart';
import '../theme/parksense_components.dart';
import '../theme/parksense_spacing.dart';
import '../theme/parksense_typography.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ParkSenseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: ParkSenseColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: ParkSenseTypography.sectionHeading,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: ParkSenseSpacing.md),
          ...children,
        ],
      ),
    );
  }
}
