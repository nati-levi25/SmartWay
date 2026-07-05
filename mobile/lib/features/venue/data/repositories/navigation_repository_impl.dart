import 'package:dio/dio.dart';
import 'package:smartway/core/constants/api_constants.dart';
import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';
import 'package:smartway/features/venue/data/repositories/navigation_repository.dart';

class NavigationRepositoryImpl implements NavigationRepository {
  const NavigationRepositoryImpl({required this._dio});

  final Dio _dio;

  @override
  Future<List<NavigationNode>> getOriginNodes(String floorId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.originNodesByFloor(floorId),
    );
    final data = response.data!['data'] as List<dynamic>;
    return data
        .map((e) => NavigationNode.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<RouteResult> getRoute(
    String floorId,
    String fromNodeId,
    String toNodeId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.routeByFloor(floorId),
      queryParameters: {'fromNodeId': fromNodeId, 'toNodeId': toNodeId},
    );
    return RouteResult.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }
}
