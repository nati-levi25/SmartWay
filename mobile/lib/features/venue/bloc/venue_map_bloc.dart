import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartway/features/venue/bloc/venue_map_event.dart';
import 'package:smartway/features/venue/bloc/venue_map_state.dart';
import 'package:smartway/features/venue/data/repositories/navigation_repository.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository_impl.dart';

class VenueMapBloc extends Bloc<VenueMapEvent, VenueMapState> {
  VenueMapBloc({
    required this._venueRepository,
    required this._navigationRepository,
  }) : super(const VenueMapInitial()) {
    on<VenueMapLoadRequested>(_onLoadRequested);
    on<VenueMapFloorSelected>(_onFloorSelected);
    on<VenueMapPoiSelected>(_onPoiSelected);
    on<VenueMapPoiDeselected>(_onPoiDeselected);
    on<VenueMapNavigationStarted>(_onNavigationStarted);
    on<VenueMapOriginSelected>(_onOriginSelected);
    on<VenueMapRouteCleared>(_onRouteCleared);
    on<VenueMapRouteRetried>(_onRouteRetried);
  }

  final VenueRepository _venueRepository;
  final NavigationRepository _navigationRepository;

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

    // Clear route and poi selection when switching floors
    emit(
      current.clearRoute().copyWith(
        selectedFloor: event.floor,
        pois: [],
      ),
    );

    try {
      final pois = await _venueRepository.getPois(event.floor.id);
      final s = state;
      if (s is! VenueMapLoaded) return;
      emit(s.copyWith(selectedFloor: event.floor, pois: pois));
    } catch (e) {
      final s = state;
      if (s is! VenueMapLoaded) return;
      emit(s.copyWith(selectedFloor: event.floor, pois: []));
    }
  }

  void _onPoiSelected(VenueMapPoiSelected event, Emitter<VenueMapState> emit) {
    final current = state;
    if (current is! VenueMapLoaded) return;
    if (current.isNavigating) return;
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

  Future<void> _onNavigationStarted(
    VenueMapNavigationStarted event,
    Emitter<VenueMapState> emit,
  ) async {
    final current = state;
    if (current is! VenueMapLoaded) return;

    emit(
      current.copyWith(
        routeStatus: RouteStatus.selectingOrigin,
        routeDestination: event.destinationPoi,
        originNodes: [],
        clearSelectedPoi: true,
        clearSelectedOrigin: true,
        clearActiveRoute: true,
        clearRouteErrorMessage: true,
      ),
    );

    try {
      final nodes = await _navigationRepository.getOriginNodes(
        current.selectedFloor.id,
      );
      final s = state;
      if (s is! VenueMapLoaded ||
          s.routeStatus != RouteStatus.selectingOrigin) {
        return;
      }
      emit(s.copyWith(originNodes: nodes));
    } catch (_) {
      // Keep selectingOrigin state with empty list — UI shows "no origins" message
    }
  }

  Future<void> _onOriginSelected(
    VenueMapOriginSelected event,
    Emitter<VenueMapState> emit,
  ) async {
    final current = state;
    if (current is! VenueMapLoaded) return;
    final destination = current.routeDestination;
    if (destination == null || destination.navigationNodeId == null) return;

    emit(
      current.copyWith(
        routeStatus: RouteStatus.loadingRoute,
        selectedOrigin: event.origin,
      ),
    );

    try {
      final route = await _navigationRepository.getRoute(
        current.selectedFloor.id,
        event.origin.id,
        destination.navigationNodeId!,
      );
      final s = state;
      if (s is! VenueMapLoaded) return;
      emit(
        s.copyWith(routeStatus: RouteStatus.routeFound, activeRoute: route),
      );
    } on DioException catch (e) {
      final s = state;
      if (s is! VenueMapLoaded) return;
      final apiException = e.toApiException();
      emit(
        s.copyWith(
          routeStatus: RouteStatus.routeError,
          routeErrorMessage: apiException.message,
          clearActiveRoute: true,
        ),
      );
    } catch (e) {
      final s = state;
      if (s is! VenueMapLoaded) return;
      emit(
        s.copyWith(
          routeStatus: RouteStatus.routeError,
          routeErrorMessage: e.toString(),
          clearActiveRoute: true,
        ),
      );
    }
  }

  void _onRouteCleared(
    VenueMapRouteCleared event,
    Emitter<VenueMapState> emit,
  ) {
    final current = state;
    if (current is! VenueMapLoaded) return;
    // Restore the destination POI detail sheet only when cancelling origin selection
    final restorePoi = current.routeStatus == RouteStatus.selectingOrigin;
    emit(current.clearRoute(restorePoi: restorePoi));
  }

  Future<void> _onRouteRetried(
    VenueMapRouteRetried event,
    Emitter<VenueMapState> emit,
  ) async {
    final current = state;
    if (current is! VenueMapLoaded) return;
    if (current.routeStatus != RouteStatus.routeError) return;
    final origin = current.selectedOrigin;
    final destination = current.routeDestination;
    if (origin == null ||
        destination == null ||
        destination.navigationNodeId == null) {
      return;
    }

    emit(
      current.copyWith(
        routeStatus: RouteStatus.loadingRoute,
        clearRouteErrorMessage: true,
      ),
    );

    try {
      final route = await _navigationRepository.getRoute(
        current.selectedFloor.id,
        origin.id,
        destination.navigationNodeId!,
      );
      final s = state;
      if (s is! VenueMapLoaded) return;
      emit(
        s.copyWith(routeStatus: RouteStatus.routeFound, activeRoute: route),
      );
    } on DioException catch (e) {
      final s = state;
      if (s is! VenueMapLoaded) return;
      final apiException = e.toApiException();
      emit(
        s.copyWith(
          routeStatus: RouteStatus.routeError,
          routeErrorMessage: apiException.message,
          clearActiveRoute: true,
        ),
      );
    } catch (e) {
      final s = state;
      if (s is! VenueMapLoaded) return;
      emit(
        s.copyWith(
          routeStatus: RouteStatus.routeError,
          routeErrorMessage: e.toString(),
          clearActiveRoute: true,
        ),
      );
    }
  }
}
