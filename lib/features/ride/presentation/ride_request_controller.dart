import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_nduthi/features/ride/domain/fare_calculator.dart';
import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';
import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_estimate.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_exception.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_repositories.dart';

class RideRequestController extends ChangeNotifier {
  RideRequestController({
    required LocationRepository locationRepository,
    required PlaceRepository placeRepository,
    required RouteRepository routeRepository,
    required RideRequestRepository rideRequestRepository,
    FareCalculator fareCalculator = const FareCalculator(),
  }) : _locationRepository = locationRepository,
       _placeRepository = placeRepository,
       _routeRepository = routeRepository,
       _rideRequestRepository = rideRequestRepository,
       _fareCalculator = fareCalculator;

  final LocationRepository _locationRepository;
  final PlaceRepository _placeRepository;
  final RouteRepository _routeRepository;
  final RideRequestRepository _rideRequestRepository;
  final FareCalculator _fareCalculator;

  Place? _origin;
  Place? _destination;
  RideEstimate? _estimate;
  List<GeoPoint> _routePoints = const [];
  List<Place> _suggestions = const [];
  RideRequest? _request;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<RideRequest>? _requestSubscription;

  Place? get origin => _origin;
  Place? get destination => _destination;
  RideEstimate? get estimate => _estimate;
  List<GeoPoint> get routePoints => _routePoints;
  List<Place> get suggestions => _suggestions;
  RideRequest? get request => _request;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> useCurrentLocation() async {
    await _run(() async {
      final place = await _locationRepository.getCurrentLocation();
      _origin = place;
      _suggestions = const [];
      await _calculateEstimate();
    });
  }

  Future<void> searchPlaces(String query) async {
    if (query.trim().length < 3) {
      _suggestions = const [];
      notifyListeners();
      return;
    }

    await _run(() async {
      _suggestions = await _placeRepository.search(query.trim());
    });
  }

  Future<void> selectOrigin(Place place) async {
    await _run(() async {
      _origin = await _placeRepository.resolve(place.id);
      _suggestions = const [];
      await _calculateEstimate();
    });
  }

  Future<void> selectDestination(Place place) async {
    await _run(() async {
      _destination = await _placeRepository.resolve(place.id);
      _suggestions = const [];
      await _calculateEstimate();
    });
  }

  void setOrigin(Place place) {
    _origin = place;
    _suggestions = const [];
    notifyListeners();
    _calculateEstimateWithoutLoading();
  }

  void setDestination(Place place) {
    _destination = place;
    _suggestions = const [];
    notifyListeners();
    _calculateEstimateWithoutLoading();
  }

  Future<void> requestRide() async {
    await _run(() async {
      final origin = _origin;
      final destination = _destination;
      final estimate = _estimate;
      if (origin == null || destination == null || estimate == null) {
        throw const RideException(
          'Choose an origin and destination before requesting a ride.',
        );
      }

      final request = await _rideRequestRepository.create(
        origin: origin,
        destination: destination,
        estimate: estimate,
      );
      _request = request;
      await _requestSubscription?.cancel();
      _requestSubscription = _rideRequestRepository
          .watch(request.id)
          .listen((updatedRequest) {
            _request = updatedRequest;
            notifyListeners();
          });
    });
  }

  Future<void> cancelRide() async {
    final request = _request;
    if (request == null) {
      return;
    }

    await _run(() async {
      await _rideRequestRepository.cancel(request.id);
    });
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _calculateEstimate() async {
    final origin = _origin;
    final destination = _destination;
    if (origin == null || destination == null) {
      _estimate = null;
      _routePoints = const [];
      return;
    }

    final route = await _routeRepository.getRoute(
      origin: origin.position,
      destination: destination.position,
    );
    _routePoints = route.points;
    _estimate = _fareCalculator.calculate(
      distanceKm: route.distanceKm,
      durationMinutes: route.durationMinutes,
    );
  }

  void _calculateEstimateWithoutLoading() {
    _calculateEstimate().then((_) {
      notifyListeners();
    }).onError((error, stackTrace) {
      if (error is RideException) {
        _errorMessage = error.message;
      } else {
        _errorMessage = 'Unable to calculate the ride estimate.';
      }
      notifyListeners();
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
    } on RideException catch (error) {
      _errorMessage = error.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _requestSubscription?.cancel();
    super.dispose();
  }
}
