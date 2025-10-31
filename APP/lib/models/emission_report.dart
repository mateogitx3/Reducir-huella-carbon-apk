import 'package:collection/collection.dart';

import 'activity_measurement.dart';
import 'emission_category.dart';

/// Aggregated view of emissions grouped by domain and scope.
class EmissionReport {
  EmissionReport(this.measurements);

  final List<ActivityMeasurement> measurements;

  double get totalKgCo2e =>
      measurements.fold(0, (sum, item) => sum + item.emissionsKgCo2e);

  Map<EmissionDomain, double> get totalByDomain => groupBy(
        measurements,
        (ActivityMeasurement m) => m.domain,
      ).map(
        (domain, items) => MapEntry(
          domain,
          items.fold(0, (sum, item) => sum + item.emissionsKgCo2e),
        ),
      );

  Map<EmissionScope, double> get totalByScope => groupBy(
        measurements,
        (ActivityMeasurement m) => m.scope,
      ).map(
        (domain, items) => MapEntry(
          domain,
          items.fold(0, (sum, item) => sum + item.emissionsKgCo2e),
        ),
      );
}
