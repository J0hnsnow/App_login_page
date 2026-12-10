import 'package:flutter_nduthi/features/ride/domain/ride_estimate.dart';

class FareCalculator {
  const FareCalculator({
    this.baseFareKes = 180,
    this.perKilometerKes = 55,
    this.perMinuteKes = 3,
  });

  final int baseFareKes;
  final int perKilometerKes;
  final int perMinuteKes;

  RideEstimate calculate({
    required double distanceKm,
    required int durationMinutes,
  }) {
    final fare = baseFareKes +
        (distanceKm * perKilometerKes).round() +
        (durationMinutes * perMinuteKes);
    return RideEstimate(
      distanceKm: distanceKm,
      durationMinutes: durationMinutes,
      fareKes: fare,
    );
  }
}
