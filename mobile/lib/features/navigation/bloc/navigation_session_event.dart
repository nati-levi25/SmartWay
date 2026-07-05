import 'package:equatable/equatable.dart';
import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';

sealed class NavigationSessionEvent extends Equatable {
  const NavigationSessionEvent();

  @override
  List<Object?> get props => [];
}

/// Begin a navigation session.
///
/// All session data is supplied up-front so the BLoC has no
/// network dependency and remains trivially testable.
final class NavigationSessionStartRequested extends NavigationSessionEvent {
  const NavigationSessionStartRequested({
    required this.origin,
    required this.destination,
    required this.route,
    required this.floorName,
  });

  final NavigationNode origin;
  final Poi destination;
  final RouteResult route;
  final String floorName;

  @override
  List<Object?> get props => [origin, destination, route, floorName];
}

/// User requested cancellation of the active session.
final class NavigationSessionCancelRequested extends NavigationSessionEvent {
  const NavigationSessionCancelRequested();
}

// ── Reserved for future sprints ───────────────────────────────────────────────
// NavigationSessionCompleteRequested  — arrives at destination
// NavigationSessionPauseRequested     — app backgrounded
// NavigationSessionResumeRequested    — app foregrounded
// NavigationPositionUpdated           — from PositioningService
// NavigationRerouteRequested          — user deviated from path
