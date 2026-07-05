import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_bloc.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_event.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_state.dart';
import 'package:smartway/features/navigation/models/navigation_session_model.dart';
import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';

// ─── Fixtures ─────────────────────────────────────────────────────────────────

const _origin = NavigationNode(
  id: 'node-001',
  nodeType: 'entrance',
  label: 'Main Entrance',
  lat: 32.0734,
  lng: 34.7921,
  isOrigin: true,
  isAccessible: true,
);

const _destination = Poi(
  id: 'poi-001',
  venueId: 'venue-001',
  floorId: 'floor-001',
  name: 'Coffee Corner',
  nameI18n: {},
  category: PoiCategory.food,
  location: LatLng(32.0738, 34.7925),
  metadata: {},
  isSearchable: true,
  isPromoted: false,
  sortOrder: 1,
);

const _route = RouteResult(
  fromNodeId: 'node-001',
  toNodeId: 'node-002',
  distanceMeters: 120.0,
  path: [
    RouteWaypoint(lat: 32.0734, lng: 34.7921),
    RouteWaypoint(lat: 32.0738, lng: 34.7925),
  ],
);

const _floorName = 'Ground Floor';

const _startEvent = NavigationSessionStartRequested(
  origin: _origin,
  destination: _destination,
  route: _route,
  floorName: _floorName,
);

// ─── Tests ────────────────────────────────────────────────────────────────────

void main() {
  NavigationSessionBloc buildBloc() => NavigationSessionBloc();

  group('NavigationSessionBloc', () {
    test('initial state is NavigationSessionIdle', () {
      expect(buildBloc().state, isA<NavigationSessionIdle>());
    });

    group('NavigationSessionStartRequested', () {
      blocTest<NavigationSessionBloc, NavigationSessionState>(
        'emits NavigationSessionActive with correct session data',
        build: buildBloc,
        act: (bloc) => bloc.add(_startEvent),
        expect: () => [
          isA<NavigationSessionActive>().having(
            (s) => s.session.destination.name,
            'destination name',
            'Coffee Corner',
          ),
        ],
      );

      blocTest<NavigationSessionBloc, NavigationSessionState>(
        'active session has correct floor name',
        build: buildBloc,
        act: (bloc) => bloc.add(_startEvent),
        expect: () => [
          isA<NavigationSessionActive>().having(
            (s) => s.session.floorName,
            'floorName',
            _floorName,
          ),
        ],
      );

      blocTest<NavigationSessionBloc, NavigationSessionState>(
        'formattedDistance formats metres correctly for 120 m',
        build: buildBloc,
        act: (bloc) => bloc.add(_startEvent),
        expect: () => [
          isA<NavigationSessionActive>().having(
            (s) => s.session.formattedDistance,
            'formattedDistance',
            '120 m',
          ),
        ],
      );

      blocTest<NavigationSessionBloc, NavigationSessionState>(
        'formattedDistance formats kilometres correctly for ≥1000 m',
        build: buildBloc,
        act: (bloc) => bloc.add(
          const NavigationSessionStartRequested(
            origin: _origin,
            destination: _destination,
            route: RouteResult(
              fromNodeId: 'node-001',
              toNodeId: 'node-002',
              distanceMeters: 1500.0,
              path: [RouteWaypoint(lat: 32.0734, lng: 34.7921)],
            ),
            floorName: _floorName,
          ),
        ),
        expect: () => [
          isA<NavigationSessionActive>().having(
            (s) => s.session.formattedDistance,
            'formattedDistance',
            '1.5 km',
          ),
        ],
      );

      blocTest<NavigationSessionBloc, NavigationSessionState>(
        'estimatedMinutes is 2 for 120 m (120 / 84 ≈ 1.43 → ceil → 2)',
        build: buildBloc,
        act: (bloc) => bloc.add(_startEvent),
        expect: () => [
          isA<NavigationSessionActive>().having(
            (s) => s.session.estimatedMinutes,
            'estimatedMinutes',
            2,
          ),
        ],
      );
    });

    group('NavigationSessionCancelRequested', () {
      blocTest<NavigationSessionBloc, NavigationSessionState>(
        'transitions Active → Idle',
        build: buildBloc,
        act: (bloc) async {
          bloc.add(_startEvent);
          await Future<void>.delayed(Duration.zero);
          bloc.add(const NavigationSessionCancelRequested());
        },
        expect: () => [
          isA<NavigationSessionActive>(),
          isA<NavigationSessionIdle>(),
        ],
      );

      blocTest<NavigationSessionBloc, NavigationSessionState>(
        'emits nothing when already Idle',
        build: buildBloc,
        act: (bloc) => bloc.add(const NavigationSessionCancelRequested()),
        expect: () => <NavigationSessionState>[],
      );
    });

    group('state properties', () {
      test('NavigationSessionActive.isActive returns true', () {
        const state = NavigationSessionActive(
          session: NavigationSession(
            origin: _origin,
            destination: _destination,
            route: _route,
            floorName: _floorName,
            startedAt: _fixedDate,
          ),
        );
        expect(state.isActive, isTrue);
      });

      test('NavigationSessionIdle.isActive returns false', () {
        expect(const NavigationSessionIdle().isActive, isFalse);
      });

      test('NavigationSessionCompleted carries session data', () {
        const session = NavigationSession(
          origin: _origin,
          destination: _destination,
          route: _route,
          floorName: _floorName,
          startedAt: _fixedDate,
        );
        const state = NavigationSessionCompleted(session: session);
        expect(state.session.destination.name, 'Coffee Corner');
        expect(state.isActive, isFalse);
      });
    });
  });
}

// Fixed date avoids flaky equality checks on startedAt
const _fixedDate = _EpochDate();

class _EpochDate implements DateTime {
  const _EpochDate();

  @override
  bool operator ==(Object other) => other is DateTime;

  @override
  int get hashCode => 0;

  // Dart DateTime members delegated to a real instance for completeness
  static final _d = DateTime.utc(2026, 7, 5);
  @override
  bool isAfter(DateTime other) => _d.isAfter(other);
  @override
  bool isBefore(DateTime other) => _d.isBefore(other);
  @override
  bool isAtSameMomentAs(DateTime other) => _d.isAtSameMomentAs(other);
  @override
  DateTime add(Duration duration) => _d.add(duration);
  @override
  DateTime subtract(Duration duration) => _d.subtract(duration);
  @override
  Duration difference(DateTime other) => _d.difference(other);
  @override
  int get year => _d.year;
  @override
  int get month => _d.month;
  @override
  int get day => _d.day;
  @override
  int get hour => _d.hour;
  @override
  int get minute => _d.minute;
  @override
  int get second => _d.second;
  @override
  int get millisecond => _d.millisecond;
  @override
  int get microsecond => _d.microsecond;
  @override
  int get weekday => _d.weekday;
  @override
  int get millisecondsSinceEpoch => _d.millisecondsSinceEpoch;
  @override
  int get microsecondsSinceEpoch => _d.microsecondsSinceEpoch;
  @override
  bool get isUtc => _d.isUtc;
  @override
  String get timeZoneName => _d.timeZoneName;
  @override
  Duration get timeZoneOffset => _d.timeZoneOffset;
  @override
  String toIso8601String() => _d.toIso8601String();
  @override
  String toString() => _d.toString();
  @override
  DateTime toLocal() => _d.toLocal();
  @override
  DateTime toUtc() => _d.toUtc();
  @override
  int compareTo(DateTime other) => _d.compareTo(other);
}
