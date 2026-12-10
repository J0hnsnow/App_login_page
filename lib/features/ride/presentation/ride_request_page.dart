import 'package:flutter/material.dart';
import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';
import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';
import 'package:flutter_nduthi/features/ride/presentation/ride_request_controller.dart';
import 'package:flutter_nduthi/features/ride/ride_services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RideRequestPage extends StatefulWidget {
  const RideRequestPage({
    super.key,
    required this.services,
  });

  final RideServices services;

  @override
  State<RideRequestPage> createState() => _RideRequestPageState();
}

class _RideRequestPageState extends State<RideRequestPage> {
  late final RideRequestController _controller;
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  GoogleMapController? _mapController;
  _SearchTarget _searchTarget = _SearchTarget.origin;

  @override
  void initState() {
    super.initState();
    _controller = RideRequestController(
      locationRepository: widget.services.locationRepository,
      placeRepository: widget.services.placeRepository,
      routeRepository: widget.services.routeRepository,
      rideRequestRepository: widget.services.rideRequestRepository,
    );
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _mapController?.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectPlace(Place place) async {
    if (_searchTarget == _SearchTarget.origin) {
      await _controller.selectOrigin(place);
      _originController.text = place.name;
    } else {
      await _controller.selectDestination(place);
      _destinationController.text = place.name;
    }
    _fitRoute();
  }

  void _setPoint(LatLng point) {
    final place = Place(
      id: 'map-${point.latitude}-${point.longitude}',
      name: 'Selected point',
      address: '${point.latitude.toStringAsFixed(5)}, '
          '${point.longitude.toStringAsFixed(5)}',
      position: GeoPoint(
        latitude: point.latitude,
        longitude: point.longitude,
      ),
    );

    if (_controller.origin == null) {
      _controller.setOrigin(place);
      _originController.text = place.address;
    } else {
      _controller.setDestination(place);
      _destinationController.text = place.address;
    }
    _fitRoute();
  }

  Future<void> _useCurrentLocation() async {
    await _controller.useCurrentLocation();
    final origin = _controller.origin;
    if (origin != null) {
      _originController.text = origin.name;
      await _mapController?.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(
            origin.position.latitude,
            origin.position.longitude,
          ),
        ),
      );
    }
  }

  void _fitRoute() {
    final points = _controller.routePoints;
    if (points.length < 2 || _mapController == null) {
      return;
    }

    var southwest = points.first;
    var northeast = points.first;
    for (final point in points.skip(1)) {
      southwest = GeoPoint(
        latitude: point.latitude < southwest.latitude
            ? point.latitude
            : southwest.latitude,
        longitude: point.longitude < southwest.longitude
            ? point.longitude
            : southwest.longitude,
      );
      northeast = GeoPoint(
        latitude: point.latitude > northeast.latitude
            ? point.latitude
            : northeast.latitude,
        longitude: point.longitude > northeast.longitude
            ? point.longitude
            : northeast.longitude,
      );
    }

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            southwest.latitude,
            southwest.longitude,
          ),
          northeast: LatLng(
            northeast.latitude,
            northeast.longitude,
          ),
        ),
        80,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final origin = _controller.origin;
        final destination = _controller.destination;
        final request = _controller.request;
        return Scaffold(
          appBar: AppBar(title: const Text('Order a Nduthi')),
          body: Column(
            children: [
              Expanded(
                flex: 3,
                child: GoogleMap(
                  initialCameraPosition: const CameraPosition(
                    target: LatLng(-1.286389, 36.817223),
                    zoom: 12,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  onLongPress: _setPoint,
                  markers: {
                    if (origin != null)
                      Marker(
                        markerId: const MarkerId('origin'),
                        position: LatLng(
                          origin.position.latitude,
                          origin.position.longitude,
                        ),
                        infoWindow: const InfoWindow(title: 'Pickup'),
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueGreen,
                        ),
                      ),
                    if (destination != null)
                      Marker(
                        markerId: const MarkerId('destination'),
                        position: LatLng(
                          destination.position.latitude,
                          destination.position.longitude,
                        ),
                        infoWindow: const InfoWindow(title: 'Destination'),
                      ),
                  },
                  polylines: {
                    if (_controller.routePoints.length >= 2)
                      Polyline(
                        polylineId: const PolylineId('route'),
                        width: 6,
                        color: Theme.of(context).colorScheme.primary,
                        points: _controller.routePoints
                            .map(
                              (point) => LatLng(
                                point.latitude,
                                point.longitude,
                              ),
                            )
                            .toList(growable: false),
                      ),
                  },
                ),
              ),
              Expanded(
                flex: 4,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SearchField(
                        controller: _originController,
                        label: 'Pickup',
                        onTap: () {
                          _searchTarget = _SearchTarget.origin;
                        },
                        onChanged: _controller.searchPlaces,
                        suffix: IconButton(
                          onPressed: _controller.isLoading
                              ? null
                              : _useCurrentLocation,
                          tooltip: 'Use current location',
                          icon: const Icon(Icons.my_location),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SearchField(
                        controller: _destinationController,
                        label: 'Destination',
                        onTap: () {
                          _searchTarget = _SearchTarget.destination;
                        },
                        onChanged: _controller.searchPlaces,
                      ),
                      if (_controller.suggestions.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ..._controller.suggestions.take(5).map(
                          (place) => ListTile(
                            dense: true,
                            leading: const Icon(Icons.place_outlined),
                            title: Text(place.name),
                            subtitle: Text(
                              place.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _selectPlace(place),
                          ),
                        ),
                      ],
                      if (_controller.estimate != null) ...[
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _Metric(
                                  label: 'Fare',
                                  value:
                                      'KES ${_controller.estimate!.fareKes}',
                                ),
                                _Metric(
                                  label: 'Distance',
                                  value:
                                      '${_controller.estimate!.distanceKm.toStringAsFixed(1)} km',
                                ),
                                _Metric(
                                  label: 'ETA',
                                  value:
                                      '${_controller.estimate!.durationMinutes} min',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (_controller.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _controller.errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      if (request != null) ...[
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  _statusLabel(request.status),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                if (request.status ==
                                    RideRequestStatus.requested)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: LinearProgressIndicator(),
                                  ),
                                if (request.status ==
                                    RideRequestStatus.requested)
                                  TextButton(
                                    onPressed: _controller.cancelRide,
                                    child: const Text('Cancel ride'),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _controller.isLoading
                              ? null
                              : _controller.requestRide,
                          child: _controller.isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Request Nduthi'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _statusLabel(RideRequestStatus status) {
    return switch (status) {
      RideRequestStatus.requested => 'Finding a rider...',
      RideRequestStatus.accepted => 'Rider accepted your trip',
      RideRequestStatus.enRoute => 'Rider is on the way',
      RideRequestStatus.arrived => 'Rider has arrived',
      RideRequestStatus.completed => 'Ride completed',
      RideRequestStatus.cancelled => 'Ride cancelled',
    };
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.label,
    required this.onTap,
    required this.onChanged,
    this.suffix,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onTap;
  final ValueChanged<String> onChanged;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onTap: onTap,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: suffix,
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(label),
      ],
    );
  }
}

enum _SearchTarget { origin, destination }
