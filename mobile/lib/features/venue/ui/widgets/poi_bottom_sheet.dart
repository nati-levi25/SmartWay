import 'package:flutter/material.dart';
import 'package:smartway/features/venue/data/models/poi_model.dart';

class PoiBottomSheet extends StatelessWidget {
  const PoiBottomSheet({super.key, required this.poi, required this.onDismiss});

  final Poi poi;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PoiIcon(category: poi.category),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          poi.name,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _categoryLabel(poi.category),
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: onDismiss,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
            if (poi.phone != null || poi.openingHours != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (poi.openingHours != null) ...[
                      _InfoRow(
                        icon: Icons.schedule_outlined,
                        text: poi.openingHours!,
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (poi.phone != null)
                      _InfoRow(icon: Icons.phone_outlined, text: poi.phone!),
                  ],
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(PoiCategory category) => switch (category) {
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
}

class _PoiIcon extends StatelessWidget {
  const _PoiIcon({required this.category});

  final PoiCategory category;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _iconForCategory(category);

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 26),
    );
  }

  (IconData, Color) _iconForCategory(PoiCategory cat) => switch (cat) {
    PoiCategory.food => (Icons.local_cafe_outlined, Colors.green.shade700),
    PoiCategory.store => (Icons.shopping_bag_outlined, Colors.blue.shade700),
    PoiCategory.restroom => (Icons.wc_outlined, Colors.teal.shade700),
    PoiCategory.elevator => (Icons.elevator_outlined, Colors.purple.shade700),
    PoiCategory.stair => (Icons.stairs_outlined, Colors.grey.shade700),
    PoiCategory.exit => (Icons.exit_to_app_outlined, Colors.orange.shade700),
    PoiCategory.entrance => (
      Icons.door_front_door_outlined,
      Colors.orange.shade700,
    ),
    PoiCategory.info => (Icons.info_outline, Colors.blue.shade700),
    PoiCategory.parking => (
      Icons.local_parking_outlined,
      Colors.indigo.shade700,
    ),
    PoiCategory.medical => (Icons.local_pharmacy_outlined, Colors.red.shade700),
    PoiCategory.atm => (Icons.atm_outlined, Colors.teal.shade700),
    PoiCategory.prayerRoom => (Icons.place_outlined, Colors.brown.shade700),
    PoiCategory.other => (Icons.place_outlined, Colors.grey.shade700),
  };
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
          ),
        ),
      ],
    );
  }
}
