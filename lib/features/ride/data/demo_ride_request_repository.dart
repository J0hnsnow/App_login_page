import 'dart:async';

import 'package:flutter_nduthi/features/ride/domain/place.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_estimate.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_request.dart';
import 'package:flutter_nduthi/features/ride/domain/ride_repositories.dart';

class DemoRideRequestRepository implements RideRequestRepository {
  final Map<String, StreamController<RideRequest>> _controllers = {};
  final Map<String, List<Timer>> _timers = {};
  int _sequence = 0;

  @override
  Future<RideRequest> create({
    required Place origin,
    required Place destination,
    required RideEstimate estimate,
  }) async {
    final id = 'ride-${++_sequence}';
    final request = RideRequest(
      id: id,
      origin: origin,
      destination: destination,
      estimate: estimate,
      status: RideRequestStatus.requested,
    );
    final controller = StreamController<RideRequest>.broadcast();
    _controllers[id] = controller;
    controller.add(request);
    _scheduleTransitions(id, request);
    return request;
  }

  @override
  Stream<RideRequest> watch(String requestId) {
    final controller = _controllers[requestId];
    if (controller == null) {
      throw StateError('Unknown ride request: $requestId');
    }
    return controller.stream;
  }

  @override
  Future<void> cancel(String requestId) async {
    for (final timer in _timers.remove(requestId) ?? const <Timer>[]) {
      timer.cancel();
    }
    final controller = _controllers[requestId];
    final current = await controller?.stream.first;
    if (controller != null && current != null) {
      controller.add(current.copyWith(status: RideRequestStatus.cancelled));
    }
  }

  void _scheduleTransitions(String id, RideRequest request) {
    final statuses = [
      (Duration(seconds: 2), RideRequestStatus.accepted),
      (Duration(seconds: 5), RideRequestStatus.enRoute),
      (Duration(seconds: 8), RideRequestStatus.arrived),
      (Duration(seconds: 12), RideRequestStatus.completed),
    ];
    final timers = <Timer>[];
    for (final transition in statuses) {
      timers.add(Timer(transition.$1, () {
        final controller = _controllers[id];
        if (controller == null || controller.isClosed) {
          return;
        }
        controller.add(request.copyWith(status: transition.$2));
      }));
    }
    _timers[id] = timers;
  }

  Future<void> dispose() async {
    for (final timers in _timers.values) {
      for (final timer in timers) {
        timer.cancel();
      }
    }
    for (final controller in _controllers.values) {
      await controller.close();
    }
  }
}
