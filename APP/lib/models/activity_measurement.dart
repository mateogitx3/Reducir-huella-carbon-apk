import 'package:meta/meta.dart';

import 'emission_category.dart';
import 'emission_factor.dart';

/// Represents a measurable activity that generates greenhouse gas emissions.
@immutable
class ActivityMeasurement {
  const ActivityMeasurement({
    required this.id,
    required this.domain,
    required this.scope,
    required this.description,
    required this.activityData,
    required this.emissionFactor,
  });

  final String id;
  final EmissionDomain domain;
  final EmissionScope scope;
  final String description;
  final ActivityData activityData;
  final EmissionFactor emissionFactor;

  double get emissionsKgCo2e =>
      activityData.quantity * emissionFactor.kgCo2ePerUnit;

  ActivityMeasurement copyWith({
    ActivityData? activityData,
    EmissionFactor? emissionFactor,
    String? description,
  }) {
    return ActivityMeasurement(
      id: id,
      domain: domain,
      scope: scope,
      description: description ?? this.description,
      activityData: activityData ?? this.activityData,
      emissionFactor: emissionFactor ?? this.emissionFactor,
    );
  }
}
