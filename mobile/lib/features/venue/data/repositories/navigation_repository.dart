import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';

abstract class NavigationRepository {
  Future<List<NavigationNode>> getOriginNodes(String floorId);
  Future<RouteResult> getRoute(
    String floorId,
    String fromNodeId,
    String toNodeId,
  );
}
