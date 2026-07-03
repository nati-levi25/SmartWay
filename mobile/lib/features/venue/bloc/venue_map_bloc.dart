import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartway/features/venue/bloc/venue_map_event.dart';
import 'package:smartway/features/venue/bloc/venue_map_state.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository_impl.dart';

class VenueMapBloc extends Bloc<VenueMapEvent, VenueMapState> {
  VenueMapBloc({required VenueRepository venueRepository})
    : _venueRepository = venueRepository, // ignore: prefer_initializing_formals
      super(const VenueMapInitial()) {
    on<VenueMapLoadRequested>(_onLoadRequested);
    on<VenueMapFloorSelected>(_onFloorSelected);
    on<VenueMapPoiSelected>(_onPoiSelected);
    on<VenueMapPoiDeselected>(_onPoiDeselected);
  }

  final VenueRepository _venueRepository;

  Future<void> _onLoadRequested(
    VenueMapLoadRequested event,
    Emitter<VenueMapState> emit,
  ) async {
    emit(const VenueMapLoading());
    try {
      final venue = await _venueRepository.getVenue(event.venueId);
      final floors = await _venueRepository.getFloors(event.venueId);

      if (floors.isEmpty) {
        emit(
          const VenueMapError(
            message: 'This venue has no floors configured.',
            code: 'NO_FLOORS',
          ),
        );
        return;
      }

      final groundFloor = floors.firstWhere(
        (f) => f.level == 0,
        orElse: () => floors.first,
      );

      final pois = await _venueRepository.getPois(groundFloor.id);

      emit(
        VenueMapLoaded(
          venue: venue,
          floors: floors,
          selectedFloor: groundFloor,
          pois: pois,
        ),
      );
    } on DioException catch (e) {
      final apiException = e.toApiException();
      emit(
        VenueMapError(message: apiException.message, code: apiException.code),
      );
    } catch (e) {
      emit(VenueMapError(message: e.toString(), code: 'UNKNOWN'));
    }
  }

  Future<void> _onFloorSelected(
    VenueMapFloorSelected event,
    Emitter<VenueMapState> emit,
  ) async {
    final current = state;
    if (current is! VenueMapLoaded) return;

    if (current.selectedFloor.id == event.floor.id) return;

    emit(
      current.copyWith(
        selectedFloor: event.floor,
        pois: [],
        clearSelectedPoi: true,
      ),
    );

    try {
      final pois = await _venueRepository.getPois(event.floor.id);
      emit(
        current.copyWith(
          selectedFloor: event.floor,
          pois: pois,
          clearSelectedPoi: true,
        ),
      );
    } catch (e) {
      emit(
        current.copyWith(
          selectedFloor: event.floor,
          pois: [],
          clearSelectedPoi: true,
        ),
      );
    }
  }

  void _onPoiSelected(VenueMapPoiSelected event, Emitter<VenueMapState> emit) {
    final current = state;
    if (current is! VenueMapLoaded) return;
    emit(current.copyWith(selectedPoi: event.poi));
  }

  void _onPoiDeselected(
    VenueMapPoiDeselected event,
    Emitter<VenueMapState> emit,
  ) {
    final current = state;
    if (current is! VenueMapLoaded) return;
    emit(current.copyWith(clearSelectedPoi: true));
  }
}
