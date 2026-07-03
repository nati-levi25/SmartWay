import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:smartway/core/constants/api_constants.dart';
import 'package:smartway/features/venue/bloc/venue_map_bloc.dart';
import 'package:smartway/features/venue/bloc/venue_map_event.dart';
import 'package:smartway/features/venue/bloc/venue_map_state.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';
import 'package:smartway/features/venue/ui/widgets/floor_plan_layer.dart';
import 'package:smartway/features/venue/ui/widgets/floor_selector_bar.dart';
import 'package:smartway/features/venue/ui/widgets/poi_bottom_sheet.dart';

class VenueMapScreen extends StatefulWidget {
  const VenueMapScreen({super.key, required this.venueId});

  final String venueId;

  @override
  State<VenueMapScreen> createState() => _VenueMapScreenState();
}

class _VenueMapScreenState extends State<VenueMapScreen> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    context.read<VenueMapBloc>().add(
      VenueMapLoadRequested(venueId: widget.venueId),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VenueMapBloc, VenueMapState>(
      builder: (context, state) => switch (state) {
        VenueMapInitial() || VenueMapLoading() => const _LoadingView(),
        VenueMapError(:final message) => _ErrorView(message: message),
        VenueMapLoaded() => _MapView(
          state: state,
          mapController: _mapController,
        ),
      },
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView({required this.state, required this.mapController});

  final VenueMapLoaded state;
  final MapController mapController;

  @override
  Widget build(BuildContext context) {
    final center = _venueCenter(state.venue.bounds);

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 18.5,
              minZoom: 15.0,
              maxZoom: 21.0,
              onTap: (_, __) {
                context.read<VenueMapBloc>().add(const VenueMapPoiDeselected());
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app.smartway.mobile',
              ),
              if (state.selectedFloor.floorPlanUrl != null &&
                  state.venue.bounds != null)
                FloorPlanLayer(
                  floor: state.selectedFloor,
                  venueBounds: state.venue.bounds!,
                  apiBaseUrl: ApiConstants.baseUrl,
                ),
              MarkerLayer(markers: _buildMarkers(context, state.pois)),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          _TopBar(venueName: state.venue.name),
          if (state.venue.bounds != null && state.floors.length > 1)
            Positioned(
              right: 12,
              bottom: state.selectedPoi != null ? 220 : 100,
              child: FloorSelectorBar(
                floors: state.floors,
                selectedFloor: state.selectedFloor,
                onFloorSelected: (floor) {
                  context.read<VenueMapBloc>().add(
                    VenueMapFloorSelected(floor: floor),
                  );
                },
              ),
            ),
          if (state.selectedPoi != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PoiBottomSheet(
                poi: state.selectedPoi!,
                onDismiss: () {
                  context.read<VenueMapBloc>().add(
                    const VenueMapPoiDeselected(),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  List<Marker> _buildMarkers(BuildContext context, List<Poi> pois) => pois
      .map(
        (poi) => Marker(
          point: poi.location,
          width: 36,
          height: 36,
          child: GestureDetector(
            onTap: () {
              context.read<VenueMapBloc>().add(VenueMapPoiSelected(poi: poi));
            },
            child: _PoiMarker(poi: poi),
          ),
        ),
      )
      .toList();

  LatLng _venueCenter(VenueBounds? bounds) {
    if (bounds == null) return const LatLng(32.07401, 34.7921);
    return LatLng(bounds.centerLat, bounds.centerLng);
  }
}

class _PoiMarker extends StatelessWidget {
  const _PoiMarker({required this.poi});

  final Poi poi;

  @override
  Widget build(BuildContext context) {
    final color = _colorForCategory(poi.category);
    final icon = _iconForCategory(poi.category);

    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }

  Color _colorForCategory(PoiCategory cat) => switch (cat) {
    PoiCategory.food => Colors.green.shade600,
    PoiCategory.store => Colors.blue.shade600,
    PoiCategory.restroom => Colors.teal.shade600,
    PoiCategory.elevator => Colors.purple.shade600,
    PoiCategory.stair => Colors.blueGrey.shade600,
    PoiCategory.exit || PoiCategory.entrance => Colors.orange.shade700,
    PoiCategory.info => Colors.blue.shade800,
    PoiCategory.parking => Colors.indigo.shade700,
    PoiCategory.medical => Colors.red.shade600,
    PoiCategory.atm => Colors.teal.shade700,
    _ => Colors.grey.shade600,
  };

  IconData _iconForCategory(PoiCategory cat) => switch (cat) {
    PoiCategory.food => Icons.local_cafe,
    PoiCategory.store => Icons.shopping_bag,
    PoiCategory.restroom => Icons.wc,
    PoiCategory.elevator => Icons.elevator,
    PoiCategory.stair => Icons.stairs,
    PoiCategory.exit || PoiCategory.entrance => Icons.door_front_door,
    PoiCategory.info => Icons.info,
    PoiCategory.parking => Icons.local_parking,
    PoiCategory.medical => Icons.local_pharmacy,
    PoiCategory.atm => Icons.atm,
    _ => Icons.place,
  };
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.venueName});

  final String venueName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              if (Navigator.of(context).canPop())
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    venueName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load venue',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
