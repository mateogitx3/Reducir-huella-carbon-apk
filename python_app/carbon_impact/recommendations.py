from __future__ import annotations

from typing import List

from .models import EmissionDomain
from .services import EmissionReport


class RecommendationEngine:
    def __init__(self, report: EmissionReport) -> None:
        self._report = report

    def recommendations(self) -> List[str]:
        total = self._report.total_kg_co2e
        if total == 0:
            return [
                "No se registran emisiones. Valida que los datos de actividad estén completos.",
            ]

        actions: List[str] = []
        top_entries = sorted(self._report.total_by_domain.items(), key=lambda x: x[1], reverse=True)
        if top_entries:
            domain, value = top_entries[0]
            share = (value / total) * 100
            actions.append(f"Prioriza el dominio {domain.label} (representa {share:.1f}% de la huella).")
            actions.extend(self._domain_playbook(domain))

        actions.extend(self._scope_hotspots())
        return actions

    def _scope_hotspots(self) -> List[str]:
        scope_entries = [(k, v) for k, v in self._report.total_by_scope.items() if v > 0]
        scope_entries.sort(key=lambda kv: kv[1], reverse=True)
        return [
            f"Revisa el alcance {scope.label}: {value:.2f} kgCO2e."
            for scope, value in scope_entries[:3]
        ]

    def _domain_playbook(self, domain: EmissionDomain) -> List[str]:
        if domain is EmissionDomain.IT_INFRASTRUCTURE:
            return [
                "Evalúa migrar cargas a regiones cloud con menor factor de emisión.",
                "Implementa políticas de apagado automático para entornos no productivos.",
                "Monitorea el PUE (Power Usage Effectiveness) de los centros de datos.",
            ]
        if domain is EmissionDomain.SOFTWARE_LIFECYCLE:
            return [
                "Optimiza pipelines de CI/CD para evitar ejecuciones redundantes.",
                "Virtualiza laboratorios de prueba bajo demanda en vez de mantenerlos encendidos.",
                "Promueve programación eficiente en estaciones de trabajo de alto consumo.",
            ]
        # RUNTIME_OPERATIONS
        return [
            "Activa escalado automático para reducir servidores ociosos.",
            "Habilita caching perimetral y compresión para disminuir transferencia.",
            "Optimiza el código para reducir ciclos de CPU y consumo energético.",
        ]
