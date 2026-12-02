# Permisos necesarios

## Android — android/app/src/main/AndroidManifest.xml

Antes de la etiqueta `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Dentro de la etiqueta `<application>` agrega el atributo para permitir `http://` (sin https):

```xml
<application
    android:usesCleartextTraffic="true"
    ... >
```

> image_picker usa la app de cámara del sistema, así que no hace falta declarar el permiso CAMERA.

## iOS — ios/Runner/Info.plist

```xml
<key>NSCameraUsageDescription</key>
<string>La app necesita la cámara para tomar fotos.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>La app necesita acceso a tus fotos.</string>
```
