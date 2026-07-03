import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smartway/app.dart';
import 'package:smartway/core/di/injection.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository.dart';

class _MockVenueRepository extends Mock implements VenueRepository {}

void main() {
  setUp(() {
    if (GetIt.instance.isRegistered<VenueRepository>()) {
      GetIt.instance.unregister<VenueRepository>();
    }
    getIt.registerSingleton<VenueRepository>(_MockVenueRepository());
    when(() => getIt<VenueRepository>().getVenues()).thenAnswer(
      (_) async => const [
        Venue(
          id: 'test-id',
          name: 'NaviSmart Demo Mall',
          type: 'mall',
          address: VenueAddress(
            street: '5 Rothschild Blvd',
            city: 'Tel Aviv',
            country: 'IL',
          ),
          timezone: 'Asia/Jerusalem',
          isActive: true,
        ),
      ],
    );
  });

  tearDown(() {
    if (GetIt.instance.isRegistered<VenueRepository>()) {
      GetIt.instance.unregister<VenueRepository>();
    }
  });

  testWidgets('NaviSmartApp renders venue list screen', (
    final WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NaviSmartApp());
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
