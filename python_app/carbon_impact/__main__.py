from __future__ import annotations

from rich.console import Console
from rich.prompt import Prompt

from .formatter import ReportFormatter
from .models import ActivityData, ActivityMeasurement, EmissionDomain, EmissionFactor, EmissionScope
from .recommendations import RecommendationEngine
from .storage import export_measurements_csv, save_measurements_json, load_measurements_json
from .sample_data import default_measurements
from .services import CarbonCalculator

console = Console()


def main() -> None:
    calculator = CarbonCalculator(default_measurements())
    formatter = ReportFormatter()

    console.print("[bold green]Plataforma de Huella de Carbono (Python CLI)\n[/]")

    while True:
        console.print("Selecciona una opción:")
        console.print("1) Ver resumen de emisiones")
        console.print("2) Agregar nueva medición")
        console.print("3) Simular reducción por dominio")
        console.print("4) Obtener recomendaciones")
        console.print("5) Listar mediciones registradas")
        console.print("6) Exportar inventario a CSV")
        console.print("7) Guardar/abrir inventario (JSON)")
        console.print("0) Salir")
        option = Prompt.ask("Opción", default="1")

        if option == "1":
            report = calculator.build_report()
            formatter.print_summary(report)
        elif option == "2":
            _handle_add_measurement(calculator)
        elif option == "3":
            _handle_simulation(calculator)
        elif option == "4":
            report = calculator.build_report()
            engine = RecommendationEngine(report)
            console.rule("[bold]Recomendaciones")
            for r in engine.recommendations():
                console.print(f"- {r}")
        elif option == "5":
            _print_measurements(calculator)
        elif option == "6":
            _handle_export_csv(calculator)
        elif option == "7":
            _handle_persistence(calculator)
        elif option == "0":
            console.print("Hasta pronto.")
            break
        else:
            console.print("[red]Opción no válida.[/]")


def _handle_add_measurement(calculator: CarbonCalculator) -> None:
    console.print("\n[bold]=== Nueva medición ===[/]")
    id_ = Prompt.ask("Identificador", default="act-auto")
    description = Prompt.ask("Descripción")

    domain = _choose_domain()
    scope = _choose_scope(domain)

    quantity = float(Prompt.ask("Cantidad registrada", default="1").replace(",", "."))
    unit = Prompt.ask("Unidad asociada (kWh, GB, minutos)")
    factor = float(Prompt.ask("Factor de emisión (kgCO2e por unidad)", default="0.01").replace(",", "."))
    factor_source = Prompt.ask("Fuente del factor de emisión")

    measurement = ActivityMeasurement(
        id=id_,
        description=description,
        domain=domain,
        scope=scope,
        activity_data=ActivityData(
            quantity=quantity,
            unit=unit,
            collection_method=Prompt.ask("Método de recolección de datos", default="Telemetría"),
        ),
        emission_factor=EmissionFactor(
            source=factor_source,
            unit=f"kgCO2e/{unit}",
            kg_co2e_per_unit=factor,
        ),
    )
    calculator.add_measurement(measurement)
    console.print("[green]Medición agregada correctamente.[/]")


def _handle_simulation(calculator: CarbonCalculator) -> None:
    console.print("\n[bold]=== Simulación de reducción ===[/]")
    domain = _choose_domain()
    efficiency = float(Prompt.ask("Porcentaje de mejora esperado (0-100)", default="15").replace(",", "."))
    reduction = calculator.simulate_reduction(domain=domain, efficiency_gain=max(0.0, min(1.0, efficiency / 100.0)))
    console.print(
        f"Reducción potencial: [bold]{reduction:,.2f}[/] kgCO2e en {domain.label}"
    )


def _choose_domain() -> EmissionDomain:
    console.print("\nSelecciona dominio:")
    for idx, d in enumerate(EmissionDomain):
        console.print(f"[{idx}] {d.label}")
    i = int(Prompt.ask("Dominio"))
    return list(EmissionDomain)[i]


def _choose_scope(domain: EmissionDomain) -> EmissionScope:
    console.print(f"\nSelecciona alcance para {domain.label}:")
    scopes = _scopes_for_domain(domain)
    for idx, s in enumerate(scopes):
        console.print(f"[{idx}] {s.label}")
    i = int(Prompt.ask("Alcance"))
    return scopes[i]


def _scopes_for_domain(domain: EmissionDomain) -> list[EmissionScope]:
    if domain is EmissionDomain.IT_INFRASTRUCTURE:
        return [
            EmissionScope.CLOUD_COMPUTE,
            EmissionScope.DATA_CENTER_FACILITIES,
            EmissionScope.HARDWARE_LIFECYCLE,
        ]
    if domain is EmissionDomain.SOFTWARE_LIFECYCLE:
        return [
            EmissionScope.DEVELOPMENT_WORKSTATIONS,
            EmissionScope.CI_CD_INFRASTRUCTURE,
            EmissionScope.TESTING_ENVIRONMENTS,
        ]
    return [
        EmissionScope.APPLICATION_HOSTING,
        EmissionScope.EDGE_DELIVERY,
        EmissionScope.USER_DEVICE_CONSUMPTION,
    ]


def _print_measurements(calculator: CarbonCalculator) -> None:
    console.print("\n[bold]=== Mediciones registradas ===[/]")
    for m in calculator.measurements:
        console.print(
            f"[bold]{m.id}[/] {m.description}\n"
            f"  Dominio: {m.domain.label}\n"
            f"  Alcance: {m.scope.label}\n"
            f"  Cantidad: {m.activity_data.quantity} {m.activity_data.unit}\n"
            f"  Factor: {m.emission_factor.kg_co2e_per_unit} {m.emission_factor.unit}\n"
            f"  Emisiones: {m.emissions_kg_co2e:.2f} kgCO2e\n"
        )


def _handle_export_csv(calculator: CarbonCalculator) -> None:
    path = Prompt.ask("Ruta del CSV de salida", default="export_measurements.csv")
    out = export_measurements_csv(path, calculator.measurements)
    console.print(f"[green]Inventario exportado a:[/] {out}")


def _handle_persistence(calculator: CarbonCalculator) -> None:
    action = Prompt.ask("¿Qué deseas hacer?", choices=["guardar", "abrir"], default="guardar")
    path = Prompt.ask("Ruta del archivo JSON", default="inventory.json")
    if action == "guardar":
        out = save_measurements_json(path, calculator.measurements)
        console.print(f"[green]Inventario guardado en:[/] {out}")
    else:
        loaded = load_measurements_json(path)
        if not loaded:
            console.print("[yellow]No se cargaron registros (archivo vacío o inexistente).[/]")
            return
        for m in loaded:
            calculator.add_measurement(m)
        console.print(f"[green]Se cargaron {len(loaded)} mediciones desde {path}.[/]")


if __name__ == "__main__":
    main()
