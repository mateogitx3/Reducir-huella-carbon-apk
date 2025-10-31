# Guía: Cómo quedó la app en HTML y cómo replicarlo

Esta guía explica de forma simple qué hicimos para que tu Aplicación Flutter se vea "dentro de una página HTML" en `localhost`, y cómo repetirlo para producción.

## Resumen en 30 segundos

- Compilamos la aplicación Flutter para Web (genera archivos estáticos HTML/JS/CSS/Assets).
- Copiamos ese build a `host_site/app/`.
- `host_site/index.html` muestra dos pestañas: una con la aplicación (en un `<iframe>`) y otra con información ambiental.
- Servimos `host_site/` con un servidor estático (por ejemplo, `py -m http.server`).

URL local: http://localhost:8080

## Estructura de carpetas

```
Aplicacion-Ambiental/
  APP/                # Proyecto Flutter
  host_site/
    index.html        # Página HTML con pestañas
    app/              # Aquí se copia el build web de Flutter
    README.md         # Instrucciones rápidas
    GUIDE.md          # Esta guía más detallada
    build_and_copy.ps1# Script que compila y copia
```

## ¿Qué hace el script `build_and_copy.ps1`?

1) Detecta la ubicación del proyecto Flutter (`APP/` o raíz del repo).
2) Ejecuta:
   - `flutter pub get`
   - `flutter build web --release` usando la variable `FLUTTER_WEB_RENDERER` para elegir renderizador (`html` o `canvaskit`).
   - Usa `--base-href /app/` para que los assets y rutas funcionen dentro de `host_site/app/`.
3) Copia la salida de `build/web/` a `host_site/app/` (con `robocopy /MIR`).

Comando típico en PowerShell:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
./host_site/build_and_copy.ps1 -Renderer html -BaseHref /app/
```

Si estás dentro de `APP/` puedes ejecutar:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
..\host_site\build_and_copy.ps1 -Renderer html -BaseHref /app/
```

## ¿Cómo servir en `localhost`?

Con Python 3 instalado:

```powershell
py -m http.server 8080 -d "host_site"
```

Luego abre en el navegador: http://localhost:8080

## Responsive y contador de visitas

Ya dejé el sitio host responsivo y con un contador básico de visitas:

- Responsivo
  - Media queries para ajustar padding, tamaño de títulos, y altura del iframe (`.app-frame`) en pantallas pequeñas.
  - La navegación de pestañas permite desplazamiento horizontal en móviles.
  - Respeta `prefers-reduced-motion` para reducir animaciones si el usuario lo prefiere.

- Contador de visitas (local)
  - Se muestra en un “pill” en el header.
  - Usa `localStorage` (`site_visit_count`) para contar visitas por navegador (no es global).
  - Funciona offline y sin backend.

Si necesitas un contador global (todas las visitas de todos los usuarios), considera una de estas opciones:

1) Analytics (recomendado por facilidad): Google Analytics, Plausible o similares.
   - Añade el script de la herramienta en `host_site/index.html` dentro de `<head>` siguiendo su documentación.

2) Backend/serverless propio (más flexible): Firebase Firestore/Supabase con una colección `visits`.
   - En `index.html` agrega el SDK, y en `DOMContentLoaded` incrementa un documento contador con una transacción.
   - Requiere configurar reglas de seguridad y CORS.

## ¿Cómo funciona el iframe?

En `host_site/index.html` hay un iframe que apunta a `./app/index.html`:

```html
<iframe class="app-frame" src="./app/index.html"></iframe>
```

- Todo el build de Flutter se aloja dentro de `host_site/app/`.
- Así evitamos mezclar el runtime de Flutter con los estilos/JS de la página host.

## Personalización de la pestaña "Información ambiental"

Edita `host_site/index.html` y cambia los textos, KPIs y secciones a tu contenido real. No afecta la app Flutter.

## Despliegue a producción

- Sube la carpeta `host_site/` a tu hosting (o su contenido al directorio público de tu servidor).
- La app Flutter debe quedar en `host_site/app/` (o en el subpath equivalente en tu hosting). Asegúrate de recompilar con el `--base-href` correcto si cambias el subpath.
- URL final de la app dentro de la página host: `https://tu-dominio.com/.../index.html` pestaña "Aplicación".

## Renderer y Base Href

- Renderer:
  - `html`: compatibilidad y peso menor (recomendado por simplicidad).
  - `canvaskit`: mayor fidelidad; exige servir WASM con `Content-Type: application/wasm`.
- Base Href (`--base-href`):
  - Debe coincidir con la ruta donde se aloja `app/` en tu servidor.
  - Ejemplo: si tu sitio vive en `https://dominio.com/empresa/` y la app en `https://dominio.com/empresa/app/`, usa `--base-href /empresa/app/`.

## Solución de problemas

- No se ve la app o hay 404 de assets:
  - Verifica que `host_site/app/index.html` exista y que compilaste con el `--base-href` correcto.
- "Could not find an option named --web-renderer":
  - Usa la variable `FLUTTER_WEB_RENDERER` en lugar del flag. El script ya lo hace por ti.
- "La ejecución de scripts está deshabilitada":
  - Ejecuta `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force` solo para la sesión.
- Rutas del Flutter Web (SPA):
  - Si usas rutas de tipo path, configura rewrites a `app/index.html` en tu servidor o usa hash strategy.

## Repetir el proceso

Cada vez que cambies el código Flutter:

1) Ejecuta el script de build+copy:

```powershell
./host_site/build_and_copy.ps1 -Renderer html -BaseHref /app/
```

2) Refresca el navegador en `http://localhost:8080`.

¡Listo! Tu app Flutter queda siempre incrustada en la página HTML con la pestaña de información ambiental al lado.

## Descarga de APK (Android) desde la página

- El CTA “Descargar APK (Android)” en `index.html` se muestra automáticamente para navegadores Android.
- Coloca el archivo en `host_site/downloads/app-release.apk`.
- Script de ayuda para copiar desde el build:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
./host_site/copy_apk.ps1
```

### Cómo generar el APK

Rápido (debug para pruebas internas):

```powershell
cd APP
flutter build apk --debug
```

Producción (release firmado):

1) Crea/usa un keystore y configura `android/key.properties` (no lo subas al repo).
2) Compila release:

```powershell
cd APP
flutter build apk --release
```

- El archivo quedará usualmente en `APP/build/app/outputs/flutter-apk/app-release.apk`.
- Si publicarás en Play Store, usa App Bundle:

```powershell
cd APP
flutter build appbundle --release
```

### Notas sobre distribución

- Descarga directa de APK requiere permitir “orígenes desconocidos” en el dispositivo.
- Para pruebas a testers, considera Firebase App Distribution o Google Play (tracks internas/alpha/beta).
- Firebase Hosting puede servir el APK como archivo estático; asegúrate de que el hosting no bloquee descargas de binarios grandes y tenga el `Content-Type` apropiado.