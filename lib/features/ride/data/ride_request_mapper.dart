import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';
import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_estimate.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_exception.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';

class RideRequestMapper {
  const RideRequestMapper._();

  static RideRequest fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final origin = data['origin'] as Map<String, dynamic>;
    final destination = data['destination'] as Map<String, dynamic>;
    final estimate = data['estimate'] as Map<String, dynamic>;
    final status = _statusFrom(data['status'] as String?);

    return RideRequest(
      id: id,
      origin: _placeFrom('origin', origin),
      destination: _placeFrom('destination', destination),
      estimate: RideEstimate(
        distanceKm: (estimate['distanceKm'] as num).toDouble(),
        durationMinutes: (estimate['durationMinutes'] as num).toInt(),
        fareKes: (estimate['fareKes'] as num).toInt(),
      ),
      status: status,
    );
  }

  static Place _placeFrom(String id, Map<String, dynamic> data) {
    return Place(
      id: id,
      name: data['address'] as String,
      address: data['address'] as String,
      position: GeoPoint(
        latitude: (data['latitude'] as num).toDouble(),
        longitude: (data['longitude'] as num).toDouble(),
      ),
    );
  }

  static RideRequestStatus _statusFrom(String? status) {
    return switch (status) {
      'requested' => RideRequestStatus.requested,
      'accepted' => RideRequestStatus.accepted,
      'enRoute' => RideRequestStatus.enRoute,
      'arrived' => RideRequestStatus.arrived,
      'completed' => RideRequestStatus.completed,
      'cancelled' => RideRequestStatus.cancelled,
      _ => throw const RideException('Ride status is invalid.'),
    };
  }
}
