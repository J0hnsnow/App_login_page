import 'dart:async';

import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';
import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_estimate.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_repositories.dart';

const origin = Place(
  id: 'origin',
  name: 'Westlands',
  address: 'Westlands, Nairobi',
  position: GeoPoint(latitude: -1.2676, longitude: 36.8064),
);

const destination = Place(
  id: 'destination',
  name: 'CBD',
  address: 'Central Business District, Nairobi',
  position: GeoPoint(latitude: -1.2864, longitude: 36.8233),
);

class FakeLocationRepository implements LocationRepository {
  Place location = origin;
  int calls = 0;

  @override
  Future<Place> getCurrentLocation() async {
    calls++;
    return location;
  }
}

class FakePlaceRepository implements PlaceRepository {
  List<Place> results = const [origin, destination];
  int searchCalls = 0;
  int resolveCalls = 0;

  @override
  Future<List<Place>> search(String query) async {
    searchCalls++;
    return results;
  }

  @override
  Future<Place> resolve(String placeId) async {
    resolveCalls++;
    return placeId == origin.id ? origin : destination;
  }
}

class FakeRouteRepository implements RouteRepository {
  RouteResult result = const RouteResult(
    points: [
      GeoPoint(latitude: -1.2676, longitude: 36.8064),
      GeoPoint(latitude: -1.2864, longitude: 36.8233),
    ],
    distanceKm: 4.2,
    durationMinutes: 12,
  );
  int calls = 0;

  @override
  Future<RouteResult> getRoute({
    required GeoPoint origin,
    required GeoPoint destination,
  }) async {
    calls++;
    return result;
  }
}

class FakeRideRequestRepository implements RideRequestRepository {
  final Map<String, StreamController<RideRequest>> _controllers = {};
  RideRequest? createdRequest;
  int createCalls = 0;
  int cancelCalls = 0;

  @override
  Future<RideRequest> create({
    required Place origin,
    required Place destination,
    required RideEstimate estimate,
  }) async {
    createCalls++;
    final request = RideRequest(
      id: 'ride-1',
      origin: origin,
      destination: destination,
      estimate: estimate,
      status: RideRequestStatus.requested,
    );
    createdRequest = request;
    _controllers[request.id] = StreamController<RideRequest>.broadcast();
    _controllers[request.id]!.add(request);
    return request;
  }

  @override
  Stream<RideRequest> watch(String requestId) {
    return _controllers[requestId]!.stream;
  }

  @override
  Future<void> cancel(String requestId) async {
    cancelCalls++;
    emit(
      createdRequest!.copyWith(status: RideRequestStatus.cancelled),
    );
  }

  void emit(RideRequest request) {
    _controllers[request.id]!.add(request);
  }

  Future<void> dispose() async {
    for (final controller in _controllers.values) {
      await controller.close();
    }
  }
}
