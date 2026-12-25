import 'package:flutter/material.dart';

import '../models/cargo_status.dart';

IconData statusIcon(CargoStatus status) => switch (status) {
  CargoStatus.registered => Icons.inventory_2_outlined,
  CargoStatus.warehouse => Icons.warehouse_outlined,
  CargoStatus.shipping => Icons.local_shipping_outlined,
  CargoStatus.arrived => Icons.location_on_outlined,
  CargoStatus.delivered => Icons.task_alt,
};

class CargoProgress extends StatelessWidget {
  const CargoProgress(this.current, {super.key});
  final CargoStatus current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Ачааны явц, ${current.index + 1}/5, ${current.label}',
      child: Row(
        children: [
          for (final status in CargoStatus.values) ...[
            if (status.index > 0)
              Expanded(
                child: Container(
                  height: 2,
                  color: status.index <= current.index
                      ? colors.primary
                      : colors.outlineVariant,
                ),
              ),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: status.index <= current.index
                    ? colors.primary
                    : colors.surfaceContainerHighest,
              ),
              child: Icon(
                statusIcon(status),
                size: 18,
                color: status.index <= current.index
                    ? colors.onPrimary
                    : colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
