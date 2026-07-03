import 'package:equatable/equatable.dart';

class Venue extends Equatable {
  const Venue({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.timezone,
    this.bounds,
    required this.isActive,
  });

  factory Venue.fromJson(Map<String, dynamic> json) => Venue(
    id: json['id'] as String,
    name: json['name'] as String,
    type: json['type'] as String,
    address: VenueAddress.fromJson(json['address'] as Map<String, dynamic>),
    timezone: json['timezone'] as String,
    bounds: json['bounds'] != null
        ? VenueBounds.fromJson(json['bounds'] as Map<String, dynamic>)
        : null,
    isActive: json['isActive'] as bool,
  );

  final String id;
  final String name;
  final String type;
  final VenueAddress address;
  final String timezone;
  final VenueBounds? bounds;
  final bool isActive;

  @override
  List<Object?> get props => [id, name, type, isActive];
}

class VenueAddress extends Equatable {
  const VenueAddress({
    required this.street,
    required this.city,
    required this.country,
    this.postalCode,
  });

  factory VenueAddress.fromJson(Map<String, dynamic> json) => VenueAddress(
    street: (json['street'] as String?) ?? '',
    city: (json['city'] as String?) ?? '',
    country: (json['country'] as String?) ?? '',
    postalCode: json['postalCode'] as String?,
  );

  final String street;
  final String city;
  final String country;
  final String? postalCode;

  @override
  List<Object?> get props => [street, city, country, postalCode];
}

class VenueBounds extends Equatable {
  const VenueBounds({
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
  });

  factory VenueBounds.fromJson(Map<String, dynamic> json) {
    final coords = (json['coordinates'] as List<dynamic>)[0] as List<dynamic>;
    double minLat = double.infinity;
    double maxLat = double.negativeInfinity;
    double minLng = double.infinity;
    double maxLng = double.negativeInfinity;

    for (final point in coords) {
      final p = point as List<dynamic>;
      final lng = (p[0] as num).toDouble();
      final lat = (p[1] as num).toDouble();
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lng < minLng) minLng = lng;
      if (lng > maxLng) maxLng = lng;
    }

    return VenueBounds(
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      maxLng: maxLng,
    );
  }

  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  double get centerLat => (minLat + maxLat) / 2;
  double get centerLng => (minLng + maxLng) / 2;

  @override
  List<Object?> get props => [minLat, maxLat, minLng, maxLng];
}
