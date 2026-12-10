import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';
import 'package:flutter_nduthi/features/ride/presentation/ride_request_controller.dart';

import 'fakes.dart';

void main() {
  late FakeLocationRepository locationRepository;
  late FakePlaceRepository placeRepository;
  late FakeRouteRepository routeRepository;
  late FakeRideRequestRepository rideRequestRepository;
  late RideRequestController controller;

  setUp(() {
    locationRepository = FakeLocationRepository();
    placeRepository = FakePlaceRepository();
    routeRepository = FakeRouteRepository();
    rideRequestRepository = FakeRideRequestRepository();
    controller = RideRequestController(
      locationRepository: locationRepository,
      placeRepository: placeRepository,
      routeRepository: routeRepository,
      rideRequestRepository: rideRequestRepository,
    );
  });

  tearDown(() async {
    controller.dispose();
    await rideRequestRepository.dispose();
  });

  test('loads current location and calculates an estimate', () async {
    await controller.useCurrentLocation();
    await Future<void>.delayed(Duration.zero);

    expect(locationRepository.calls, 1);
    expect(controller.origin, origin);
    expect(controller.estimate, isNull);
    expect(controller.errorMessage, isNull);
  });

  test('selects route points and creates a ride request', () async {
    controller.setOrigin(origin);
    controller.setDestination(destination);
    await Future<void>.delayed(Duration.zero);

    expect(routeRepository.calls, 1);
    expect(controller.estimate?.fareKes, 447);
    expect(controller.routePoints, hasLength(2));

    await controller.requestRide();

    expect(rideRequestRepository.createCalls, 1);
    expect(controller.request?.status, RideRequestStatus.requested);
  });

  test('tracks status updates and cancellation', () async {
    controller.setOrigin(origin);
    controller.setDestination(destination);
    await Future<void>.delayed(Duration.zero);
    await controller.requestRide();

    rideRequestRepository.emit(
      rideRequestRepository.createdRequest!.copyWith(
        status: RideRequestStatus.accepted,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(controller.request?.status, RideRequestStatus.accepted);

    await controller.cancelRide();
    await Future<void>.delayed(Duration.zero);
    expect(rideRequestRepository.cancelCalls, 1);
    expect(controller.request?.status, RideRequestStatus.cancelled);
  });

  test('searches and resolves place selections', () async {
    await controller.searchPlaces('West');
    expect(placeRepository.searchCalls, 1);
    expect(controller.suggestions, hasLength(2));

    await controller.selectOrigin(origin);
    expect(placeRepository.resolveCalls, 1);
    expect(controller.origin, origin);
  });
}
