import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_nduthi/features/ride/data/google_maps_api.dart';
import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('maps place autocomplete response to place suggestions', () async {
    final api = GoogleMapsApi(
      apiKey: 'test-key',
      client: MockClient((request) async {
        expect(request.url.host, 'maps.googleapis.com');
        expect(request.url.queryParameters['key'], 'test-key');
        expect(request.url.queryParameters['input'], 'West');
        return http.Response(
          jsonEncode({
            'status': 'OK',
            'predictions': [
              {
                'place_id': 'place-1',
                'description': 'Westlands, Nairobi',
                'structured_formatting': {'main_text': 'Westlands'},
              },
            ],
          }),
          200,
        );
      }),
    );

    final places = await api.search('West');

    expect(places, hasLength(1));
    expect(places.first.id, 'place-1');
    expect(places.first.name, 'Westlands');
    expect(places.first.address, 'Westlands, Nairobi');
  });

  test('maps directions response to route metrics and points', () async {
    final api = GoogleMapsApi(
      apiKey: 'test-key',
      client: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'status': 'OK',
            'routes': [
              {
                'overview_polyline': {
                  'points':
                      '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
                },
                'legs': [
                  {
                    'distance': {'value': 4200},
                    'duration': {'value': 720},
                  },
                ],
              },
            ],
          }),
          200,
        );
      }),
    );

    final route = await api.getRoute(
      origin: const GeoPoint(latitude: -1.2676, longitude: 36.8064),
      destination: const GeoPoint(latitude: -1.2864, longitude: 36.8233),
    );

    expect(route.distanceKm, 4.2);
    expect(route.durationMinutes, 12);
    expect(route.points, isNotEmpty);
  });
}
