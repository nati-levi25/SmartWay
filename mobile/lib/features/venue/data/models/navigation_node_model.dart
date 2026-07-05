import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class NavigationNode extends Equatable {
  const NavigationNode({
    required this.id,
    required this.nodeType,
    this.poiId,
    required this.label,
    required this.lat,
    required this.lng,
    required this.isOrigin,
    required this.isAccessible,
  });

  factory NavigationNode.fromJson(Map<String, dynamic> json) => NavigationNode(
    id: json['id'] as String,
    nodeType: json['nodeType'] as String,
    poiId: json['poiId'] as String?,
    label: (json['label'] as String?) ?? json['nodeType'] as String,
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
    isOrigin: json['isOrigin'] as bool,
    isAccessible: json['isAccessible'] as bool,
  );

  final String id;
  final String nodeType;
  final String? poiId;
  final String label;
  final double lat;
  final double lng;
  final bool isOrigin;
  final bool isAccessible;

  LatLng get location => LatLng(lat, lng);

  @override
  List<Object?> get props => [id];
}
