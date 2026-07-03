import 'package:flutter/material.dart';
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
  Widget build(BuildContext context) {
    if (floors.length <= 1) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = floor.level == 0 ? 'G' : floor.level.toString();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
