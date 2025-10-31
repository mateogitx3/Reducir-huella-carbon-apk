# Carbon Impact (Python CLI)

CLI en Python para medir, analizar y optimizar la huella de carbono del software. Replica la lógica del proyecto Dart/Flutter con una experiencia en terminal basada en Rich.

## Requisitos

- Python 3.10+
- (Opcional) Virtual env activado del workspace (se configuró `.venv` automáticamente)

## Instalación rápida

```powershell
cd python_app
python -m pip install -r requirements.txt
```

Si estás en este workspace, ya se configuró un entorno virtual en `.venv`. Para asegurarte de usarlo:

```powershell
# Windows PowerShell
. ..\.venv\Scripts\Activate.ps1
```

## Ejecutar

```powershell
# Desde la carpeta python_app
python -m carbon_impact
```

## Funciones

- Resumen de emisiones (total, por dominio y por alcance)
- Alta de mediciones
- Simulación de reducción por dominio
- Recomendaciones accionables
- Exportar inventario a CSV
- Guardar/Cargar inventario en JSON

## Notas

- La base de datos de ejemplo está en `carbon_impact/sample_data.py`.
- Los modelos y servicios están en `carbon_impact/models.py` y `carbon_impact/services.py`.
- La experiencia en Flutter se mantiene en `APP/` y puede ejecutarse en paralelo.
