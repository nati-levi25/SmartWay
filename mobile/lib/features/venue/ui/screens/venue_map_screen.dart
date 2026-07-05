import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:smartway/core/constants/api_constants.dart';
import 'package:smartway/core/theme/app_theme.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_bloc.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_event.dart';
import 'package:smartway/features/navigation/bloc/navigation_session_state.dart';
import 'package:smartway/features/navigation/ui/widgets/navigation_banner.dart';
import 'package:smartway/features/venue/bloc/venue_map_bloc.dart';
import 'package:smartway/features/venue/bloc/venue_map_event.dart';
import 'package:smartway/features/venue/bloc/venue_map_state.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';
import 'package:smartway/features/venue/data/models/venue_model.dart';
import 'package:smartway/features/venue/ui/widgets/floor_plan_layer.dart';
import 'package:smartway/features/venue/ui/widgets/floor_selector_bar.dart';
import 'package:smartway/features/venue/ui/widgets/origin_picker_sheet.dart';
import 'package:smartway/features/venue/ui/widgets/poi_bottom_sheet.dart';
import 'package:smartway/features/venue/ui/widgets/route_panel.dart';

class VenueMapScreen extends StatefulWidget {
  const VenueMapScreen({super.key, required this.venueId});

  final String venueId;

  @override
  State<VenueMapScreen> createState() => _VenueMapScreenState();
}

class _VenueMapScreenState extends State<VenueMapScreen>
    with TickerProviderStateMixin {
  late final MapController _mapController;
  AnimationController? _cameraAnim;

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
    _cameraAnim?.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _flyToRoute(RouteResult route) {
    if (route.latLngs.isEmpty) return;

    final bounds = LatLngBounds.fromPoints(route.latLngs);
    final targetCenter = bounds.center;

    // Estimate zoom from the geographic span of the route
    final maxSpan = (bounds.north - bounds.south)
        .clamp(0, double.infinity)
        .compareTo((bounds.east - bounds.west).clamp(0, double.infinity)) > 0
        ? bounds.north - bounds.south
        : bounds.east - bounds.west;

    final targetZoom = (maxSpan < 0.0003
            ? 19.5
            : maxSpan < 0.0008
            ? 19.0
            : maxSpan < 0.0015
            ? 18.5
            : maxSpan < 0.003
            ? 18.0
            : 17.5)
        .clamp(15.0, 21.0);

    final LatLng startCenter;
    final double startZoom;
    try {
      startCenter = _mapController.camera.center;
      startZoom = _mapController.camera.zoom;
    } catch (_) {
      return;
    }

    _cameraAnim?.dispose();
    _cameraAnim = AnimationController(
      duration: const Duration(milliseconds: 720),
      vsync: this,
    );

    final latAnim = Tween<double>(
      begin: startCenter.latitude,
      end: targetCenter.latitude,
    ).animate(
      CurvedAnimation(parent: _cameraAnim!, curve: Curves.easeOutCubic),
    );
    final lngAnim = Tween<double>(
      begin: startCenter.longitude,
      end: targetCenter.longitude,
    ).animate(
      CurvedAnimation(parent: _cameraAnim!, curve: Curves.easeOutCubic),
    );
    final zoomAnim = Tween<double>(
      begin: startZoom,
      end: targetZoom,
    ).animate(
      CurvedAnimation(parent: _cameraAnim!, curve: Curves.easeOutCubic),
    );

    _cameraAnim!.addListener(() {
      if (mounted) {
        _mapController.move(
          LatLng(latAnim.value, lngAnim.value),
          zoomAnim.value,
        );
      }
    });

    _cameraAnim!.forward();
  }

  @override
  Widget build(final BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<VenueMapBloc, VenueMapState>(
          listenWhen: (prev, curr) =>
              curr is VenueMapLoaded &&
              curr.routeStatus == RouteStatus.routeFound &&
              (prev is! VenueMapLoaded ||
                  prev.routeStatus != RouteStatus.routeFound),
          listener: (context, state) {
            if (state is VenueMapLoaded && state.activeRoute != null) {
              _flyToRoute(state.activeRoute!);
            }
          },
        ),
        BlocListener<NavigationSessionBloc, NavigationSessionState>(
          listenWhen: (prev, curr) =>
              curr is NavigationSessionActive && prev is! NavigationSessionActive,
          listener: (context, state) {
            if (state is NavigationSessionActive) {
              _flyToRoute(state.session.route);
            }
          },
        ),
      ],
      child: BlocBuilder<VenueMapBloc, VenueMapState>(
        builder: (context, state) {
          final child = switch (state) {
            VenueMapInitial() || VenueMapLoading() =>
              const _LoadingView(key: ValueKey('loading')),
            VenueMapError(:final message) =>
              _ErrorView(message: message, key: const ValueKey('error')),
            VenueMapLoaded() =>
              BlocBuilder<NavigationSessionBloc, NavigationSessionState>(
                buildWhen: (prev, curr) =>
                    (prev is NavigationSessionActive) !=
                    (curr is NavigationSessionActive),
                builder: (context, sessionState) => _MapView(
                  mapState: state,
                  sessionState: sessionState,
                  mapController: _mapController,
                  key: const ValueKey('map'),
                ),
              ),
          };

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: child,
          );
        },
      ),
    );
  }
}

