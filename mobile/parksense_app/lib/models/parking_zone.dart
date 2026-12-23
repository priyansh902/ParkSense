enum ParkingZone {
  safe(0, 'SAFE', 'Clear of obstacles'),
  caution(1, 'CAUTION', 'Obstacle approaching'),
  warning(2, 'WARNING', 'Close proximity — slow down'),
  danger(3, 'DANGER', 'Stop immediately'),
  sensorError(4, 'SENSOR_ERROR', 'Sensor fault — check ultrasonic module');

  const ParkingZone(this.code, this.label, this.description);

  final int code;
  final String label;
  final String description;

  static ParkingZone fromCode(int code) {
    for (final zone in ParkingZone.values) {
      if (zone.code == code) {
        return zone;
      }
    }
    throw FormatException('Unsupported parking zone code: $code');
  }
}
