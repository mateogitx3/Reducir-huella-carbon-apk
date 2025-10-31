# Plataforma de Gestión de Huella de Carbono para la Industria del Software

Aplicación Flutter con una interfaz inspirada en entornos de bienestar digital (estilo HryFine) que ayuda a organizaciones de software a:

- Medir emisiones de carbono derivadas de la infraestructura de TI, el ciclo de vida del desarrollo y las operaciones en producción.
- Analizar hotspots de emisiones mediante reportes agrupados por dominio y alcance.
- Simular escenarios de reducción según iniciativas de eficiencia energética.
- Obtener recomendaciones accionables alineadas con prácticas de ingeniería de software sostenible.

## Requisitos previos

- [Flutter](https://docs.flutter.dev/get-started/install) 3.22 o superior (incluye Dart 3).

## Instalación

```powershell
cd APP
flutter pub get
```

## Ejecución de la interfaz Flutter

```powershell
# Ejecutar en dispositivo/emulador disponible (móvil, desktop o web)
flutter run

# Ejemplo para Windows desktop
flutter run -d windows

# Ejemplo para navegador (Chrome)
flutter run -d chrome
```

## Modo CLI (opcional)

Si deseas mantener la experiencia de línea de comandos:

```powershell
dart run bin/main.dart
```

## Funcionalidades principales

- **Panel visual:** Tarjetas interactivas con resumen total, dominios prioritarios y simulador de reducción.
- **Inventario navegable:** Lista de mediciones con metadatos clave y emisiones calculadas automáticamente.
- **Captura guiada:** Formulario con validaciones para registrar nuevas actividades y factores de emisión.
- **Motor de recomendaciones:** Acciones priorizadas para disminuir la "deuda de carbono" digital.

## Próximos pasos sugeridos

1. Conectar la ingesta de datos con APIs de proveedores cloud o herramientas DevOps.
2. Persistir mediciones en una base de datos o servicio remoto.
3. Integrar visualizaciones e informes exportables (PDF/CSV).
4. Automatizar la captura periódica de datos para seguimiento continuo.
