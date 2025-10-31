import 'package:meta/meta.dart';

/// Quantifies emissions per unit of activity (e.g., kWh, server-hour, build-minute).
@immutable
class EmissionFactor {
  const EmissionFactor({
    required this.source,
    required this.unit,
    required this.kgCo2ePerUnit,
  });

  final String source;
  final String unit;
  final double kgCo2ePerUnit;
}

/// Activity or consumption data used together with an [EmissionFactor].
@immutable
class ActivityData {
  const ActivityData({
    required this.quantity,
    required this.unit,
    required this.collectionMethod,
  });

  final double quantity;
  final String unit;
  final String collectionMethod;

  ActivityData merge(ActivityData other) {
    return ActivityData(
      quantity: quantity + other.quantity,
      unit: unit,
      collectionMethod: collectionMethod,
    );
  }
}