// ─── Map view (loaded) ────────────────────────────────────────────────────────

class _MapView extends StatelessWidget {
  const _MapView({
    super.key,
    required this.mapState,
    required this.sessionState,
    required this.mapController,
  });

  final VenueMapLoaded mapState;
  final NavigationSessionState sessionState;
  final MapController mapController;

  @override
  Widget build(final BuildContext context) {
    final center = _venueCenter(mapState.venue.bounds);
    final hasBottomPanel = sessionState.isActive ||
        mapState.selectedPoi != null ||
        mapState.isNavigating;
    final floorSelectorBottom = sessionState.isActive
        ? 280.0
        : mapState.routeStatus == RouteStatus.routeFound
        ? 310.0
        : hasBottomPanel
        ? 260.0
        : 100.0;

    return Scaffold(
      body: Stack(
        children: [
          // ── Base map ──────────────────────────────────────────────────────
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 18.5,
              minZoom: 15.0,
              maxZoom: 21.0,
              onTap: (_, __) {
                if (!mapState.isNavigating && !sessionState.isActive) {
                  context.read<VenueMapBloc>().add(
                    const VenueMapPoiDeselected(),
                  );
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app.navismart.mobile',
              ),
              if (mapState.selectedFloor.floorPlanUrl != null &&
                  mapState.venue.bounds != null)
                FloorPlanLayer(
                  floor: mapState.selectedFloor,
                  venueBounds: mapState.venue.bounds!,
                  apiBaseUrl: ApiConstants.baseUrl,
                ),
              // Route polyline — thick, rounded, high-contrast
              if (mapState.routeStatus == RouteStatus.routeFound &&
                  mapState.activeRoute != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: mapState.activeRoute!.latLngs,
                      strokeWidth: 7.0,
                      color: Theme.of(context).colorScheme.primary,
                      borderStrokeWidth: 3.0,
                      borderColor: Colors.white.withValues(alpha: 0.85),
                      strokeCap: StrokeCap.round,
                      strokeJoin: StrokeJoin.round,
                    ),
                  ],
                ),
              // POI markers (hidden during active route or navigation session)
              if (mapState.routeStatus != RouteStatus.routeFound &&
                  !sessionState.isActive)
                MarkerLayer(
                  markers: _buildPoiMarkers(context, mapState.pois),
                ),
              // Route start / end markers with bounce-in or pulsing entrance
              if (mapState.routeStatus == RouteStatus.routeFound)
                MarkerLayer(
                  markers: _buildRouteMarkers(mapState),
                ),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          // ── Top bar ───────────────────────────────────────────────────────
          _TopBar(venueName: mapState.venue.name),

          // ── Empty guidance hint ───────────────────────────────────────────
          if (mapState.routeStatus == RouteStatus.idle &&
              mapState.selectedPoi == null &&
              !sessionState.isActive)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 90,
              child: Center(child: _EmptyHint()),
            ),

          // ── Floor selector ────────────────────────────────────────────────
          if (mapState.venue.bounds != null && mapState.floors.length > 1)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              right: 14,
              bottom: floorSelectorBottom,
              child: FloorSelectorBar(
                floors: mapState.floors,
                selectedFloor: mapState.selectedFloor,
                onFloorSelected: (floor) {
                  context.read<VenueMapBloc>().add(
                    VenueMapFloorSelected(floor: floor),
                  );
                },
              ),
            ),

          // ── Bottom panel ──────────────────────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomPanel(context, mapState),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomPanel(BuildContext context, VenueMapLoaded mapState) {
    // Active navigation session takes priority over route preview panel
    if (sessionState is NavigationSessionActive) {
      return NavigationBanner(
        key: const ValueKey('nav-banner'),
        session: (sessionState as NavigationSessionActive).session,
        onCancel: () => context.read<NavigationSessionBloc>().add(
          const NavigationSessionCancelRequested(),
        ),
      );
    }

    final bloc = context.read<VenueMapBloc>();

    switch (mapState.routeStatus) {
      case RouteStatus.idle:
        if (mapState.selectedPoi == null) return const SizedBox.shrink();
        return PoiBottomSheet(
          key: ValueKey(mapState.selectedPoi!.id),
          poi: mapState.selectedPoi!,
          onDismiss: () => bloc.add(const VenueMapPoiDeselected()),
          onNavigate: () => bloc.add(
            VenueMapNavigationStarted(destinationPoi: mapState.selectedPoi!),
          ),
        );

      case RouteStatus.selectingOrigin:
        return OriginPickerSheet(
          key: const ValueKey('origin-picker'),
          originNodes: mapState.originNodes,
          isLoading: mapState.originNodes.isEmpty,
          onOriginSelected: (node) =>
              bloc.add(VenueMapOriginSelected(origin: node)),
          onCancel: () => bloc.add(const VenueMapRouteCleared()),
        );

      case RouteStatus.loadingRoute:
        return _RouteLoadingPanel(
          key: const ValueKey('route-loading'),
          originLabel: mapState.selectedOrigin?.label ?? '',
          destinationName: mapState.routeDestination?.name ?? '',
        );

      case RouteStatus.routeFound:
        if (mapState.selectedOrigin == null ||
            mapState.routeDestination == null) {
          return const SizedBox.shrink();
        }
        return RoutePanel(
          key: const ValueKey('route-panel'),
          origin: mapState.selectedOrigin!,
          destination: mapState.routeDestination!,
          route: mapState.activeRoute!,
          onClear: () => bloc.add(const VenueMapRouteCleared()),
          onStartNavigation: () {
            context.read<NavigationSessionBloc>().add(
              NavigationSessionStartRequested(
                origin: mapState.selectedOrigin!,
                destination: mapState.routeDestination!,
                route: mapState.activeRoute!,
                floorName: mapState.selectedFloor.name,
              ),
            );
          },
        );

      case RouteStatus.routeError:
        return _RouteErrorPanel(
          key: const ValueKey('route-error'),
          message: mapState.routeErrorMessage ?? 'Could not calculate route.',
          onClear: () => bloc.add(const VenueMapRouteCleared()),
          onRetry: () => bloc.add(const VenueMapRouteRetried()),
        );
    }
  }

