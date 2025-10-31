# Host estático para la Aplicación Ambiental

Este sitio HTML integra tu app Flutter (en un iframe) y una pestaña adicional de información ambiental.

Estructura:

```
host_site/
  index.html        # Pestañas: Aplicación (iframe) e Información ambiental
  app/              # Aquí debes copiar el build web de Flutter (contenido de APP/build/web)
```

## 1) Habilitar y probar Web (una vez)

```powershell
flutter config --enable-web
flutter doctor
```

Probar en Chrome (opcional):

```powershell
cd "APP"
flutter run -d chrome
```

## 2) Construir el app Flutter para Web

Decide el `base-href` según dónde servirás el app. Si este sitio se sirve en la raíz del dominio y el build estará en `/app/`, usa:

```powershell
cd "APP"
# Si tu versión de Flutter no reconoce --web-renderer, usa la variable de entorno:
$env:FLUTTER_WEB_RENDERER = "html"
flutter build web --release --base-href /app/
```

Notas:
- Renderer `html` es el más simple. Si eliges `canvaskit`, asegúrate de que el servidor sirva WASM con `Content-Type: application/wasm`.
- Si vas a publicar el sitio bajo un subpath (ej: `https://tu-dominio.com/empresa/`), y el app estará en `https://tu-dominio.com/empresa/app/`, entonces usa `--base-href /empresa/app/`.

## 3) Copiar el build al host

Copia TODO el contenido de `APP/build/web/` dentro de `host_site/app/`.

```powershell
# Desde la raíz del repo
if (-Not (Test-Path "host_site/app")) { New-Item -ItemType Directory -Path "host_site/app" | Out-Null }
Copy-Item -Path "APP/build/web/*" -Destination "host_site/app/" -Recurse -Force
```

Verifica que exista `host_site/app/index.html` tras copiar.

Atajo: script automatizado (recomendado)

Si prefieres automatizar la compilación y copiado, usa el script `host_site/build_and_copy.ps1`.

Permitir scripts solo en esta sesión y ejecutar el script:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
./host_site/build_and_copy.ps1 -Renderer html -BaseHref /app/
```

O, en una sola línea usando PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\host_site\build_and_copy.ps1 -Renderer html -BaseHref /app/
```

El script detecta automáticamente si tu proyecto Flutter está en `APP/` o en la raíz.

## 4) Probar localmente

Sirve la carpeta `host_site/` con un servidor estático y abre `http://localhost:8080`:

- Con Python 3 (si lo tienes):

```powershell
py -m http.server 8080 -d "host_site"
```

- Con Node.js (si lo tienes):

```powershell
npx http-server "host_site" -p 8080 --cors
```

Abre en el navegador `http://localhost:8080` y cambia de pestaña para ver la app y la información.

## 5) Despliegue

- Sube la carpeta `host_site/` al hosting (o solo su contenido al directorio público de tu servidor).
- Asegúrate de conservar la relación `index.html` (host) → `app/` (build de Flutter).
- Si usas CanvasKit, verifica MIME de WASM y CORS.

### Opción recomendada: Firebase Hosting (rápido y gratis)

1) Requisitos: Node.js/NPM instalados.
2) Instala CLI y haz login:

```powershell
npm install -g firebase-tools
firebase login
```

3) Inicializa Hosting en este repo (crea el proyecto si no existe):

```powershell
firebase init hosting
# Elige tu proyecto
# Public directory: host_site
# Configurar como SPA: No (ya tenemos `firebase.json` con rewrites para /app/**)
# Sobrescribir index.html: No
```

4) Despliega:

```powershell
firebase deploy
```

Listo: obtendrás una URL pública (HTTPS). El botón “Descargar APK” servirá `downloads/app-release.apk` con cabecera de descarga.

Notas:
- Este repo ya incluye `firebase.json` con:
  - `public: host_site`
  - `rewrites` para `/app/** → /app/index.html` (deep links de Flutter Web)
  - Cabeceras de caché para assets y `Content-Disposition: attachment` para APK.

### Alternativas rápidas (sin pagar plan)

- Cloudflare Pages (recomendado si no usas GitHub Releases):
  1) Crea un proyecto “Upload assets”.
  2) Sube la carpeta `host_site/` completa.
  3) Nuestro archivo `_headers` ya fuerza descarga del APK y pone tipos correctos.

- Netlify (muy simple):
  1) Ve a https://app.netlify.com/drop
  2) Arrastra la carpeta `host_site/` completa.
  3) El archivo `_headers` activa `Content-Disposition: attachment` para el APK.

- GitHub Releases (mantener Firebase Hosting y alojar el APK fuera):
  1) Sube `app-release.apk` como asset de un Release en tu repo.
  2) Copia el enlace directo del asset (termina en `/download/<tag>/app-release.apk`).
  3) En `host_site/index.html`, define la URL para el botón agregando antes de `</body>`:

```html
<script>
  window.APK_URL = 'https://github.com/<owner>/<repo>/releases/download/<tag>/app-release.apk';
</script>
```

Con esto, el botón “Descargar APK (Android)” usará esa URL pública. En desarrollo local seguirá apuntando a `./downloads/app-release.apk`.

## 6) Personalización

- Edita `host_site/index.html` para cambiar textos, KPIs y estilos.
- Ajusta la altura del iframe modificando la clase `.app-frame`.
- Si el build de Flutter se sirve desde otra ruta, actualiza el `src` del iframe y recompila con el `--base-href` correcto.

## 7) Problemas comunes

- Assets no cargan / 404: Revisa que `--base-href` coincida con la ruta final donde vive la carpeta `app/`.
- PWA/Service Worker: El build web puede registrar un SW. Permanece dentro de `app/`. Si no lo deseas, compila con `--pwa-strategy=none`.
- Rutas del Flutter Web: Si usas rutas de tipo path, configura rewrites a `app/index.html` en tu servidor o usa hash strategy.

### Error: "la ejecución de scripts está deshabilitada en este sistema"

Si ves un error como:

```
... porque la ejecución de scripts está deshabilitada en este sistema
```

Habilita temporalmente la ejecución de scripts solo para la sesión actual y vuelve a ejecutar el script:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
```

Nota: Para servir el sitio con Python no es necesario activar un entorno virtual (`.venv`). Puedes usar:

```powershell
py -m http.server 8080 -d "host_site"
```

### No se reconoce la ruta del script

Si estás dentro de la carpeta `APP\` y quieres ejecutar el script ubicado en `host_site\`, usa la ruta relativa correcta:

```powershell
# Desde APP/ vuelve a la raíz (donde está host_site/)
cd ..
./host_site/build_and_copy.ps1 -Renderer html -BaseHref /app/

# O, ejecuta directamente con ruta relativa desde APP/
..\host_site\build_and_copy.ps1 -Renderer html -BaseHref /app/
```

## 8) Descargar APK de Android desde la página

- El botón “Descargar APK (Android)” aparece automáticamente en dispositivos Android.
- Ruta esperada del archivo: `host_site/downloads/app-release.apk`.
- Para copiar el APK release al sitio, puedes usar:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
./host_site/copy_apk.ps1
```

Si no existe el APK, compila primero:

```powershell
cd APP
flutter build apk --release
cd ..
```

Notas:
- Para Play Store usa `flutter build appbundle` y sube el `.aab`.
- Para descarga directa fuera de la tienda, firma el APK de release y recuerda que el usuario deberá permitir “orígenes desconocidos”.
 - En Firebase Hosting, el archivo `downloads/app-release.apk` se sirve con `Content-Disposition: attachment` para forzar la descarga.
