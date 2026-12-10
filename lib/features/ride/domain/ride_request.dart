import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_estimate.dart';

enum RideRequestStatus {
  requested,
  accepted,
  enRoute,
  arrived,
  completed,
  cancelled,
}

class RideRequest {
  const RideRequest({
    required this.id,
    required this.origin,
    required this.destination,
    required this.estimate,
    required this.status,
  });

  final String id;
  final Place origin;
  final Place destination;
  final RideEstimate estimate;
  final RideRequestStatus status;

  RideRequest copyWith({RideRequestStatus? status}) {
    return RideRequest(
      id: id,
      origin: origin,
      destination: destination,
      estimate: estimate,
      status: status ?? this.status,
    );
  }
}
