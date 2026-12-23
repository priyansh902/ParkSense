import 'package:flutter/material.dart';

import '../models/parking_zone.dart';

class ParkSenseColors {
  ParkSenseColors._();

  // Core surfaces
  static const Color background = Color(0xFF06131F);
  static const Color surface = Color(0xFF0C2030);
  static const Color elevatedSurface = Color(0xFF102A3C);
  static const Color border = Color(0xFF1C4052);

  // Brand accents
  static const Color primary = Color(0xFF20DCC0);
  static const Color secondary = Color(0xFF55C9E8);

  // Text hierarchy
  static const Color primaryText = Color(0xFFF3F8FC);
  static const Color secondaryText = Color(0xFFA9BFCE);

  // Parking zone semantic colors
  static const Color safe = Color(0xFF16C784);
  static const Color caution = Color(0xFFF5C542);
  static const Color warning = Color(0xFFFF963D);
  static const Color danger = Color(0xFFF04452);
  static const Color sensorError = Color(0xFF9AA7B2);

  static Color forZone(ParkingZone zone) {
    switch (zone) {
      case ParkingZone.safe:
        return safe;
      case ParkingZone.caution:
        return caution;
      case ParkingZone.warning:
        return warning;
      case ParkingZone.danger:
        return danger;
      case ParkingZone.sensorError:
        return sensorError;
    }
  }
}
