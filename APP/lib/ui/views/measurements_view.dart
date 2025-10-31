import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/activity_measurement.dart';
import '../../models/emission_category.dart';

class MeasurementsView extends StatelessWidget {
  const MeasurementsView({
    required this.measurements,
    super.key,
  });

  final List<ActivityMeasurement> measurements;

  @override
  Widget build(BuildContext context) {
    if (measurements.isEmpty) {
      return const Center(
        child: Text('Aún no se registran mediciones.'),
      );
    }

    final numberFormat = NumberFormat('#,##0.00', 'es');

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: measurements.length,
      itemBuilder: (context, index) {
        final measurement = measurements[index];
        final emissions = measurement.emissionsKgCo2e;
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.12),
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(Icons.eco_outlined),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        measurement.description,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _InfoChip(
                      label: 'Dominio',
                      value: measurement.domain.label,
                      icon: Icons.layers_outlined,
                    ),
                    _InfoChip(
                      label: 'Alcance',
                      value: measurement.scope.label,
                      icon: Icons.place_outlined,
                    ),
                    _InfoChip(
                      label: 'Actividad',
                      value:
                          '${numberFormat.format(measurement.activityData.quantity)} ${measurement.activityData.unit}',
                      icon: Icons.speed_outlined,
                    ),
                    _InfoChip(
                      label: 'Factor',
                      value:
                          '${measurement.emissionFactor.kgCo2ePerUnit.toStringAsFixed(4)} ${measurement.emissionFactor.unit}',
                      icon: Icons.scale_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Emisiones estimadas'),
                      Text(
                        '${numberFormat.format(emissions)} kgCO2e',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        icon,
        size: 18,
        color: Theme.of(context).colorScheme.primary,
      ),
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.black.withOpacity(0.6),
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
        ),
      ),
    );
  }
}
