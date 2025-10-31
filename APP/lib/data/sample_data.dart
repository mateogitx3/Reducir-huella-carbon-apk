import '../models/activity_measurement.dart';
import '../models/emission_category.dart';
import '../models/emission_factor.dart';

/// Baseline dataset to help new teams start benchmarking quickly.
class SampleData {
  SampleData._();

  static List<ActivityMeasurement> defaultMeasurements() {
    return [
      const ActivityMeasurement(
        id: 'infra-cloud-001',
        domain: EmissionDomain.itInfrastructure,
        scope: EmissionScope.cloudCompute,
        description:
            'Instancias reservadas en la región us-east-1 operando 24/7',
        activityData: ActivityData(
          quantity: 720, // horas servidor al mes
          unit: 'server-hour',
          collectionMethod: 'Telemetría de proveedor cloud',
        ),
        emissionFactor: EmissionFactor(
          source: 'Inventario de emisiones del proveedor cloud 2024',
          unit: 'kgCO2e/server-hour',
          kgCo2ePerUnit: 0.25,
        ),
      ),
      const ActivityMeasurement(
        id: 'sdlc-build-001',
        domain: EmissionDomain.softwareLifecycle,
        scope: EmissionScope.ciCdInfrastructure,
        description: 'Ejecución de pipelines de CI/CD para rama principal',
        activityData: ActivityData(
          quantity: 1800, // minutos de cómputo al mes
          unit: 'build-minute',
          collectionMethod: 'Reportes del orquestador CI/CD',
        ),
        emissionFactor: EmissionFactor(
          source: 'Factor promedio centro de datos 2024 (Iberoamérica)',
          unit: 'kgCO2e/build-minute',
          kgCo2ePerUnit: 0.005,
        ),
      ),
      const ActivityMeasurement(
        id: 'runtime-cdn-001',
        domain: EmissionDomain.runtimeOperations,
        scope: EmissionScope.edgeDelivery,
        description:
            'Distribución de contenido estático a través de CDN continental',
        activityData: ActivityData(
          quantity: 4500, // GB transferidos
          unit: 'gigabyte',
          collectionMethod: 'Analítica de CDN',
        ),
        emissionFactor: EmissionFactor(
          source: 'Benchmark internacional CDNs 2025',
          unit: 'kgCO2e/GB',
          kgCo2ePerUnit: 0.02,
        ),
      ),
    ];
  }
}
