from __future__ import annotations

from rich.console import Console
from rich.table import Table

from .services import EmissionReport


class ReportFormatter:
    def __init__(self) -> None:
        self.console = Console()

    def print_summary(self, report: EmissionReport) -> None:
        self.console.rule("[bold green]Resumen de Emisiones")
        self.console.print(f"Total: [bold]{report.total_kg_co2e:,.2f}[/] kgCO2e")

        table_d = Table(title="Por Dominio", show_header=True, header_style="bold")
        table_d.add_column("Dominio")
        table_d.add_column("kgCO2e", justify="right")
        for domain, value in report.total_by_domain.items():
            table_d.add_row(domain.label, f"{value:,.2f}")
        self.console.print(table_d)

        table_s = Table(title="Por Alcance", show_header=True, header_style="bold")
        table_s.add_column("Alcance")
        table_s.add_column("kgCO2e", justify="right")
        for scope, value in report.total_by_scope.items():
            table_s.add_row(scope.label, f"{value:,.2f}")
        self.console.print(table_s)
