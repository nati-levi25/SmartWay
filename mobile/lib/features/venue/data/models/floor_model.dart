import 'package:equatable/equatable.dart';

class Floor extends Equatable {
  const Floor({
    required this.id,
    required this.venueId,
    required this.level,
    required this.name,
    required this.nameI18n,
    this.floorPlanUrl,
    required this.isActive,
    required this.sortOrder,
  });

  factory Floor.fromJson(Map<String, dynamic> json) => Floor(
    id: json['id'] as String,
    venueId: json['venueId'] as String,
    level: (json['level'] as num).toInt(),
    name: json['name'] as String,
    nameI18n: Map<String, String>.from(
      (json['nameI18n'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v as String),
          ) ??
          {},
    ),
    floorPlanUrl: json['floorPlanUrl'] as String?,
    isActive: json['isActive'] as bool,
    sortOrder: (json['sortOrder'] as num).toInt(),
  );

  final String id;
  final String venueId;
  final int level;
  final String name;
  final Map<String, String> nameI18n;
  final String? floorPlanUrl;
  final bool isActive;
  final int sortOrder;

  String get displayName => name;

  @override
  List<Object?> get props => [
    id,
    venueId,
    level,
    name,
    floorPlanUrl,
    isActive,
    sortOrder,
  ];
}
