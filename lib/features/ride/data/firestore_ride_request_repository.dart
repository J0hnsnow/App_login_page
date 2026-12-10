import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_nduthi/features/ride/data/ride_request_mapper.dart';
import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_estimate.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_exception.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_repositories.dart';

class FirestoreRideRequestRepository implements RideRequestRepository {
  FirestoreRideRequestRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _functions =
           functions ?? FirebaseFunctions.instanceFor(region: 'us-central1');

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  @override
  Future<RideRequest> create({
    required Place origin,
    required Place destination,
    required RideEstimate estimate,
  }) async {
    try {
      final result = await _functions.httpsCallable('requestRide').call({
        'origin': _locationMap(origin),
        'destination': _locationMap(destination),
      });
      final data = result.data as Map<Object?, Object?>;
      final rideId = data['rideId'] as String?;
      if (rideId == null) {
        throw const RideException('Ride request did not return an id.');
      }

      final snapshot = await _firestore.collection('rides').doc(rideId).get();
      if (!snapshot.exists || snapshot.data() == null) {
        throw const RideException('Ride request could not be loaded.');
      }
      return RideRequestMapper.fromMap(
        id: snapshot.id,
        data: snapshot.data()!,
      );
    } on FirebaseFunctionsException catch (error) {
      throw RideException(
        error.message ?? 'Ride request failed. Please try again.',
      );
    }
  }

  @override
  Stream<RideRequest> watch(String requestId) {
    return _firestore.collection('rides').doc(requestId).snapshots().map((
      snapshot,
    ) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw const RideException('Ride request is no longer available.');
      }
      return RideRequestMapper.fromMap(id: snapshot.id, data: data);
    });
  }

  @override
  Future<void> cancel(String requestId) async {
    try {
      await _functions.httpsCallable('cancelRide').call({
        'rideId': requestId,
      });
    } on FirebaseFunctionsException catch (error) {
      throw RideException(
        error.message ?? 'Ride could not be cancelled.',
      );
    }
  }

  Map<String, Object> _locationMap(Place place) {
    return {
      'latitude': place.position.latitude,
      'longitude': place.position.longitude,
      'address': place.address,
    };
  }
}
