import 'dart:convert';

import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';
import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_exception.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_repositories.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:http/http.dart' as http;

class GoogleMapsApi implements PlaceRepository, RouteRepository {
  GoogleMapsApi({
    required this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;

  Uri _uri(String path, Map<String, String> query) {
    if (apiKey.isEmpty) {
      throw const RideException(
        'Google Maps API key is not configured for this build.',
      );
    }
    return Uri.https(
      'maps.googleapis.com',
      path,
      {...query, 'key': apiKey},
    );
  }

  @override
  Future<List<Place>> search(String query) async {
    final response = await _client.get(
      _uri('/maps/api/place/autocomplete/json', {'input': query}),
    );
    final body = _decode(response);
    final predictions = body['predictions'] as List<dynamic>? ?? [];
    return predictions.whereType<Map<String, dynamic>>().map((prediction) {
      final structured = prediction['structured_formatting']
          as Map<String, dynamic>?;
      return Place(
        id: prediction['place_id'] as String,
        name: structured?['main_text'] as String? ??
            prediction['description'] as String,
        address: prediction['description'] as String,
        position: const GeoPoint(latitude: 0, longitude: 0),
      );
    }).toList(growable: false);
  }

  @override
  Future<Place> resolve(String placeId) async {
    final response = await _client.get(
      _uri('/maps/api/place/details/json', {
        'place_id': placeId,
        'fields': 'place_id,name,formatted_address,geometry',
      }),
    );
    final body = _decode(response);
    final result = body['result'] as Map<String, dynamic>;
    final geometry = result['geometry'] as Map<String, dynamic>;
    final location = geometry['location'] as Map<String, dynamic>;
    return Place(
      id: result['place_id'] as String,
      name: result['name'] as String,
      address: result['formatted_address'] as String,
      position: GeoPoint(
        latitude: (location['lat'] as num).toDouble(),
        longitude: (location['lng'] as num).toDouble(),
      ),
    );
  }

  @override
  Future<RouteResult> getRoute({
    required GeoPoint origin,
    required GeoPoint destination,
  }) async {
    final response = await _client.get(
      _uri('/maps/api/directions/json', {
        'origin': '${origin.latitude},${origin.longitude}',
        'destination': '${destination.latitude},${destination.longitude}',
        'mode': 'driving',
      }),
    );
    final body = _decode(response);
    final routes = body['routes'] as List<dynamic>;
    if (routes.isEmpty) {
      throw const RideException('No route was found for these locations.');
    }

    final route = routes.first as Map<String, dynamic>;
    final legs = route['legs'] as List<dynamic>;
    final leg = legs.first as Map<String, dynamic>;
    final overviewPolyline =
        route['overview_polyline'] as Map<String, dynamic>;
    final encodedPolyline = overviewPolyline['points'] as String;
    final points = PolylinePoints.decodePolyline(encodedPolyline);

    return RouteResult(
      points: points
          .map(
            (point) => GeoPoint(
              latitude: point.latitude,
              longitude: point.longitude,
            ),
          )
          .toList(growable: false),
      distanceKm:
          (leg['distance']['value'] as num).toDouble() / 1000,
      durationMinutes:
          ((leg['duration']['value'] as num) / 60).ceil(),
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const RideException('Google Maps is currently unavailable.');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final status = body['status'] as String?;
    if (status != null && status != 'OK' && status != 'ZERO_RESULTS') {
      throw RideException(
        status == 'REQUEST_DENIED'
            ? 'Google Maps access was denied. Check the API key.'
            : 'Google Maps could not complete the request.',
      );
    }
    return body;
  }
}
