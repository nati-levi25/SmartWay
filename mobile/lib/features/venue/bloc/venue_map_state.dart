import 'package:equatable/equatable.dart';
import 'package:smartway/features/venue/data/models/floor_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';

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
  });

  final Venue venue;
  final List<Floor> floors;
  final Floor selectedFloor;
  final List<Poi> pois;
  final Poi? selectedPoi;

  VenueMapLoaded copyWith({
    Venue? venue,
    List<Floor>? floors,
    Floor? selectedFloor,
    List<Poi>? pois,
    Poi? selectedPoi,
    bool clearSelectedPoi = false,
  }) => VenueMapLoaded(
    venue: venue ?? this.venue,
    floors: floors ?? this.floors,
    selectedFloor: selectedFloor ?? this.selectedFloor,
    pois: pois ?? this.pois,
    selectedPoi: clearSelectedPoi ? null : (selectedPoi ?? this.selectedPoi),
  );

  @override
  List<Object?> get props => [venue, floors, selectedFloor, pois, selectedPoi];
}

final class VenueMapError extends VenueMapState {
  const VenueMapError({required this.message, required this.code});

  final String message;
  final String code;

  @override
  List<Object?> get props => [message, code];
}
