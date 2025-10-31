from __future__ import annotations

from .models import (
    ActivityData,
    ActivityMeasurement,
    EmissionDomain,
    EmissionFactor,
    EmissionScope,
)


def default_measurements() -> list[ActivityMeasurement]:
    return [
        ActivityMeasurement(
            id="infra-cloud-001",
            domain=EmissionDomain.IT_INFRASTRUCTURE,
            scope=EmissionScope.CLOUD_COMPUTE,
            description="Instancias reservadas en us-east-1 operando 24/7",
            activity_data=ActivityData(
                quantity=720.0,  # horas servidor al mes
                unit="server-hour",
                collection_method="Telemetría de proveedor cloud",
            ),
            emission_factor=EmissionFactor(
                source="Inventario de emisiones del proveedor cloud 2024",
                unit="kgCO2e/server-hour",
                kg_co2e_per_unit=0.25,
            ),
        ),
        ActivityMeasurement(
            id="sdlc-build-001",
            domain=EmissionDomain.SOFTWARE_LIFECYCLE,
            scope=EmissionScope.CI_CD_INFRASTRUCTURE,
            description="Ejecución de pipelines de CI/CD para rama principal",
            activity_data=ActivityData(
                quantity=1800.0,  # minutos de cómputo al mes
                unit="build-minute",
                collection_method="Reportes del orquestador CI/CD",
            ),
            emission_factor=EmissionFactor(
                source="Factor promedio centro de datos 2024 (Iberoamérica)",
                unit="kgCO2e/build-minute",
                kg_co2e_per_unit=0.005,
            ),
        ),
        ActivityMeasurement(
            id="runtime-cdn-001",
            domain=EmissionDomain.RUNTIME_OPERATIONS,
            scope=EmissionScope.EDGE_DELIVERY,
            description="Distribución de contenido estático a través de CDN",
            activity_data=ActivityData(
                quantity=4500.0,  # GB transferidos
                unit="gigabyte",
                collection_method="Analítica de CDN",
            ),
            emission_factor=EmissionFactor(
                source="Benchmark internacional CDNs 2025",
                unit="kgCO2e/GB",
                kg_co2e_per_unit=0.02,
            ),
        ),
    ]
