import 'package:dio/dio.dart';

// Sprint 1: Add auth token interceptor, refresh token interceptor, and error interceptor.
Dio createDioClient({required final String baseUrl}) {
  final options = BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  final dio = Dio(options);

  // Sprint 1: Add interceptors
  // dio.interceptors.add(AuthInterceptor(tokenStorage: getIt()));
  // dio.interceptors.add(LogInterceptor(responseBody: kDebugMode));

  return dio;
}
