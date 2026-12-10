import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_nduthi/features/ride/domain/fare_calculator.dart';

void main() {
  test('calculates a fare from base, distance, and duration', () {
    const calculator = FareCalculator();

    final estimate = calculator.calculate(
      distanceKm: 4.2,
      durationMinutes: 12,
    );

    expect(estimate.distanceKm, 4.2);
    expect(estimate.durationMinutes, 12);
    expect(estimate.fareKes, 447);
  });
}
