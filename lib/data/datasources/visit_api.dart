import 'dart:async';
import 'dart:math';

import '../../models/visit.dart';

abstract interface class VisitApi {
  Future<void> upload(Visit visit);
}

class FakeVisitApi implements VisitApi {
  FakeVisitApi({
    this.failureRate = .4,
    this.responseLossRate = .05,
    this.latency = const Duration(milliseconds: 500),
    this.offline = false,
    Random? random,
  }) : _random = random ?? Random();
  final double failureRate;
  final double responseLossRate;
  final Duration latency;
  bool offline;
  final Random _random;
  final Map<String, Visit> server = {};
  @override
  Future<void> upload(Visit v) async {
    await Future<void>.delayed(latency);
    if (offline || _random.nextDouble() < failureRate) {
      throw Exception('Upload unavailable');
    }
    // The server may commit the id before the client loses its response.
    server.putIfAbsent(v.id, () => v);
    if (_random.nextDouble() < responseLossRate) {
      throw TimeoutException('Server accepted visit but response was lost');
    }
  }
}
