import 'package:dio/dio.dart';
import 'package:smartway/core/network/api_exception.dart';

Dio createDioClient({required final String baseUrl}) {
  final options = BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
    headers: const {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  final dio = Dio(options);

  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (DioException e, ErrorInterceptorHandler handler) {
        final response = e.response;
        if (response != null) {
          final body = response.data;
          if (body is Map<String, dynamic> && body['error'] != null) {
            final error = body['error'] as Map<String, dynamic>;
            return handler.reject(
              DioException(
                requestOptions: e.requestOptions,
                error: ApiException(
                  code: (error['code'] as String?) ?? 'UNKNOWN',
                  message: (error['message'] as String?) ?? 'Unknown error',
                  statusCode: response.statusCode,
                ),
                response: response,
                type: e.type,
              ),
            );
          }
        }
        handler.next(e);
      },
    ),
  );

  return dio;
}
