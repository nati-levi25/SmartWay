import 'package:equatable/equatable.dart';
import 'package:smartway/features/venue/data/models/floor_model.dart';
import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';

sealed class VenueMapEvent extends Equatable {
  const VenueMapEvent();

  @override
  List<Object?> get props => [];
}

final class VenueMapLoadRequested extends VenueMapEvent {
  const VenueMapLoadRequested({required this.venueId});

  final String venueId;

  @override
  List<Object?> get props => [venueId];
}

final class VenueMapFloorSelected extends VenueMapEvent {
  const VenueMapFloorSelected({required this.floor});

  final Floor floor;

  @override
  List<Object?> get props => [floor];
}

final class VenueMapPoiSelected extends VenueMapEvent {
  const VenueMapPoiSelected({required this.poi});

  final Poi poi;

  @override
  List<Object?> get props => [poi];
}

final class VenueMapPoiDeselected extends VenueMapEvent {
  const VenueMapPoiDeselected();
}

final class VenueMapNavigationStarted extends VenueMapEvent {
  const VenueMapNavigationStarted({required this.destinationPoi});

  final Poi destinationPoi;

  @override
  List<Object?> get props => [destinationPoi];
}

final class VenueMapOriginSelected extends VenueMapEvent {
  const VenueMapOriginSelected({required this.origin});

  final NavigationNode origin;

  @override
  List<Object?> get props => [origin];
}

final class VenueMapRouteCleared extends VenueMapEvent {
  const VenueMapRouteCleared();
}

final class VenueMapRouteRetried extends VenueMapEvent {
  const VenueMapRouteRetried();
}
