from __future__ import annotations

from dataclasses import dataclass
from typing import Dict, List

from .models import ActivityMeasurement, EmissionDomain, EmissionScope


@dataclass
class EmissionReport:
    measurements: List[ActivityMeasurement]

    @property
    def total_kg_co2e(self) -> float:
        return sum(m.emissions_kg_co2e for m in self.measurements)

    @property
    def total_by_domain(self) -> Dict[EmissionDomain, float]:
        totals: Dict[EmissionDomain, float] = {}
        for m in self.measurements:
            totals[m.domain] = totals.get(m.domain, 0.0) + m.emissions_kg_co2e
        return totals

    @property
    def total_by_scope(self) -> Dict[EmissionScope, float]:
        totals: Dict[EmissionScope, float] = {}
        for m in self.measurements:
            totals[m.scope] = totals.get(m.scope, 0.0) + m.emissions_kg_co2e
        return totals


class CarbonCalculator:
    def __init__(self, measurements: List[ActivityMeasurement] | None = None) -> None:
        self._measurements: List[ActivityMeasurement] = list(measurements or [])

    @property
    def measurements(self) -> List[ActivityMeasurement]:
        return list(self._measurements)

    def add_measurement(self, measurement: ActivityMeasurement) -> None:
        self._measurements.append(measurement)

    def update_measurement(self, id: str, updated: ActivityMeasurement) -> None:
        for i, m in enumerate(self._measurements):
            if m.id == id:
                self._measurements[i] = updated
                return
        raise ValueError(f"No se encontró la medición con id {id}")

    def build_report(self) -> EmissionReport:
        return EmissionReport(self._measurements)

    def domain_share(self, domain: EmissionDomain) -> float:
        report = self.build_report()
        total = report.total_kg_co2e
        if total == 0:
            return 0.0
        return report.total_by_domain.get(domain, 0.0) / total

    def simulate_reduction(self, *, domain: EmissionDomain, efficiency_gain: float) -> float:
        domain_total = self.build_report().total_by_domain.get(domain, 0.0)
        eff = min(max(efficiency_gain, 0.0), 1.0)
        return domain_total * eff
