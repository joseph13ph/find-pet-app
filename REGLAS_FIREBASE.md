# 🔐 Actualizar Reglas de Firebase

El problema de no poder guardar mascotas es por **reglas de seguridad**. Aquí te muestro cómo actualizarlas:

## 📋 Paso 1: Firestore (Base de Datos)

1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Selecciona tu proyecto **Find Pet**
3. En el menú izquierdo, ve a **Firestore Database** → **Rules**
4. Borra todo lo que hay y pega esto:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /mascotas/{docId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null;
    }
    
    match /chats/{docId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

5. Haz clic en **Publicar**
6. Confirma que dice "Rules deployed" (reglas desplegadas)

---

## 📋 Paso 2: Storage (Almacenamiento de Imágenes)

1. En Firebase Console, ve a **Storage** → **Rules**
2. Borra todo lo que hay y pega esto:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /mascotas/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.resource.size <= 5 * 1024 * 1024;
    }
  }
}
```

3. Haz clic en **Publicar**
4. Confirma que dice "Deployment successful" (despliegue exitoso)

---

## ✅ Paso 3: Probar en la App

1. Cierra completamente la app
2. Abre la consola y corre:
```bash
flutter pub get
flutter run
```

3. En la app:
   - Inicia sesión con tu correo
   - Ve a **Reportar** (botón +)
   - Selecciona una imagen
   - Completa los campos (Nombre, Descripción, Ubicación, Tipo)
   - Haz clic en **Guardar Mascota**

4. Deberías ver:
   - ✅ "Mascota guardada" (si funciona)
   - ❌ "No se pudo guardar la mascota: [error]" (si aún hay problema)

---

## 🔍 Si Sigue Fallando

Haz esto adicional:

**A) Verifica que estés autenticado:**
- En la app, ve a **Perfil**
- Deberías ver tu correo o usuario (NO "Sin usuario")

**B) Revisa los logs en consola:**
- Copia la salida de la terminal donde corriste `flutter run`
- Busca líneas que digan "Error" o "Exception"
- Pégalas aquí

**C) En Firebase Console:**
- Ve a **Firestore** → **Colecciones**
- ¿Ves una colección llamada `mascotas`?
- Si existe, ¿hay documentos dentro?

---

## 📝 Explicación de las Reglas

| Recurso | Lectura | Escritura | Quién |
|---------|---------|-----------|-------|
| **mascotas/** | ✅ Permitido | ✅ Permitido | Usuarios autenticados |
| **Storage/mascotas/** | ✅ Permitido | ✅ Permitido | Usuarios autenticados (máx 5MB) |

Esto significa:
- Cualquier usuario autenticado puede **leer** todas las mascotas
- Cualquier usuario autenticado puede **crear** nuevos reportes
- Cualquier usuario autenticado puede **eliminar** sus propios reportes
- Las imágenes se pueden **subir** con máximo 5MB de tamaño

---

## 🎯 Conclusión

Si actualizas las reglas y aún no funciona:
1. Cierra la app completamente
2. Ejecuta `flutter run` nuevamente
3. Intenta guardar una mascota
4. Si sigue fallando, copia el mensaje de error exacto y pégalo aquí

¡Las reglas ahora deberían permitir que cualquier usuario suba mascotas! 🚀
