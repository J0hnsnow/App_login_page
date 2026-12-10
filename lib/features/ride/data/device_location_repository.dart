import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';
import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_exception.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_repositories.dart';
import 'package:location/location.dart';

class DeviceLocationRepository implements LocationRepository {
  DeviceLocationRepository({Location? location})
    : _location = location ?? Location();

  final Location _location;

  @override
  Future<Place> getCurrentLocation() async {
    var permission = await _location.hasPermission();
    if (permission == PermissionStatus.denied) {
      permission = await _location.requestPermission();
    }
    if (permission != PermissionStatus.granted &&
        permission != PermissionStatus.grantedLimited) {
      throw const RideException(
        'Location permission is required to use your current position.',
      );
    }

    final serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled && !await _location.requestService()) {
      throw const RideException('Turn on location services to continue.');
    }

    final data = await _location.getLocation();
    return Place(
      id: 'current-location',
      name: 'Current location',
      address: 'Your current location',
      position: GeoPoint(
        latitude: data.latitude,
        longitude: data.longitude,
      ),
    );
  }
}
