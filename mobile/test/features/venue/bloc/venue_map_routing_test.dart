import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smartway/features/venue/bloc/venue_map_bloc.dart';
import 'package:smartway/features/venue/bloc/venue_map_event.dart';
import 'package:smartway/features/venue/bloc/venue_map_state.dart';
import 'package:smartway/features/venue/data/models/floor_model.dart';
import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';
import 'package:smartway/features/venue/data/repositories/navigation_repository.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository.dart';

class _MockVenueRepository extends Mock implements VenueRepository {}

class _MockNavigationRepository extends Mock implements NavigationRepository {}

const _venueId = 'b1e7f3a2-0001-4e2a-9b3c-f8d2a5c7e901';
const _floorId = 'c2f8a4b1-0002-4f3b-8c4d-a9e1b6d8f012';
const _navNodeId = 'nav-node-001';

const _venue = Venue(
  id: _venueId,
  name: 'NaviSmart Demo Mall',
  type: 'mall',
  address: VenueAddress(
    street: '5 Rothschild Blvd',
    city: 'Tel Aviv',
    country: 'IL',
  ),
  timezone: 'Asia/Jerusalem',
  isActive: true,
);

const _groundFloor = Floor(
  id: _floorId,
  venueId: _venueId,
  level: 0,
  name: 'Ground Floor',
  nameI18n: {},
  isActive: true,
  sortOrder: 0,
);

const _poi = Poi(
  id: 'poi-001',
  venueId: _venueId,
  floorId: _floorId,
  name: 'Coffee Corner',
  nameI18n: {},
  category: PoiCategory.food,
  location: LatLng(32.07338, 34.7921),
  metadata: {},
  isSearchable: true,
  isPromoted: false,
  sortOrder: 1,
  navigationNodeId: _navNodeId,
);

const _originNode = NavigationNode(
  id: 'origin-node-001',
  nodeType: 'entrance',
  label: 'Main Entrance',
  lat: 32.07300,
  lng: 34.79200,
  isOrigin: true,
  isAccessible: true,
);

final _route = RouteResult(
  fromNodeId: _originNode.id,
  toNodeId: _navNodeId,
  distanceMeters: 120,
  path: [
    const RouteWaypoint(lat: 32.07300, lng: 34.79200),
    const RouteWaypoint(lat: 32.07320, lng: 34.79210),
    const RouteWaypoint(lat: 32.07338, lng: 34.79210),
  ],
);

VenueMapLoaded _loadedState({Poi? selectedPoi}) => const VenueMapLoaded(
  venue: _venue,
  floors: [_groundFloor],
  selectedFloor: _groundFloor,
  pois: [_poi],
).copyWith(selectedPoi: selectedPoi);

