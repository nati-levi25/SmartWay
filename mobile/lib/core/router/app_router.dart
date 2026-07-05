import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smartway/core/di/injection.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_bloc.dart';
import 'package:smartway/features/venue/bloc/venue_map_bloc.dart';
import 'package:smartway/features/venue/data/repositories/navigation_repository.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository.dart';
import 'package:smartway/features/venue/ui/screens/venue_list_screen.dart';
import 'package:smartway/features/venue/ui/screens/venue_map_screen.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const venueMapPattern = '/venues/:venueId/map';
  static String venueMap(String venueId) => '/venues/$venueId/map';
}

abstract final class AppRouter {
  static final router = GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (final context, final state) => const VenueListScreen(),
      ),
      GoRoute(
        path: AppRoutes.venueMapPattern,
        builder: (final context, final state) {
          final venueId = state.pathParameters['venueId']!;
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => VenueMapBloc(
                  venueRepository: getIt<VenueRepository>(),
                  navigationRepository: getIt<NavigationRepository>(),
                ),
              ),
              BlocProvider(create: (_) => NavigationSessionBloc()),
            ],
            child: VenueMapScreen(venueId: venueId),
          );
        },
      ),
    ],
  );
}
