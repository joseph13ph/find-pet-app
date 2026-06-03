# Conectar Firebase y Facebook con Mascotas Perdidas

## 1. Crear proyecto en Firebase

1. Entra a [Firebase Console](https://console.firebase.google.com/).
2. **Crear proyecto** y sigue el asistente.
3. En la pantalla del proyecto: **Agregar app**:
   - **Web** (icono `</>`): copia la configuracion (apiKey, appId, etc.).
   - **Android**: usa un **nombre de paquete** fijo, por ejemplo `com.mascotasperdidas.app` (debe coincidir con el de tu proyecto Flutter cuando generes la carpeta `android`).

## 2. Poner la config en la app (recomendado: FlutterFire CLI)

Con Flutter en el PATH:

```powershell
dart pub global activate flutterfire_cli
cd "c:\Users\AQuilezZ\Music\proyecto find pet"
flutterfire configure
```

Esto rellena `lib/firebase_options.dart` automaticamente.

**Manual:** edita `lib/firebase_options.dart` y sustituye `YOUR_*` por los valores de **Project settings** en Firebase (seccion *Your apps*).

## 3. Authentication

1. Firebase Console → **Build** → **Authentication** → **Sign-in method**.
2. Activa **Correo electronico / contraseña**.
3. Activa **Facebook**:
   - Necesitas el **App ID** y **App Secret** de Meta (paso 4).
   - Pega el **App Secret** en Firebase.
   - Copia las **URL de devolucion de llamada OAuth** que muestra Firebase y pegalas en la configuracion de Facebook (paso 4).
4. Activa **Google**:
   - En el mismo listado de proveedores, activa **Google** y guarda.
   - Para **Android**: en la ficha de Google, copia el **Web client ID** (termina en `.apps.googleusercontent.com`) y pegalo en `lib/config/app_constants.dart` como `googleWebClientId` (recomendado para obtener `idToken` en el movil).
   - Anade la **huella SHA-1** de tu keystore de debug en Firebase (Project settings → tu app Android) para que Google Sign-In funcione en el APK de desarrollo.

## 4. Facebook (Meta for Developers)

1. Entra a [developers.facebook.com](https://developers.facebook.com/) → **Mis apps** → **Crear app** (tipo **Consumidor** o la que permita *Facebook Login*).
2. Anade el producto **Facebook Login**.
3. **Facebook Login** → **Configuracion**:
   - **URI de redireccionamiento OAuth validos:** las que te dio Firebase (por ejemplo `https://TU-PROYECTO.firebaseapp.com/__/auth/handler`).
4. **Configuracion** → **Basica**: copia **ID de aplicacion** y **Clave secreta** (para Firebase).
5. Opcional **Token del cliente** (Android): Configuracion → Avanzado.

### En el codigo Dart

Edita `lib/config/app_constants.dart`:

- `facebookAppId`: tu ID numerico de la app de Facebook.
- `facebookClientToken`: el token de cliente de Meta (recomendado en Android).

En **Web**, el inicio con Facebook usa `signInWithPopup` de Firebase; solo hace falta tener Facebook bien enlazado en Firebase (paso 3).

### En Android (después de `flutter create . --platforms=android`)

1. Abre `android/app/src/main/res/values/strings.xml` (crealo si no existe) y anade:

```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="facebook_app_id">TU_ID_NUMERICO_AQUI</string>
    <string name="fb_login_protocol_scheme">fbTU_ID_NUMERICO_AQUI</string>
    <string name="facebook_client_token">TU_CLIENT_TOKEN_AQUI</string>
</resources>
```

2. En `android/app/src/main/AndroidManifest.xml`, dentro de `<application ...>`:

```xml
<meta-data
    android:name="com.facebook.sdk.ApplicationId"
    android:value="@string/facebook_app_id" />
<meta-data
    android:name="com.facebook.sdk.ClientToken"
    android:value="@string/facebook_client_token" />
```

3. El **nombre del paquete** de la app Android en Firebase y en Meta debe ser el mismo que `applicationId` en `android/app/build.gradle` (por ejemplo `com.mascotasperdidas.app`).

## 5. Firestore y Storage

1. **Firestore Database** → crear base en modo prueba o con reglas; luego publica el archivo `firestore.rules` de este repo (Firebase Console → Firestore → Reglas).
2. **Storage** → activar; publica `storage.rules`.

## 6. Indice compuesto (si Firebase lo pide)

Si al filtrar mascotas aparece un error de indice, crea el indice que sugiere el enlace del error:

- Coleccion: `mascotas`
- Campos: `tipo` (Ascendente), `fecha` (Descendente)

## 7. Cuentas por defecto en la app

En `lib/config/app_constants.dart`:

### Administrador

- Correo: `adminpet13@mascotas.com`
- Contraseña: `131313` (Firebase exige minimo 6 caracteres).

### Cuenta interna (invitado, sin registrarse)

- Correo: `invitado@mascotas.com`
- Contraseña: `mascotas2026`

En la pantalla de login hay un boton **“Entrar con cuenta interna (invitado)”** que inicia sesion con esos datos.

Al arrancar la app, `ensureBootstrapUsers()` intenta **crear** admin e invitado si no existen. Si ya los creaste en la consola, no pasa nada.

Los correos con permisos de **admin** en reglas son: `admin@mascotas.com` y `adminpet13@mascotas.com` (el invitado **no** es admin).

## 8. Generar el APK para pasarlo al celular

Necesitas **Flutter** y **Android SDK** instalados (Android Studio solo para SDK y licencias, o solo commandlinetools).

En PowerShell, desde la carpeta del proyecto:

```powershell
flutter pub get
flutter create . --platforms=android
flutter build apk --release
```

El APK queda en:

`build\app\outputs\flutter-apk\app-release.apk`

Copialo al telefono e instalalo (permite “origenes desconocidos” si te lo pide).

Tambien puedes ejecutar el script incluido (si Flutter esta en el PATH):

```powershell
.\scripts\build_apk.ps1
```

## 9. Probar en el navegador (Edge)

```powershell
flutter run -d edge
```

O compilar web:

```powershell
flutter build web
```

y sube la carpeta `build/web` a Firebase Hosting u otro hosting.

---

Si algo falla, revisa la consola de Firebase **Authentication** (errores de proveedor) y **Facebook Login** en Meta (URIs de redireccion y dominios validos).