  List<Marker> _buildPoiMarkers(
    final BuildContext context,
    final List<Poi> pois,
  ) =>
      pois
          .map(
            (poi) => Marker(
              point: poi.location,
              width: 40,
              height: 40,
              child: GestureDetector(
                onTap: () {
                  context.read<VenueMapBloc>().add(VenueMapPoiSelected(poi: poi));
                },
                child: _PoiMarker(poi: poi),
              ),
            ),
          )
          .toList();

  List<Marker> _buildRouteMarkers(final VenueMapLoaded mapState) {
    final markers = <Marker>[];
    final isNavigating = sessionState.isActive;

    if (mapState.selectedOrigin != null) {
      markers.add(
        Marker(
          point: mapState.selectedOrigin!.location,
          width: isNavigating ? 56 : 48,
          height: isNavigating ? 56 : 48,
          child: isNavigating
              ? const _NavigatingOriginMarker()
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.elasticOut,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: const _RouteStartMarker(),
                ),
        ),
      );
    }

    if (mapState.routeDestination != null) {
      markers.add(
        Marker(
          point: mapState.routeDestination!.location,
          width: 48,
          height: 48,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 520),
            curve: Curves.elasticOut,
            builder: (_, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: const _RouteEndMarker(),
          ),
        ),
      );
    }

    return markers;
  }

  LatLng _venueCenter(final VenueBounds? bounds) {
    if (bounds == null) return const LatLng(32.07401, 34.7921);
    return LatLng(bounds.centerLat, bounds.centerLng);
  }
}

// ─── Route start / end markers ────────────────────────────────────────────────

class _RouteStartMarker extends StatelessWidget {
  const _RouteStartMarker();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withValues(alpha: 0.45),
            blurRadius: 14,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(
        Icons.my_location_rounded,
        color: Colors.white,
        size: 22,
      ),
    );
  }
}

class _RouteEndMarker extends StatelessWidget {
  const _RouteEndMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFDC2626).withValues(alpha: 0.45),
            blurRadius: 14,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(Icons.place_rounded, color: Colors.white, size: 22),
    );
  }
}

// ─── Navigating origin marker (pulsing GPS dot) ───────────────────────────────

class _NavigatingOriginMarker extends StatefulWidget {
  const _NavigatingOriginMarker();

  @override
  State<_NavigatingOriginMarker> createState() =>
      _NavigatingOriginMarkerState();
}

