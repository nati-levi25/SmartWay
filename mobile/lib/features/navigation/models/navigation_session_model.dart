import 'package:equatable/equatable.dart';
import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';

/// Immutable snapshot of an active navigation session.
///
/// Carries everything the UI and future positioning layers need.
/// Deliberately does NOT own mutable position — that belongs to
/// a PositioningService introduced in a later sprint.
class NavigationSession extends Equatable {
  const NavigationSession({
    required this.origin,
    required this.destination,
    required this.route,
    required this.floorName,
    required this.startedAt,
  });

  final NavigationNode origin;
  final Poi destination;
  final RouteResult route;
  final String floorName;
  final DateTime startedAt;

  // ── Derived display helpers ───────────────────────────────────────────────

  String get formattedDistance => route.distanceMeters >= 1000
      ? '${(route.distanceMeters / 1000).toStringAsFixed(1)} km'
      : '${route.distanceMeters.round()} m';

  int get estimatedMinutes => route.estimatedMinutes;

  @override
  List<Object?> get props => [
    origin,
    destination,
    route,
    floorName,
    startedAt,
  ];
}
