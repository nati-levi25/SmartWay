import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class RouteWaypoint extends Equatable {
  const RouteWaypoint({required this.lat, required this.lng});

  factory RouteWaypoint.fromJson(Map<String, dynamic> json) => RouteWaypoint(
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
  );

  final double lat;
  final double lng;

  LatLng get location => LatLng(lat, lng);

  @override
  List<Object?> get props => [lat, lng];
}

class RouteResult extends Equatable {
  const RouteResult({
    required this.fromNodeId,
    required this.toNodeId,
    required this.distanceMeters,
    required this.path,
  });

  factory RouteResult.fromJson(Map<String, dynamic> json) => RouteResult(
    fromNodeId: json['fromNodeId'] as String,
    toNodeId: json['toNodeId'] as String,
    distanceMeters: (json['distanceMeters'] as num).toDouble(),
    path: (json['path'] as List<dynamic>)
        .map((e) => RouteWaypoint.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  final String fromNodeId;
  final String toNodeId;
  final double distanceMeters;
  final List<RouteWaypoint> path;

  // Estimated walking time at 1.4 m/s ≈ 84 m/min
  int get estimatedMinutes => (distanceMeters / 84).ceil();

  List<LatLng> get latLngs => path.map((w) => w.location).toList();

  @override
  List<Object?> get props => [fromNodeId, toNodeId, distanceMeters];
}