void main() {
  late _MockVenueRepository venueRepo;
  late _MockNavigationRepository navRepo;

  setUp(() {
    venueRepo = _MockVenueRepository();
    navRepo = _MockNavigationRepository();
  });

  VenueMapBloc buildBloc() => VenueMapBloc(
    venueRepository: venueRepo,
    navigationRepository: navRepo,
  );

  group('VenueMapBloc routing', () {
    group('VenueMapNavigationStarted', () {
      blocTest<VenueMapBloc, VenueMapState>(
        'emits selectingOrigin immediately then updates with loaded origin nodes',
        setUp: () {
          when(
            () => navRepo.getOriginNodes(_floorId),
          ).thenAnswer((_) async => [_originNode]);
        },
        build: buildBloc,
        seed: () => _loadedState(selectedPoi: _poi),
        act: (bloc) => bloc.add(
          const VenueMapNavigationStarted(destinationPoi: _poi),
        ),
        expect: () => [
          isA<VenueMapLoaded>()
              .having(
                (s) => s.routeStatus,
                'status is selectingOrigin',
                RouteStatus.selectingOrigin,
              )
              .having((s) => s.originNodes, 'no nodes yet', isEmpty)
              .having(
                (s) => s.routeDestination?.id,
                'destination set',
                'poi-001',
              )
              .having((s) => s.selectedPoi, 'poi cleared', isNull),
          isA<VenueMapLoaded>()
              .having(
                (s) => s.routeStatus,
                'still selectingOrigin',
                RouteStatus.selectingOrigin,
              )
              .having(
                (s) => s.originNodes.length,
                'nodes loaded',
                1,
              )
              .having(
                (s) => s.originNodes.first.label,
                'node label',
                'Main Entrance',
              ),
        ],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'stays in selectingOrigin with empty list when origin load fails',
        setUp: () {
          when(
            () => navRepo.getOriginNodes(_floorId),
          ).thenThrow(Exception('network error'));
        },
        build: buildBloc,
        seed: () => _loadedState(selectedPoi: _poi),
        act: (bloc) => bloc.add(
          const VenueMapNavigationStarted(destinationPoi: _poi),
        ),
        expect: () => [
          isA<VenueMapLoaded>()
              .having(
                (s) => s.routeStatus,
                'status',
                RouteStatus.selectingOrigin,
              )
              .having((s) => s.originNodes, 'nodes empty', isEmpty),
          // no second emit — error is swallowed, stays selectingOrigin
        ],
      );
    });

    group('VenueMapOriginSelected', () {
      blocTest<VenueMapBloc, VenueMapState>(
        'emits loadingRoute then routeFound with active route',
        setUp: () {
          when(
            () => navRepo.getRoute(_floorId, _originNode.id, _navNodeId),
          ).thenAnswer((_) async => _route);
        },
        build: buildBloc,
        seed: () => const VenueMapLoaded(
          venue: _venue,
          floors: [_groundFloor],
          selectedFloor: _groundFloor,
          pois: [_poi],
          routeStatus: RouteStatus.selectingOrigin,
          originNodes: [_originNode],
          routeDestination: _poi,
        ),
        act: (bloc) =>
            bloc.add(const VenueMapOriginSelected(origin: _originNode)),
        expect: () => [
          isA<VenueMapLoaded>()
              .having(
                (s) => s.routeStatus,
                'loading',
                RouteStatus.loadingRoute,
              )
              .having(
                (s) => s.selectedOrigin?.id,
                'origin set',
                _originNode.id,
              ),
          isA<VenueMapLoaded>()
              .having((s) => s.routeStatus, 'found', RouteStatus.routeFound)
              .having(
                (s) => s.activeRoute?.distanceMeters,
                'distance',
                120.0,
              )
              .having(
                (s) => s.activeRoute?.path.length,
                'path length',
                3,
              ),
        ],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'emits loadingRoute then routeError when route API fails',
        setUp: () {
          when(
            () => navRepo.getRoute(any(), any(), any()),
          ).thenThrow(Exception('no path'));
        },
        build: buildBloc,
        seed: () => const VenueMapLoaded(
          venue: _venue,
          floors: [_groundFloor],
          selectedFloor: _groundFloor,
          pois: [_poi],
          routeStatus: RouteStatus.selectingOrigin,
          originNodes: [_originNode],
          routeDestination: _poi,
        ),
        act: (bloc) =>
            bloc.add(const VenueMapOriginSelected(origin: _originNode)),
        expect: () => [
          isA<VenueMapLoaded>().having(
            (s) => s.routeStatus,
            'loading',
            RouteStatus.loadingRoute,
          ),
          isA<VenueMapLoaded>()
              .having((s) => s.routeStatus, 'error', RouteStatus.routeError)
              .having(
                (s) => s.routeErrorMessage,
                'has error message',
                isNotNull,
              )
              .having((s) => s.activeRoute, 'no route', isNull),
        ],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'does nothing when destination has no navigationNodeId',
        setUp: () {},
        build: buildBloc,
        seed: () => const VenueMapLoaded(
          venue: _venue,
          floors: [_groundFloor],
          selectedFloor: _groundFloor,
          pois: [_poi],
          routeStatus: RouteStatus.selectingOrigin,
          originNodes: [_originNode],
          // routeDestination has no navigationNodeId
          routeDestination: Poi(
            id: 'poi-no-nav',
            venueId: _venueId,
            floorId: _floorId,
            name: 'No Nav Node',
            nameI18n: {},
            category: PoiCategory.store,
            location: LatLng(0, 0),
            metadata: {},
            isSearchable: true,
            isPromoted: false,
            sortOrder: 1,
          ),
        ),
        act: (bloc) =>
            bloc.add(const VenueMapOriginSelected(origin: _originNode)),
        expect: () => [],
      );
    });

    group('VenueMapRouteCleared', () {
      blocTest<VenueMapBloc, VenueMapState>(
        'from selectingOrigin: returns to idle and restores destination POI',
        build: buildBloc,
        seed: () => const VenueMapLoaded(
          venue: _venue,
          floors: [_groundFloor],
          selectedFloor: _groundFloor,
          pois: [_poi],
          routeStatus: RouteStatus.selectingOrigin,
          originNodes: [_originNode],
          routeDestination: _poi,
        ),
        act: (bloc) => bloc.add(const VenueMapRouteCleared()),
        expect: () => [
          isA<VenueMapLoaded>()
              .having((s) => s.routeStatus, 'idle', RouteStatus.idle)
              .having(
                (s) => s.selectedPoi?.id,
                'destination poi restored',
                'poi-001',
              )
              .having((s) => s.routeDestination, 'destination cleared', isNull)
              .having((s) => s.originNodes, 'nodes cleared', isEmpty),
        ],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'from routeFound: returns to idle with no selected POI',
        build: buildBloc,
        seed: () => VenueMapLoaded(
          venue: _venue,
          floors: const [_groundFloor],
          selectedFloor: _groundFloor,
          pois: const [_poi],
          routeStatus: RouteStatus.routeFound,
          originNodes: const [_originNode],
          selectedOrigin: _originNode,
          routeDestination: _poi,
          activeRoute: _route,
        ),
        act: (bloc) => bloc.add(const VenueMapRouteCleared()),
        expect: () => [
          isA<VenueMapLoaded>()
              .having((s) => s.routeStatus, 'idle', RouteStatus.idle)
              .having((s) => s.selectedPoi, 'no poi selected', isNull)
              .having((s) => s.activeRoute, 'route cleared', isNull),
        ],
      );
    });

    group('VenueMapPoiSelected during navigation', () {
      blocTest<VenueMapBloc, VenueMapState>(
        'is ignored when routeStatus is not idle',
        build: buildBloc,
        seed: () => const VenueMapLoaded(
          venue: _venue,
          floors: [_groundFloor],
          selectedFloor: _groundFloor,
          pois: [_poi],
          routeStatus: RouteStatus.selectingOrigin,
          routeDestination: _poi,
        ),
        act: (bloc) => bloc.add(const VenueMapPoiSelected(poi: _poi)),
        expect: () => [],
      );
    });

    group('VenueMapRouteRetried', () {
      blocTest<VenueMapBloc, VenueMapState>(
        'from routeError with valid origin + destination: emits loadingRoute then routeFound',
        setUp: () {
          when(
            () => navRepo.getRoute(_floorId, _originNode.id, _navNodeId),
          ).thenAnswer((_) async => _route);
        },
        build: buildBloc,
        seed: () => VenueMapLoaded(
          venue: _venue,
          floors: const [_groundFloor],
          selectedFloor: _groundFloor,
          pois: const [_poi],
          routeStatus: RouteStatus.routeError,
          selectedOrigin: _originNode,
          routeDestination: _poi,
          routeErrorMessage: 'previous error',
        ),
        act: (bloc) => bloc.add(const VenueMapRouteRetried()),
        expect: () => [
          isA<VenueMapLoaded>()
              .having(
                (s) => s.routeStatus,
                'loading',
                RouteStatus.loadingRoute,
              )
              .having((s) => s.routeErrorMessage, 'error cleared', isNull),
          isA<VenueMapLoaded>()
              .having((s) => s.routeStatus, 'found', RouteStatus.routeFound)
              .having(
                (s) => s.activeRoute?.distanceMeters,
                'distance',
                120.0,
              ),
        ],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'from routeError: emits loadingRoute then routeError again when retry fails',
        setUp: () {
          when(
            () => navRepo.getRoute(any(), any(), any()),
          ).thenThrow(Exception('still no path'));
        },
        build: buildBloc,
        seed: () => VenueMapLoaded(
          venue: _venue,
          floors: const [_groundFloor],
          selectedFloor: _groundFloor,
          pois: const [_poi],
          routeStatus: RouteStatus.routeError,
          selectedOrigin: _originNode,
          routeDestination: _poi,
          routeErrorMessage: 'previous error',
        ),
        act: (bloc) => bloc.add(const VenueMapRouteRetried()),
        expect: () => [
          isA<VenueMapLoaded>().having(
            (s) => s.routeStatus,
            'loading',
            RouteStatus.loadingRoute,
          ),
          isA<VenueMapLoaded>()
              .having((s) => s.routeStatus, 'error again', RouteStatus.routeError)
              .having((s) => s.routeErrorMessage, 'has message', isNotNull)
              .having((s) => s.activeRoute, 'no route', isNull),
        ],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'is ignored when routeStatus is not routeError',
        build: buildBloc,
        seed: _loadedState,
        act: (bloc) => bloc.add(const VenueMapRouteRetried()),
        expect: () => [],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'is ignored when selectedOrigin is missing',
        build: buildBloc,
        seed: () => const VenueMapLoaded(
          venue: _venue,
          floors: [_groundFloor],
          selectedFloor: _groundFloor,
          pois: [_poi],
          routeStatus: RouteStatus.routeError,
          routeErrorMessage: 'some error',
          // no selectedOrigin, no routeDestination
        ),
        act: (bloc) => bloc.add(const VenueMapRouteRetried()),
        expect: () => [],
      );
    });
  });
}
