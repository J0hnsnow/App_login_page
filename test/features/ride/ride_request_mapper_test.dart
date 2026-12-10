import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_nduthi/features/ride/data/ride_request_mapper.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';

void main() {
  test('maps a server ride document to the domain model', () {
    final request = RideRequestMapper.fromMap(
      id: 'ride-1',
      data: {
        'origin': {
          'latitude': -1.2676,
          'longitude': 36.8064,
          'address': 'Westlands',
        },
        'destination': {
          'latitude': -1.2864,
          'longitude': 36.8233,
          'address': 'CBD',
        },
        'estimate': {
          'distanceKm': 4.2,
          'durationMinutes': 12,
          'fareKes': 447,
        },
        'status': 'accepted',
      },
    );

    expect(request.id, 'ride-1');
    expect(request.origin.name, 'Westlands');
    expect(request.destination.name, 'CBD');
    expect(request.estimate.fareKes, 447);
    expect(request.status, RideRequestStatus.accepted);
  });
}
