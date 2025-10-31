import '../models/emission_category.dart';

/// Maps emission domains to their applicable scopes for UI selection logic.
class DomainScopeHelper {
  const DomainScopeHelper._();

  static List<EmissionScope> scopesForDomain(EmissionDomain domain) {
    switch (domain) {
      case EmissionDomain.itInfrastructure:
        return const [
          EmissionScope.cloudCompute,
          EmissionScope.dataCenterFacilities,
          EmissionScope.hardwareLifecycle,
        ];
      case EmissionDomain.softwareLifecycle:
        return const [
          EmissionScope.developmentWorkstations,
          EmissionScope.ciCdInfrastructure,
          EmissionScope.testingEnvironments,
        ];
      case EmissionDomain.runtimeOperations:
        return const [
          EmissionScope.applicationHosting,
          EmissionScope.edgeDelivery,
          EmissionScope.userDeviceConsumption,
        ];
    }
  }
}
