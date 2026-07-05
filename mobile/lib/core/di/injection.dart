import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:smartway/core/constants/api_constants.dart';
import 'package:smartway/core/network/dio_client.dart';
import 'package:smartway/features/venue/data/repositories/navigation_repository.dart';
import 'package:smartway/features/venue/data/repositories/navigation_repository_impl.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository_impl.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerSingleton<Dio>(createDioClient(baseUrl: ApiConstants.baseUrl));

  getIt.registerSingleton<VenueRepository>(
    VenueRepositoryImpl(dio: getIt<Dio>()),
  );

  getIt.registerSingleton<NavigationRepository>(
    NavigationRepositoryImpl(dio: getIt<Dio>()),
  );
}
