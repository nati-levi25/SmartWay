import 'package:dio/dio.dart';
import 'package:smartway/core/constants/api_constants.dart';
import 'package:smartway/core/network/api_exception.dart';
import 'package:smartway/features/venue/data/models/floor_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';
import 'package:smartway/features/venue/data/repositories/venue_repository.dart';

class VenueRepositoryImpl implements VenueRepository {
  const VenueRepositoryImpl({required Dio dio})
    : _dio = dio; // ignore: prefer_initializing_formals

  final Dio _dio;

  @override
  Future<List<Venue>> getVenues() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiConstants.venues);
    final data = (response.data!['data'] as List<dynamic>);
    return data.map((e) => Venue.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<Venue> getVenue(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.venueById(id),
    );
    return Venue.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<Floor>> getFloors(String venueId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.floorsByVenue(venueId),
    );
    final data = (response.data!['data'] as List<dynamic>);
    return data.map((e) => Floor.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<Floor> getFloor(String id) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.floorById(id),
    );
    return Floor.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<Poi>> getPois(String floorId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.poisByFloor(floorId),
    );
    final data = (response.data!['data'] as List<dynamic>);
    return data.map((e) => Poi.fromJson(e as Map<String, dynamic>)).toList();
  }
}

extension DioExceptionToApi on DioException {
  ApiException toApiException() {
    if (error is ApiException) return error as ApiException;
    return ApiException(
      code: 'NETWORK_ERROR',
      message: message ?? 'Network request failed',
      statusCode: response?.statusCode,
    );
  }
}
