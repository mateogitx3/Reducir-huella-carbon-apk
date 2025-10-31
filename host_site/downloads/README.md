# Descargas (APK)

Coloca aquí el APK de Android para que el botón de descarga en `index.html` funcione:

- Nombre sugerido: `app-release.apk`
- Ruta final: `host_site/downloads/app-release.apk`

Puedes usar el script de ayuda para copiarlo desde la carpeta de build:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
./host_site/copy_apk.ps1
```

Si el script no encuentra el APK, compila primero:

```powershell
cd APP
flutter build apk --release
cd ..
```

Notas:
- Para publicar en Play Store usa `flutter build appbundle` y sube el `.aab` en lugar del `.apk`.
- Para distribución directa fuera de la tienda, firma el APK en release y advierte a los usuarios que deben permitir “instalar apps de orígenes desconocidos”.
