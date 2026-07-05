import 'package:flutter/material.dart';
import 'package:smartway/features/venue/data/models/navigation_node_model.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';
import 'package:smartway/features/venue/data/models/route_result_model.dart';

class RoutePanel extends StatefulWidget {
  const RoutePanel({
    super.key,
    required this.origin,
    required this.destination,
    required this.route,
    required this.onClear,
    required this.onStartNavigation,
  });

  final NavigationNode origin;
  final Poi destination;
  final RouteResult route;
  final VoidCallback onClear;
  final VoidCallback onStartNavigation;

  @override
  State<RoutePanel> createState() => _RoutePanelState();
}

class _RoutePanelState extends State<RoutePanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 340),
      vsync: this,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: _PanelContent(
          origin: widget.origin,
          destination: widget.destination,
          route: widget.route,
          onClear: widget.onClear,
          onStartNavigation: widget.onStartNavigation,
        ),
      ),
    );
  }
}

class _PanelContent extends StatelessWidget {
  const _PanelContent({
    required this.origin,
    required this.destination,
    required this.route,
    required this.onClear,
    required this.onStartNavigation,
  });

  final NavigationNode origin;
  final Poi destination;
  final RouteResult route;
  final VoidCallback onClear;
  final VoidCallback onStartNavigation;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final distance = route.distanceMeters >= 1000
        ? '${(route.distanceMeters / 1000).toStringAsFixed(1)} km'
        : '${route.distanceMeters.round()} m';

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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDDDEE),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Stats row: distance + time
              Row(
                children: [
                  _StatChip(
                    icon: Icons.straighten_rounded,
                    label: distance,
                    color: cs.primary,
                  ),
                  const SizedBox(width: 10),
                  _StatChip(
                    icon: Icons.directions_walk_rounded,
                    label: '~${route.estimatedMinutes} min',
                    color: const Color(0xFF16A34A),
                  ),
                  const Spacer(),
                  // Clear button
                  Material(
                    color: const Color(0xFFF0F0FA),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: onClear,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: Color(0xFF6B6B8A),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Clear',
                              style: tt.labelMedium?.copyWith(
                                color: const Color(0xFF6B6B8A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Route legs
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _RouteLeg(
                      icon: Icons.my_location_rounded,
                      color: cs.primary,
                      label: 'From',
                      name: origin.label,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const SizedBox(width: 14),
                          Container(
                            width: 2,
                            height: 20,
                            color: cs.primary.withValues(alpha: 0.3),
                          ),
                        ],
                      ),
                    ),
                    _RouteLeg(
                      icon: Icons.place_rounded,
                      color: const Color(0xFFDC2626),
                      label: 'To',
                      name: destination.name,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              FilledButton.icon(
                onPressed: onStartNavigation,
                icon: const Icon(Icons.directions_rounded, size: 18),
                label: const Text('Start Navigation'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteLeg extends StatelessWidget {
  const _RouteLeg({
    required this.icon,
    required this.color,
    required this.label,
    required this.name,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String name;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: tt.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                name,
                style: tt.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
