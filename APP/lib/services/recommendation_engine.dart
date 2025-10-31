import '../models/emission_category.dart';
import '../models/emission_report.dart';

/// Produces actionable insights tailored to each emission domain.
class RecommendationEngine {
  RecommendationEngine(this._report);

  final EmissionReport _report;

  List<String> recommendations() {
    final total = _report.totalKgCo2e;
    if (total == 0) {
      return const [
        'No se registran emisiones. Valida que los datos de actividad estén completos.',
      ];
    }

    final actions = <String>[];
    final topDomain = _report.totalByDomain.entries
        .toList()
        ..sort((a, b) => b.value.compareTo(a.value));

    if (topDomain.isNotEmpty) {
      final domain = topDomain.first.key;
      final share = (topDomain.first.value / total * 100).toStringAsFixed(1);
      actions.add(
        'Prioriza el dominio ${domain.label} (representa $share% de la huella).',
      );
      actions.addAll(_domainPlaybook(domain));
    }

    actions.addAll(_scopeHotspots());
    return actions;
  }

  Iterable<String> _scopeHotspots() {
    final scopeEntries = _report.totalByScope.entries
        .where((entry) => entry.value > 0)
        .toList()
        ..sort((a, b) => b.value.compareTo(a.value));

    if (scopeEntries.isEmpty) {
      return const [];
    }

    final topThree = scopeEntries.take(3);
    return topThree.map(
      (entry) =>
          'Revisa el alcance ${entry.key.label}: ${entry.value.toStringAsFixed(2)} kgCO2e.',
    );
  }

  Iterable<String> _domainPlaybook(EmissionDomain domain) {
    switch (domain) {
      case EmissionDomain.itInfrastructure:
        return const [
          'Evalúa migrar cargas a regiones cloud con menor factor de emisión.',
          'Implementa políticas de apagado automático para entornos no productivos.',
          'Monitorea el PUE (Power Usage Effectiveness) de los centros de datos.',
        ];
      case EmissionDomain.softwareLifecycle:
        return const [
          'Optimiza pipelines de CI/CD para evitar ejecuciones redundantes.',
          'Virtualiza laboratorios de prueba bajo demanda en vez de mantenerlos encendidos.',
          'Promueve programación eficiente en estaciones de trabajo de alto consumo.',
        ];
      case EmissionDomain.runtimeOperations:
        return const [
          'Activa escalado automático para reducir servidores ociosos.',
          'Habilita caching perimetral y compresión para disminuir transferencia.',
          'Optimiza el código para reducir ciclos de CPU y consumo energético.',
        ];
    }
  }
}
