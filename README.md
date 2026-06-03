# Mascotas Perdidas (Flutter)

App para reportar mascotas perdidas/encontradas: **Web** (Edge, Chrome, navegador movil) y **Android (APK)**.

## Guia principal (Firebase + Facebook + APK)

Lee el archivo **[CONEXION_FIREBASE.md](CONEXION_FIREBASE.md)** paso a paso: Firebase, Facebook, reglas, cuenta admin y generacion del APK.

## Resumen rapido

1. Configura Firebase y copia valores a `lib/firebase_options.dart` (o usa `flutterfire configure`).
2. Activa **Email** y **Facebook** en Authentication.
3. Configura Meta (Facebook) y enlaza App ID / Secret con Firebase.
4. En Android, tras `flutter create . --platforms=android`, añade `strings.xml` y `meta-data` de Facebook (detalle en `CONEXION_FIREBASE.md`).
5. Ajusta `lib/config/app_constants.dart`: `facebookAppId` y `facebookClientToken`.
6. Admin por defecto: `adminpet13@mascotas.com` / `131313` (Firebase exige minimo 6 caracteres en contraseña).

## Scripts

- `scripts\build_apk.ps1` — genera el APK si ya tienes carpeta `android`.
- `scripts\build_apk_release.ps1` — ejecuta `flutter pub get`, `flutter create . --platforms=android` y `flutter build apk --release` (requiere Flutter en PATH).

## Comandos utiles

```bash
flutter pub get
flutter run -d edge
flutter build apk --release
flutter run -d chrome


# 1. Obtener dependencias
flutter pub get

# 2. Ejecutar en dispositivo/emulador
flutter run

# 3. O compilar APK
flutter build apk --release
```
