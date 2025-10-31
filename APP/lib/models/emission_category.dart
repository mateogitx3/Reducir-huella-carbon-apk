/// Defines the main emission domains the platform addresses.
enum EmissionDomain {
  itInfrastructure,
  softwareLifecycle,
  runtimeOperations,
}

/// Specific activities or scopes inside each domain.
enum EmissionScope {
  cloudCompute,
  dataCenterFacilities,
  hardwareLifecycle,
  developmentWorkstations,
  ciCdInfrastructure,
  testingEnvironments,
  applicationHosting,
  edgeDelivery,
  userDeviceConsumption,
}

extension EmissionDomainLabel on EmissionDomain {
  String get label {
    switch (this) {
      case EmissionDomain.itInfrastructure:
        return 'Infraestructura TI';
      case EmissionDomain.softwareLifecycle:
        return 'Ciclo de Vida del Software';
      case EmissionDomain.runtimeOperations:
        return 'Operación en Producción';
    }
  }
}

extension EmissionScopeLabel on EmissionScope {
  String get label {
    switch (this) {
      case EmissionScope.cloudCompute:
        return 'Cómputo en la nube';
      case EmissionScope.dataCenterFacilities:
        return 'Instalaciones del centro de datos';
      case EmissionScope.hardwareLifecycle:
        return 'Ciclo de vida del hardware';
      case EmissionScope.developmentWorkstations:
        return 'Estaciones de trabajo de desarrollo';
      case EmissionScope.ciCdInfrastructure:
        return 'Infraestructura CI/CD';
      case EmissionScope.testingEnvironments:
        return 'Entornos de pruebas';
      case EmissionScope.applicationHosting:
        return 'Hosting de aplicaciones';
      case EmissionScope.edgeDelivery:
        return 'Entrega perimetral (CDN)';
      case EmissionScope.userDeviceConsumption:
        return 'Consumo de dispositivos de usuario';
    }
  }
}
