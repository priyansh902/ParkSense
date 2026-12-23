import 'package:flutter/material.dart';

import 'parksense_colors.dart';

class ParkSenseTypography {
  ParkSenseTypography._();

  static const TextStyle appTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: ParkSenseColors.primaryText,
    letterSpacing: -0.2,
  );

  static const TextStyle appSubtitle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: ParkSenseColors.secondaryText,
  );

  static const TextStyle distanceValue = TextStyle(
    fontSize: 44,
    fontWeight: FontWeight.w800,
    color: ParkSenseColors.primaryText,
    letterSpacing: -1.0,
    height: 1.05,
  );

  static const TextStyle distanceUnit = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: ParkSenseColors.secondaryText,
  );

  static const TextStyle zoneBadge = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );

  static const TextStyle sectionHeading = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: ParkSenseColors.primaryText,
  );

  static const TextStyle metricValue = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: ParkSenseColors.primaryText,
  );

  static const TextStyle metricLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: ParkSenseColors.secondaryText,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: ParkSenseColors.secondaryText,
  );
}
