import 'package:flutter_nduthi/features/ride/domain/geo_point.dart';

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.address,
    required this.position,
  });

  final String id;
  final String name;
  final String address;
  final GeoPoint position;
}
