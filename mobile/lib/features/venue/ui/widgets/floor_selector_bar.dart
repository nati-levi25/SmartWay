import 'package:flutter/material.dart';
import 'package:smartway/core/theme/app_theme.dart';
import 'package:smartway/features/venue/data/models/floor_model.dart';

class FloorSelectorBar extends StatelessWidget {
  const FloorSelectorBar({
    super.key,
    required this.floors,
    required this.selectedFloor,
    required this.onFloorSelected,
  });

  final List<Floor> floors;
  final Floor selectedFloor;
  final ValueChanged<Floor> onFloorSelected;

  @override
  Widget build(final BuildContext context) {
    if (floors.length <= 1) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: floatingShadow(),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: floors.reversed
              .map(
                (floor) => _FloorButton(
                  floor: floor,
                  isSelected: floor.id == selectedFloor.id,
                  onTap: () => onFloorSelected(floor),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _FloorButton extends StatelessWidget {
  const _FloorButton({
    required this.floor,
    required this.isSelected,
    required this.onTap,
  });

  final Floor floor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = floor.level == 0 ? 'G' : floor.level.toString();

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isSelected ? cs.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
              color: isSelected ? cs.onPrimary : cs.onSurface.withValues(alpha: 0.7),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
