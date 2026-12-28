import 'dart:math' as math;

class QiblaInfo {
  const QiblaInfo({
    required this.bearingDegrees,
    required this.distanceKm,
  });

  /// Bearing clockwise from true North in degrees [0, 360).
  final double bearingDegrees;

  /// Great-circle distance to the Holy Kaaba in kilometers.
  final double distanceKm;

  String get cardinalDirectionArabic {
    const labels = [
      'الشمال',
      'الشمال الشرقي',
      'الشرق',
      'الجنوب الشرقي',
      'الجنوب',
      'الجنوب الغربي',
      'الغرب',
      'الشمال الغربي',
    ];
    final idx = ((bearingDegrees + 22.5) % 360) ~/ 45;
    return labels[idx];
  }
}

class QiblaService {
  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;
  static const double _earthRadiusKm = 6371.0;

  static QiblaInfo calculate(double latitude, double longitude) {
    final phi1 = _rad(latitude);
    final phi2 = _rad(kaabaLat);
    final dLambda = _rad(kaabaLng - longitude);

    final y = math.sin(dLambda);
    final x = math.cos(phi1) * math.tan(phi2) -
        math.sin(phi1) * math.cos(dLambda);
    var bearing = _deg(math.atan2(y, x));
    bearing = (bearing + 360.0) % 360.0;

    final dPhi = phi2 - phi1;
    final a = math.sin(dPhi / 2) * math.sin(dPhi / 2) +
        math.cos(phi1) *
            math.cos(phi2) *
            math.sin(dLambda / 2) *
            math.sin(dLambda / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final distanceKm = _earthRadiusKm * c;

    return QiblaInfo(
      bearingDegrees: bearing,
      distanceKm: distanceKm,
    );
  }

  static double _rad(double d) => d * math.pi / 180.0;
  static double _deg(double r) => r * 180.0 / math.pi;
}
