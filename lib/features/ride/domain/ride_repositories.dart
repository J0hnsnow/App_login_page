import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';
import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_estimate.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';

abstract interface class LocationRepository {
  Future<Place> getCurrentLocation();
}

abstract interface class PlaceRepository {
  Future<List<Place>> search(String query);

  Future<Place> resolve(String placeId);
}

abstract interface class RouteRepository {
  Future<RouteResult> getRoute({
    required GeoPoint origin,
    required GeoPoint destination,
  });
}

abstract interface class RideRequestRepository {
  Future<RideRequest> create({
    required Place origin,
    required Place destination,
    required RideEstimate estimate,
  });

  Stream<RideRequest> watch(String requestId);

  Future<void> cancel(String requestId);
}

class RouteResult {
  const RouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
  });

  final List<GeoPoint> points;
  final double distanceKm;
  final int durationMinutes;
}
