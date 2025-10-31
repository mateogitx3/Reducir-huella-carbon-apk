from __future__ import annotations

import json
import csv
from dataclasses import asdict
from pathlib import Path
from typing import Iterable, List

from .models import ActivityMeasurement, ActivityData, EmissionFactor, EmissionDomain, EmissionScope


def export_measurements_csv(path: str | Path, measurements: Iterable[ActivityMeasurement]) -> Path:
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow([
            "id",
            "domain",
            "scope",
            "description",
            "quantity",
            "quantity_unit",
            "collection_method",
            "factor",
            "factor_unit",
            "factor_source",
            "emissions_kg_co2e",
        ])
        for m in measurements:
            writer.writerow([
                m.id,
                m.domain.value,
                m.scope.value,
                m.description,
                m.activity_data.quantity,
                m.activity_data.unit,
                m.activity_data.collection_method,
                m.emission_factor.kg_co2e_per_unit,
                m.emission_factor.unit,
                m.emission_factor.source,
                m.emissions_kg_co2e,
            ])
    return path


def save_measurements_json(path: str | Path, measurements: Iterable[ActivityMeasurement]) -> Path:
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    payload = [
        {
            "id": m.id,
            "domain": m.domain.value,
            "scope": m.scope.value,
            "description": m.description,
            "activity_data": asdict(m.activity_data),
            "emission_factor": {
                "source": m.emission_factor.source,
                "unit": m.emission_factor.unit,
                "kg_co2e_per_unit": m.emission_factor.kg_co2e_per_unit,
            },
        }
        for m in measurements
    ]
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    return path


def load_measurements_json(path: str | Path) -> List[ActivityMeasurement]:
    path = Path(path)
    if not path.exists():
        return []
    data = json.loads(path.read_text(encoding="utf-8"))
    measurements: List[ActivityMeasurement] = []
    for item in data:
        m = ActivityMeasurement(
            id=item["id"],
            domain=EmissionDomain(item["domain"]),
            scope=EmissionScope(item["scope"]),
            description=item.get("description", ""),
            activity_data=ActivityData(**item["activity_data"]),
            emission_factor=EmissionFactor(**item["emission_factor"]),
        )
        measurements.append(m)
    return measurements
