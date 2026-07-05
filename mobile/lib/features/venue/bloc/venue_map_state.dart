import 'package:equatable/equatable.dart';
import 'package:smartway/features/venue/data/models/floor_model.dart';
import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';

enum RouteStatus { idle, selectingOrigin, loadingRoute, routeFound, routeError }

sealed class VenueMapState extends Equatable {
  const VenueMapState();

  @override
  List<Object?> get props => [];
}

final class VenueMapInitial extends VenueMapState {
  const VenueMapInitial();
}

final class VenueMapLoading extends VenueMapState {
  const VenueMapLoading();
}

final class VenueMapLoaded extends VenueMapState {
  const VenueMapLoaded({
    required this.venue,
    required this.floors,
    required this.selectedFloor,
    required this.pois,
    this.selectedPoi,
    this.routeStatus = RouteStatus.idle,
    this.originNodes = const [],
    this.selectedOrigin,
    this.routeDestination,
    this.activeRoute,
    this.routeErrorMessage,
  });

  final Venue venue;
  final List<Floor> floors;
  final Floor selectedFloor;
  final List<Poi> pois;
  final Poi? selectedPoi;
  final RouteStatus routeStatus;
  final List<NavigationNode> originNodes;
  final NavigationNode? selectedOrigin;
  final Poi? routeDestination;
  final RouteResult? activeRoute;
  final String? routeErrorMessage;

  bool get isNavigating => routeStatus != RouteStatus.idle;

  VenueMapLoaded copyWith({
    Venue? venue,
    List<Floor>? floors,
    Floor? selectedFloor,
    List<Poi>? pois,
    Poi? selectedPoi,
    bool clearSelectedPoi = false,
    RouteStatus? routeStatus,
    List<NavigationNode>? originNodes,
    NavigationNode? selectedOrigin,
    bool clearSelectedOrigin = false,
    Poi? routeDestination,
    bool clearRouteDestination = false,
    RouteResult? activeRoute,
    bool clearActiveRoute = false,
    String? routeErrorMessage,
    bool clearRouteErrorMessage = false,
  }) => VenueMapLoaded(
    venue: venue ?? this.venue,
    floors: floors ?? this.floors,
    selectedFloor: selectedFloor ?? this.selectedFloor,
    pois: pois ?? this.pois,
    selectedPoi: clearSelectedPoi ? null : (selectedPoi ?? this.selectedPoi),
    routeStatus: routeStatus ?? this.routeStatus,
    originNodes: originNodes ?? this.originNodes,
    selectedOrigin:
        clearSelectedOrigin ? null : (selectedOrigin ?? this.selectedOrigin),
    routeDestination: clearRouteDestination
        ? null
        : (routeDestination ?? this.routeDestination),
    activeRoute: clearActiveRoute ? null : (activeRoute ?? this.activeRoute),
    routeErrorMessage: clearRouteErrorMessage
        ? null
        : (routeErrorMessage ?? this.routeErrorMessage),
  );

  /// Resets all routing state. If [restorePoi] is true, brings back the
  /// destination POI in the detail sheet (used when cancelling origin selection).
  VenueMapLoaded clearRoute({bool restorePoi = false}) => VenueMapLoaded(
    venue: venue,
    floors: floors,
    selectedFloor: selectedFloor,
    pois: pois,
    selectedPoi: restorePoi ? routeDestination : null,
  );

  @override
  List<Object?> get props => [
    venue,
    floors,
    selectedFloor,
    pois,
    selectedPoi,
    routeStatus,
    originNodes,
    selectedOrigin,
    routeDestination,
    activeRoute,
    routeErrorMessage,
  ];
}

final class VenueMapError extends VenueMapState {
  const VenueMapError({required this.message, required this.code});

  final String message;
  final String code;

  @override
  List<Object?> get props => [message, code];
}
