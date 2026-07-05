import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smartway/features/venue/bloc/venue_map_bloc.dart';
import 'package:smartway/features/venue/bloc/venue_map_event.dart';
import 'package:smartway/features/venue/bloc/venue_map_state.dart';
import 'package:smartway/features/venue/data/models/floor_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';
import 'package:smartway/features/venue/data/repositories/navigation_repository.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository.dart';

class _MockVenueRepository extends Mock implements VenueRepository {}

class _MockNavigationRepository extends Mock implements NavigationRepository {}

const _venueId = 'b1e7f3a2-0001-4e2a-9b3c-f8d2a5c7e901';
const _floorId = 'c2f8a4b1-0002-4f3b-8c4d-a9e1b6d8f012';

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
  floorPlanUrl: '/static/floor-plans/navismart-demo-mall-ground.svg',
  isActive: true,
  sortOrder: 0,
);

const _poi = Poi(
  id: 'poi-001',
  venueId: _venueId,
  floorId: _floorId,
  name: 'Main Entrance',
  nameI18n: {},
  category: PoiCategory.entrance,
  location: LatLng(32.07338, 34.7921),
  metadata: {},
  isSearchable: true,
  isPromoted: false,
  sortOrder: 1,
);

void main() {
  late _MockVenueRepository repository;
  late _MockNavigationRepository navRepository;

  setUp(() {
    repository = _MockVenueRepository();
    navRepository = _MockNavigationRepository();
  });

  VenueMapBloc buildBloc() => VenueMapBloc(
    venueRepository: repository,
    navigationRepository: navRepository,
  );

  group('VenueMapBloc', () {
    test('initial state is VenueMapInitial', () {
      expect(buildBloc().state, isA<VenueMapInitial>());
    });

    group('VenueMapLoadRequested', () {
      blocTest<VenueMapBloc, VenueMapState>(
        'emits [Loading, Loaded] on success',
        setUp: () {
          when(
            () => repository.getVenue(_venueId),
          ).thenAnswer((_) async => _venue);
          when(
            () => repository.getFloors(_venueId),
          ).thenAnswer((_) async => [_groundFloor]);
          when(
            () => repository.getPois(_floorId),
          ).thenAnswer((_) async => [_poi]);
        },
        build: buildBloc,
        act: (bloc) => bloc.add(const VenueMapLoadRequested(venueId: _venueId)),
        expect: () => [
          isA<VenueMapLoading>(),
          isA<VenueMapLoaded>()
              .having((s) => s.venue.name, 'venue name', 'NaviSmart Demo Mall')
              .having((s) => s.floors.length, 'floors count', 1)
              .having((s) => s.pois.length, 'pois count', 1)
              .having((s) => s.selectedFloor.level, 'selected floor level', 0),
        ],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'emits [Loading, Error] when venue not found',
        setUp: () {
          when(
            () => repository.getVenue(_venueId),
          ).thenThrow(Exception('Not found'));
          when(() => repository.getFloors(any())).thenAnswer((_) async => []);
          when(() => repository.getPois(any())).thenAnswer((_) async => []);
        },
        build: buildBloc,
        act: (bloc) => bloc.add(const VenueMapLoadRequested(venueId: _venueId)),
        expect: () => [isA<VenueMapLoading>(), isA<VenueMapError>()],
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'emits [Loading, Error] when venue has no floors',
        setUp: () {
          when(
            () => repository.getVenue(_venueId),
          ).thenAnswer((_) async => _venue);
          when(
            () => repository.getFloors(_venueId),
          ).thenAnswer((_) async => []);
          when(() => repository.getPois(any())).thenAnswer((_) async => []);
        },
        build: buildBloc,
        act: (bloc) => bloc.add(const VenueMapLoadRequested(venueId: _venueId)),
        expect: () => [
          isA<VenueMapLoading>(),
          isA<VenueMapError>().having((s) => s.code, 'error code', 'NO_FLOORS'),
        ],
      );
    });

    group('VenueMapFloorSelected', () {
      const upperFloor = Floor(
        id: 'floor-upper',
        venueId: _venueId,
        level: 1,
        name: 'Level 1',
        nameI18n: {},
        isActive: true,
        sortOrder: 1,
      );

      blocTest<VenueMapBloc, VenueMapState>(
        'switches to selected floor and loads its POIs',
        setUp: () {
          when(
            () => repository.getVenue(_venueId),
          ).thenAnswer((_) async => _venue);
          when(
            () => repository.getFloors(_venueId),
          ).thenAnswer((_) async => [_groundFloor, upperFloor]);
          when(
            () => repository.getPois(_floorId),
          ).thenAnswer((_) async => [_poi]);
          when(
            () => repository.getPois('floor-upper'),
          ).thenAnswer((_) async => []);
        },
        build: buildBloc,
        act: (bloc) async {
          bloc.add(const VenueMapLoadRequested(venueId: _venueId));
          await Future<void>.delayed(Duration.zero);
          bloc.add(const VenueMapFloorSelected(floor: upperFloor));
        },
        expect: () => [
          isA<VenueMapLoading>(),
          isA<VenueMapLoaded>().having(
            (s) => s.selectedFloor.level,
            'ground selected',
            0,
          ),
          // Intermediate and final states are equal (both upper, both []),
          // so BlocBase.emit de-duplicates and only one state is observed.
          isA<VenueMapLoaded>()
              .having((s) => s.selectedFloor.level, 'upper selected', 1)
              .having((s) => s.pois, 'pois empty', isEmpty),
        ],
      );
    });

    group('VenueMapPoiSelected / VenueMapPoiDeselected', () {
      blocTest<VenueMapBloc, VenueMapState>(
        'sets and clears selectedPoi',
        setUp: () {
          when(
            () => repository.getVenue(_venueId),
          ).thenAnswer((_) async => _venue);
          when(
            () => repository.getFloors(_venueId),
          ).thenAnswer((_) async => [_groundFloor]);
          when(
            () => repository.getPois(_floorId),
          ).thenAnswer((_) async => [_poi]);
        },
        build: buildBloc,
        act: (bloc) async {
          bloc.add(const VenueMapLoadRequested(venueId: _venueId));
          await Future<void>.delayed(Duration.zero);
          bloc.add(const VenueMapPoiSelected(poi: _poi));
          bloc.add(const VenueMapPoiDeselected());
        },
        expect: () => [
          isA<VenueMapLoading>(),
          isA<VenueMapLoaded>().having(
            (s) => s.selectedPoi,
            'poi null initially',
            isNull,
          ),
          isA<VenueMapLoaded>().having(
            (s) => s.selectedPoi?.name,
            'poi selected',
            'Main Entrance',
          ),
          isA<VenueMapLoaded>().having(
            (s) => s.selectedPoi,
            'poi cleared',
            isNull,
          ),
        ],
      );
    });
  });
}
