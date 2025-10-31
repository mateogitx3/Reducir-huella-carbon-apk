from __future__ import annotations

from dataclasses import dataclass, replace
from enum import Enum
from typing import List


class EmissionDomain(str, Enum):
    IT_INFRASTRUCTURE = "itInfrastructure"
    SOFTWARE_LIFECYCLE = "softwareLifecycle"
    RUNTIME_OPERATIONS = "runtimeOperations"

    @property
    def label(self) -> str:
        return {
            EmissionDomain.IT_INFRASTRUCTURE: "Infraestructura TI",
            EmissionDomain.SOFTWARE_LIFECYCLE: "Ciclo de Vida del Software",
            EmissionDomain.RUNTIME_OPERATIONS: "Operación en Producción",
        }[self]


class EmissionScope(str, Enum):
    CLOUD_COMPUTE = "cloudCompute"
    DATA_CENTER_FACILITIES = "dataCenterFacilities"
    HARDWARE_LIFECYCLE = "hardwareLifecycle"
    DEVELOPMENT_WORKSTATIONS = "developmentWorkstations"
    CI_CD_INFRASTRUCTURE = "ciCdInfrastructure"
    TESTING_ENVIRONMENTS = "testingEnvironments"
    APPLICATION_HOSTING = "applicationHosting"
    EDGE_DELIVERY = "edgeDelivery"
    USER_DEVICE_CONSUMPTION = "userDeviceConsumption"

    @property
    def label(self) -> str:
        return {
            EmissionScope.CLOUD_COMPUTE: "Cómputo en la nube",
            EmissionScope.DATA_CENTER_FACILITIES: "Instalaciones del centro de datos",
            EmissionScope.HARDWARE_LIFECYCLE: "Ciclo de vida del hardware",
            EmissionScope.DEVELOPMENT_WORKSTATIONS: "Estaciones de trabajo de desarrollo",
            EmissionScope.CI_CD_INFRASTRUCTURE: "Infraestructura CI/CD",
            EmissionScope.TESTING_ENVIRONMENTS: "Entornos de pruebas",
            EmissionScope.APPLICATION_HOSTING: "Hosting de aplicaciones",
            EmissionScope.EDGE_DELIVERY: "Entrega perimetral (CDN)",
            EmissionScope.USER_DEVICE_CONSUMPTION: "Consumo de dispositivos de usuario",
        }[self]


@dataclass(frozen=True)
class EmissionFactor:
    source: str
    unit: str
    kg_co2e_per_unit: float


@dataclass(frozen=True)
class ActivityData:
    quantity: float
    unit: str
    collection_method: str

    def merge(self, other: "ActivityData") -> "ActivityData":
        return replace(self, quantity=self.quantity + other.quantity)


@dataclass(frozen=True)
class ActivityMeasurement:
    id: str
    domain: EmissionDomain
    scope: EmissionScope
    description: str
    activity_data: ActivityData
    emission_factor: EmissionFactor

    @property
    def emissions_kg_co2e(self) -> float:
        return self.activity_data.quantity * self.emission_factor.kg_co2e_per_unit
