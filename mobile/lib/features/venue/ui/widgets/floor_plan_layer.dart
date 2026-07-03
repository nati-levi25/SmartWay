import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:smartway/features/venue/data/models/floor_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';

class FloorPlanLayer extends StatelessWidget {
  const FloorPlanLayer({
    super.key,
    required this.floor,
    required this.venueBounds,
    required this.apiBaseUrl,
  });

  final Floor floor;
  final VenueBounds venueBounds;
  final String apiBaseUrl;

  @override
  Widget build(BuildContext context) {
    final planUrl = floor.floorPlanUrl;
    if (planUrl == null) return const SizedBox.shrink();

    final camera = MapCamera.of(context);

    final sw = camera.latLngToScreenPoint(
      LatLng(venueBounds.minLat, venueBounds.minLng),
    );
    final ne = camera.latLngToScreenPoint(
      LatLng(venueBounds.maxLat, venueBounds.maxLng),
    );

    final left = sw.x;
    final top = ne.y;
    final width = ne.x - sw.x;
    final height = sw.y - ne.y;

    if (width <= 0 || height <= 0) return const SizedBox.shrink();

    final fullUrl = planUrl.startsWith('http')
        ? planUrl
        : '$apiBaseUrl$planUrl';

    return Stack(
      children: [
        Positioned(
          left: left,
          top: top,
          width: width,
          height: height,
          child: Opacity(
            opacity: 0.88,
            child: SvgPicture.network(
              fullUrl,
              fit: BoxFit.fill,
              placeholderBuilder: (_) => const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}
