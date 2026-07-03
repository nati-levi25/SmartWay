import 'package:smartway/features/venue/data/models/floor_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';

abstract class VenueRepository {
  Future<List<Venue>> getVenues();
  Future<Venue> getVenue(String id);
  Future<List<Floor>> getFloors(String venueId);
  Future<Floor> getFloor(String id);
  Future<List<Poi>> getPois(String floorId);
}
