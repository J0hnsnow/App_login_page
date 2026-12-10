import 'package:flutter_nduthi/features/ride/data/device_location_repository.dart';
import 'package:flutter_nduthi/features/ride/data/firestore_ride_request_repository.dart';
import 'package:flutter_nduthi/features/ride/data/google_maps_api.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_repositories.dart';

class RideServices {
  RideServices({
    LocationRepository? locationRepository,
    GoogleMapsApi? mapsApi,
    RideRequestRepository? rideRequestRepository,
  }) {
    this.locationRepository =
        locationRepository ?? DeviceLocationRepository();
    this.mapsApi =
        mapsApi ??
        GoogleMapsApi(
          apiKey: const String.fromEnvironment('GOOGLE_MAPS_API_KEY'),
        );
    this.rideRequestRepository =
        rideRequestRepository ?? FirestoreRideRequestRepository();
  }

  late final LocationRepository locationRepository;
  late final GoogleMapsApi mapsApi;
  late final RideRequestRepository rideRequestRepository;

  PlaceRepository get placeRepository => mapsApi;
  RouteRepository get routeRepository => mapsApi;
}