class _NavigatingOriginMarkerState extends State<_NavigatingOriginMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final ringOpacity = (1 - (_pulse.value - 0.6) / 0.4) * 0.25;
        return Stack(
          alignment: Alignment.center,
          children: [
            // Pulsing outer ring
            Container(
              width: 56 * _pulse.value,
              height: 56 * _pulse.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.primary.withValues(alpha: ringOpacity),
              ),
            ),
            // Static core dot
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: 0.45),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(
                Icons.gps_fixed_rounded,
                color: Colors.white,
                size: 12,
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Empty guidance hint ──────────────────────────────────────────────────────

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.93),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app_rounded, size: 16, color: cs.primary),
            const SizedBox(width: 8),
            Text(
              'Tap a location to start navigation',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: cs.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Route loading panel ──────────────────────────────────────────────────────

class _RouteLoadingPanel extends StatelessWidget {
  const _RouteLoadingPanel({
    super.key,
    required this.originLabel,
    required this.destinationName,
  });

  final String originLabel;
  final String destinationName;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: cs.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Calculating route…', style: tt.titleSmall),
                    if (destinationName.isNotEmpty)
                      Text(
                        'To $destinationName',
                        style: tt.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Route error panel ────────────────────────────────────────────────────────

class _RouteErrorPanel extends StatelessWidget {
  const _RouteErrorPanel({
    super.key,
    required this.message,
    required this.onClear,
    this.onRetry,
  });

  final String message;
  final VoidCallback onClear;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDDDEE),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.errorContainer.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.directions_off_rounded,
                      color: cs.error,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Route unavailable', style: tt.titleSmall),
                        Text(
                          'No path found between these two points.',
                          style: tt.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (onRetry != null) ...[
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Try Again'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 46),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton(
                onPressed: onClear,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 44),
                ),
                child: const Text('Dismiss'),
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── POI marker ───────────────────────────────────────────────────────────────

class _PoiMarker extends StatelessWidget {
  const _PoiMarker({required this.poi});

  final Poi poi;

  @override
  Widget build(final BuildContext context) {
    final color = _colorForCategory(poi.category);
    final icon = _iconForCategory(poi.category);

    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }

  Color _colorForCategory(final PoiCategory cat) => switch (cat) {
    PoiCategory.food => const Color(0xFF16A34A),
    PoiCategory.store => AppTheme.seed,
    PoiCategory.restroom => const Color(0xFF0D9488),
    PoiCategory.elevator => const Color(0xFF7C3AED),
    PoiCategory.stair => const Color(0xFF475569),
    PoiCategory.exit || PoiCategory.entrance => const Color(0xFFEA580C),
    PoiCategory.info => const Color(0xFF1D4ED8),
    PoiCategory.parking => const Color(0xFF3730A3),
    PoiCategory.medical => const Color(0xFFDC2626),
    PoiCategory.atm => const Color(0xFF0F766E),
    _ => const Color(0xFF6B7280),
  };

  IconData _iconForCategory(final PoiCategory cat) => switch (cat) {
    PoiCategory.food => Icons.local_cafe_rounded,
    PoiCategory.store => Icons.shopping_bag_rounded,
    PoiCategory.restroom => Icons.wc_rounded,
    PoiCategory.elevator => Icons.elevator_rounded,
    PoiCategory.stair => Icons.stairs_rounded,
    PoiCategory.exit || PoiCategory.entrance => Icons.door_front_door_rounded,
    PoiCategory.info => Icons.info_rounded,
    PoiCategory.parking => Icons.local_parking_rounded,
    PoiCategory.medical => Icons.local_pharmacy_rounded,
    PoiCategory.atm => Icons.atm_rounded,
    _ => Icons.place_rounded,
  };
}

// ─── Top bar ──────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({required this.venueName});

  final String venueName;

  @override
  Widget build(final BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              _MapFloatingButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                },
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: floatingShadow(),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          venueName,
                          style: Theme.of(context).textTheme.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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

class _MapFloatingButton extends StatelessWidget {
  const _MapFloatingButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: floatingShadow(),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF1A1A2E)),
        ),
      ),
    );
  }
}

// ─── Loading view ─────────────────────────────────────────────────────────────

class _LoadingView extends StatefulWidget {
  const _LoadingView({super.key});

  @override
  State<_LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<_LoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) => Opacity(
                opacity: _pulse.value,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [cs.primary, cs.primary.withValues(alpha: 0.7)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.navigation_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Loading venue…',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Error view ───────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({super.key, required this.message});

  final String message;

  @override
  Widget build(final BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: _MapFloatingButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: cs.errorContainer.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline_rounded,
                        size: 36,
                        color: cs.error,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Unable to load venue', style: tt.titleLarge),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: tt.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
