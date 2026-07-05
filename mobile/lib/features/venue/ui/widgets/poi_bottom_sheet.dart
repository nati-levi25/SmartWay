import 'package:flutter/material.dart';
import 'package:smartway/core/theme/app_theme.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';

class PoiBottomSheet extends StatefulWidget {
  const PoiBottomSheet({
    super.key,
    required this.poi,
    required this.onDismiss,
    this.onNavigate,
  });

  final Poi poi;
  final VoidCallback onDismiss;
  final VoidCallback? onNavigate;

  @override
  State<PoiBottomSheet> createState() => _PoiBottomSheetState();
}

class _PoiBottomSheetState extends State<PoiBottomSheet>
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
  Widget build(final BuildContext context) {
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: _PoiSheet(
          poi: widget.poi,
          onDismiss: widget.onDismiss,
          onNavigate: widget.onNavigate,
        ),
      ),
    );
  }
}

// ─── Sheet content (stateless, so key-based remount replays entrance anim) ────

class _PoiSheet extends StatelessWidget {
  const _PoiSheet({
    required this.poi,
    required this.onDismiss,
    this.onNavigate,
  });

  final Poi poi;
  final VoidCallback onDismiss;
  final VoidCallback? onNavigate;

  @override
  Widget build(final BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final (icon, color) = _iconAndColor(poi.category);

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDDDEE),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon container
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          poi.name,
                          style: tt.titleLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _categoryLabel(poi.category),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                  color: color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Close button
                  Material(
                    color: const Color(0xFFF0F0FA),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onDismiss,
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFF6B6B8A),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Info rows
            if (poi.openingHours != null || poi.phone != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      if (poi.openingHours != null)
                        _InfoRow(
                          icon: Icons.schedule_rounded,
                          text: poi.openingHours!,
                          color: cs.primary,
                        ),
                      if (poi.openingHours != null && poi.phone != null)
                        const Divider(height: 20, thickness: 0.5),
                      if (poi.phone != null)
                        _InfoRow(
                          icon: Icons.phone_rounded,
                          text: poi.phone!,
                          color: const Color(0xFF16A34A),
                        ),
                    ],
                  ),
                ),
              ),

            // Navigate CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: FilledButton.icon(
                onPressed: poi.navigationNodeId != null ? onNavigate : null,
                icon: const Icon(Icons.navigation_rounded, size: 18),
                label: const Text('Navigate Here'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ),

            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(final PoiCategory category) => switch (category) {
    PoiCategory.store => 'Store',
    PoiCategory.restroom => 'Restroom',
    PoiCategory.elevator => 'Elevator',
    PoiCategory.stair => 'Stairs',
    PoiCategory.exit => 'Exit',
    PoiCategory.entrance => 'Entrance',
    PoiCategory.info => 'Information',
    PoiCategory.parking => 'Parking',
    PoiCategory.food => 'Food & Drink',
    PoiCategory.medical => 'Medical',
    PoiCategory.atm => 'ATM',
    PoiCategory.prayerRoom => 'Prayer Room',
    PoiCategory.other => 'Other',
  };

  (IconData, Color) _iconAndColor(final PoiCategory cat) => switch (cat) {
    PoiCategory.food => (Icons.local_cafe_rounded, const Color(0xFF16A34A)),
    PoiCategory.store => (Icons.shopping_bag_rounded, AppTheme.seed),
    PoiCategory.restroom => (Icons.wc_rounded, const Color(0xFF0D9488)),
    PoiCategory.elevator => (Icons.elevator_rounded, const Color(0xFF7C3AED)),
    PoiCategory.stair => (Icons.stairs_rounded, const Color(0xFF475569)),
    PoiCategory.exit => (Icons.exit_to_app_rounded, const Color(0xFFEA580C)),
    PoiCategory.entrance => (Icons.door_front_door_rounded, const Color(0xFFEA580C)),
    PoiCategory.info => (Icons.info_rounded, const Color(0xFF1D4ED8)),
    PoiCategory.parking => (Icons.local_parking_rounded, const Color(0xFF3730A3)),
    PoiCategory.medical => (Icons.local_pharmacy_rounded, const Color(0xFFDC2626)),
    PoiCategory.atm => (Icons.atm_rounded, const Color(0xFF0F766E)),
    PoiCategory.prayerRoom => (Icons.place_rounded, const Color(0xFF92400E)),
    PoiCategory.other => (Icons.place_rounded, const Color(0xFF6B7280)),
  };
}

// ─── Info row ─────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(final BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }
}
