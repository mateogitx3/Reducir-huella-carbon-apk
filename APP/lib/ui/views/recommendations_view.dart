import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/emission_report.dart';

class RecommendationsView extends StatelessWidget {
  const RecommendationsView({
    required this.recommendations,
    required this.report,
    super.key,
  });

  final List<String> recommendations;
  final EmissionReport report;

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0.0', 'es');
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resumen ejecutivo',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Text(
                  'Huella total: ${numberFormat.format(report.totalKgCo2e)} kgCO2e',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Revisa las acciones priorizadas para reducir la “deuda de carbono” digital y alinear tu cartera tecnológica con objetivos de sostenibilidad.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (recommendations.isEmpty)
          const Center(
            child: Text('Registra mediciones para recibir recomendaciones.'),
          )
        else
          for (var i = 0; i < recommendations.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  child: Text('${i + 1}'),
                ),
                title: Text(recommendations[i]),
              ),
            ),
      ],
    );
  }
}
