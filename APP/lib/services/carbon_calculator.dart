import '../models/activity_measurement.dart';
import '../models/emission_category.dart';
import '../models/emission_report.dart';

/// Provides aggregation and simulation capabilities for emissions datasets.
class CarbonCalculator {
  CarbonCalculator(this._measurements);

  final List<ActivityMeasurement> _measurements;

  List<ActivityMeasurement> get measurements => List.unmodifiable(_measurements);

  void addMeasurement(ActivityMeasurement measurement) {
    _measurements.add(measurement);
  }

  void updateMeasurement(String id, ActivityMeasurement updated) {
    final index = _measurements.indexWhere((element) => element.id == id);
    if (index == -1) {
      throw ArgumentError('No se encontró la medición con id $id');
    }
    _measurements[index] = updated;
  }

  EmissionReport buildReport() => EmissionReport(_measurements);

  double domainShare(EmissionDomain domain) {
    final report = buildReport();
    final total = report.totalKgCo2e;
    if (total == 0) {
      return 0;
    }
    final domainTotal = report.totalByDomain[domain] ?? 0;
    return domainTotal / total;
  }

  /// Suggests potential reduction by applying an efficiency percentage.
  double simulateReduction({
    required EmissionDomain domain,
    required double efficiencyGain,
  }) {
    final domainTotal = buildReport().totalByDomain[domain] ?? 0;
    return domainTotal * efficiencyGain.clamp(0, 1);
  }
}
