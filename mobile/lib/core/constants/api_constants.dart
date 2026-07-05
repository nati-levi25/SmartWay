abstract final class ApiConstants {
  static const String _devBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3001/api/v1',
  );

  static const String baseUrl = _devBaseUrl;

  static const String venues = '/venues';
  static String venueById(String id) => '/venues/$id';
  static String floorsByVenue(String venueId) => '/venues/$venueId/floors';
  static String floorById(String id) => '/floors/$id';
  static String poisByFloor(String floorId) => '/floors/$floorId/pois';
  static String poiById(String id) => '/pois/$id';
  static String originNodesByFloor(String floorId) =>
      '/floors/$floorId/origin-nodes';
  static String routeByFloor(String floorId) => '/floors/$floorId/route';
}
