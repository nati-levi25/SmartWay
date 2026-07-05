import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum PoiCategory {
  store,
  restroom,
  elevator,
  stair,
  exit,
  entrance,
  info,
  parking,
  food,
  medical,
  atm,
  prayerRoom,
  other;

  static PoiCategory fromString(String value) => switch (value) {
    'store' => PoiCategory.store,
    'restroom' => PoiCategory.restroom,
    'elevator' => PoiCategory.elevator,
    'stair' => PoiCategory.stair,
    'exit' => PoiCategory.exit,
    'entrance' => PoiCategory.entrance,
    'info' => PoiCategory.info,
    'parking' => PoiCategory.parking,
    'food' => PoiCategory.food,
    'medical' => PoiCategory.medical,
    'atm' => PoiCategory.atm,
    'prayer_room' => PoiCategory.prayerRoom,
    _ => PoiCategory.other,
  };
}

class Poi extends Equatable {
  const Poi({
    required this.id,
    required this.venueId,
    required this.floorId,
    required this.name,
    required this.nameI18n,
    required this.category,
    required this.location,
    required this.metadata,
    required this.isSearchable,
    required this.isPromoted,
    required this.sortOrder,
    this.navigationNodeId,
  });

  factory Poi.fromJson(Map<String, dynamic> json) {
    final locationJson = json['location'] as Map<String, dynamic>;
    final coords = locationJson['coordinates'] as List<dynamic>;
    final lng = (coords[0] as num).toDouble();
    final lat = (coords[1] as num).toDouble();

    return Poi(
      id: json['id'] as String,
      venueId: json['venueId'] as String,
      floorId: json['floorId'] as String,
      name: json['name'] as String,
      nameI18n: Map<String, String>.from(
        (json['nameI18n'] as Map<String, dynamic>?)?.map(
              (k, v) => MapEntry(k, v as String),
            ) ??
            {},
      ),
      category: PoiCategory.fromString(json['category'] as String),
      location: LatLng(lat, lng),
      metadata: Map<String, dynamic>.from(
        (json['metadata'] as Map<String, dynamic>?) ?? {},
      ),
      isSearchable: json['isSearchable'] as bool,
      isPromoted: json['isPromoted'] as bool,
      sortOrder: (json['sortOrder'] as num).toInt(),
      navigationNodeId: json['navigationNodeId'] as String?,
    );
  }

  final String id;
  final String venueId;
  final String floorId;
  final String name;
  final Map<String, String> nameI18n;
  final PoiCategory category;
  final LatLng location;
  final Map<String, dynamic> metadata;
  final bool isSearchable;
  final bool isPromoted;
  final int sortOrder;
  final String? navigationNodeId;

  String? get phone => metadata['phone'] as String?;
  String? get openingHours => metadata['openingHours'] as String?;

  @override
  List<Object?> get props => [id, venueId, floorId, name, category, sortOrder];
}
