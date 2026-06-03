# 📱 Find Pet - Arquitectura Frontend & Backend

## 🎯 Resumen Ejecutivo

**Find Pet** es una aplicación móvil y web para reportar mascotas perdidas/encontradas. Usa **Flutter** (frontend) y **Firebase** (backend).

---

## 🖥️ **FRONTEND (Flutter)**

### ¿Qué es?
Interface visual que ven los usuarios. Funciona en móvil (Android) y web (Chrome, Edge).

### Pantallas Principales:
- **Login** - Autenticación con email, Google o Facebook
- **Home** - Grid de mascotas reportadas (filtro: perdida/encontrada)
- **Reportar** - Formulario para subir mascota + imagen
- **Detalles** - Ver mascota en pantalla completa
- **Perfil** - Cambiar tema (claro/oscuro), cerrar sesión

### Stack Tecnológico:
- **Lenguaje**: Dart
- **Framework**: Flutter 3.x
- **Gestión de estado**: Provider
- **Autenticación**: Firebase Auth
- **Base de datos**: Firestore (lectura)
- **Almacenamiento**: Firebase Storage (imágenes)

---

## ☁️ **BACKEND (Firebase)**

Firebase es un servicio en la nube que maneja toda la lógica de servidor. **No hay servidor propio**.

### Servicios Usados:

| Servicio | Función |
|----------|---------|
| **Authentication** | Login (email, Google, Facebook) |
| **Firestore** | Base de datos NoSQL (guardar datos de mascotas) |
| **Storage** | Almacenar imágenes en la nube |
| **Reglas de Seguridad** | Controlar quién puede leer/escribir |

---

## 🔄 **FLUJO: Reportar una Mascota Perdida**

```
┌─────────────────────────────────────────────────────────────┐
│ 1. Usuario abre app (Frontend - Flutter)                    │
│    - Selecciona imagen desde galería                        │
│    - Completa: Nombre, Descripción, Ubicación, Tipo        │
│    - Toca "Guardar Mascota"                                 │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│ 2. La app sube la imagen (Backend - Firebase Storage)       │
│    - Genera UUID único para la imagen                       │
│    - Sube archivo a: mascotas/{uuid}.jpg                    │
│    - Obtiene URL descargable de la imagen                   │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│ 3. La app guarda los datos (Backend - Firestore)            │
│    - Crea documento en colección "mascotas"                 │
│    - Almacena: nombre, descripción, ubicación, imagenUrl   │
│    - Usuario actual, tipo (perdida/encontrada), fecha       │
└─────────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────────┐
│ 4. La app muestra confirmación (Frontend)                   │
│    - Mensaje: "✅ Mascota guardada correctamente"          │
│    - Limpia formulario                                      │
│    - Otros usuarios ven el reporte en "Home"                │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔐 **Seguridad (Reglas de Firebase)**

### Firestore Rules
```
- Lectura: ✅ Usuario debe estar autenticado
- Crear mascota: ✅ Usuario debe estar autenticado
- Eliminar mascota: ✅ Solo el usuario que la creó
```

### Storage Rules
```
- Lectura: ✅ Usuario debe estar autenticado
- Subir imagen: ✅ Usuario debe estar autenticado (máx 5MB)
```

---

## 📊 **Estructura de Datos (Firestore)**

### Colección: `mascotas/`
```json
{
  "id": "abc123...",
  "nombre": "Huntleo",
  "descripcion": "Perro peruano, blanco y negro",
  "usuario": "user@example.com",
  "imagenUrl": "https://storage.googleapis.com/...",
  "ubicacion": "La Cabrera, Av 4 Calle 17",
  "tipo": "encontrada",
  "fecha": "2026-05-04"
}
```

---

## 🔄 **Flujo de Lectura (Ver Mascotas)**

```
Usuario abre "Home"
        ↓
Flutter escucha Firestore (en tiempo real)
        ↓
Firestore devuelve todas las mascotas del tipo seleccionado
        ↓
La app descarga imágenes desde Storage
        ↓
Muestra grid de tarjetas con foto, nombre, ubicación
```

---

## 🛠️ **Tecnologías Usadas**

| Capa | Tecnología |
|------|-----------|
| **Frontend** | Flutter / Dart |
| **Backend** | Firebase (Cloud) |
| **Base de Datos** | Firestore (NoSQL) |
| **Almacenamiento** | Google Cloud Storage |
| **Autenticación** | Firebase Auth |
| **Hosting** | Firebase Hosting (web) |

---

## 📱 **Plataformas Soportadas**

- ✅ **Android** (APK nativa)
- ✅ **Web** (Chrome, Edge, Firefox)
- ✅ **iOS** (posible con Flutter)

---

## 💡 **Ventajas de esta Arquitectura**

| Ventaja | Descripción |
|---------|-------------|
| **Sin servidor propio** | Firebase maneja todo |
| **Escalable** | Crece automáticamente |
| **Seguro** | Encriptación, reglas de seguridad |
| **Costo bajo** | Plan gratuito (Spark) + pago por uso |
| **Real-time** | Datos sincronizados en tiempo real |
| **Multiplataforma** | Código único para web + móvil |

---

## 📈 **Caso de Uso: Reportar Mascota**

```
1. Usuario se autentica (Firebase Auth)
2. Abre pantalla "Reportar"
3. Selecciona imagen + completa formulario
4. Sube imagen a Storage
5. Guarda documento en Firestore
6. App confirma guardado
7. Otros usuarios ven reporte en "Home" al instante
```

---

**Conclusión**: Find Pet es una app moderna que usa Firebase como backend, permitiendo que cualquier usuario reporte mascotas sin necesidad de un servidor tradicional.
