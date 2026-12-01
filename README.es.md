# Parcial Flutter — Accidentes Tuluá + CRUD Establecimientos

[**English**](README.md) | [Español](README.es.md)

**Estudiante:** José Alejandro Loaiza López  
**Curso:** Desarrollo Movil  
**Fecha:** Abril 2026

---

## 📋 Descripción del Proyecto

Aplicación Flutter con **dos módulos integrados**:

1. **Estadísticas de Accidentes de Tránsito en Tuluá** — Consume el dataset público de Datos Abiertos Colombia, procesa ~100,000 registros con un `Isolate` y visualiza 4 estadísticas con `fl_chart`.
2. **CRUD de Establecimientos** — Gestión completa (crear, listar, ver, editar, eliminar) de establecimientos consumiendo la API REST de Parqueadero, incluyendo carga de logo (imagen).

---

## 🌐 APIs Consumidas

### API 1 — Accidentes de Tránsito Tuluá (Datos Abiertos Colombia)

- **Base URL:** `https://www.datos.gov.co/resource/ezt8-5wyj.json`
- **Endpoint usado:** `GET ...ezt8-5wyj.json?$limit=100000`
- **Autenticación:** No requiere
- **Campos relevantes:** `clase_de_accidente`, `gravedad_del_accidente`, `barrio_hecho`, `dia`, `hora`, `area`, `clase_de_vehiculo`

**Ejemplo de respuesta JSON:**
```json
{
  "a_o": "2023",
  "fecha": "2023-01-03T00:00:00.000",
  "dia": "martes",
  "hora": "15:40:00",
  "area": "URBANA",
  "direccion_hecho": "CARRERA 21 CALLE 32",
  "barrio_hecho": "SAJONIA",
  "clase_de_accidente": "CHOQUE",
  "clase_de_servicio": "PARTICULAR",
  "gravedad_del_accidente": "CON HERIDOS",
  "clase_de_vehiculo": "MOTOCICLETA"
}
```

### API 2 — Establecimientos (API Parqueadero)

- **Base URL:** `https://parking.visiontic.com.co/api`
- **Documentación:** [Swagger Parqueadero](https://parking.visiontic.com.co/api/documentation)
- **Endpoints:**
  - `GET /establecimientos` — Listar todos
  - `GET /establecimientos/{id}` — Ver uno
  - `POST /establecimientos` — Crear (`multipart/form-data`)
  - `POST /establecimiento-update/{id}` — Actualizar
  - `DELETE /establecimientos/{id}` — Eliminar (borrado lógico)
- **Campos:** `nombre`, `nit`, `direccion`, `telefono`, `logo` (archivo de imagen)

**Ejemplo de respuesta JSON:**
```json
{
  "id": 1,
  "nombre": "Establecimiento Uno",
  "nit": "123456789",
  "direccion": "Calle Falsa 123",
  "telefono": "555-1234",
  "logo": "logos/establecimiento1.jpg",
  "estado": "A"
}
```

---

## ⚡ Future/async/await vs Isolate

### ¿Cuándo usar `Future/async/await`?
- **Operaciones I/O** como peticiones HTTP, lectura de archivos o acceso a bases de datos.
- Estas operaciones **no bloquean el hilo principal** porque son inherentemente asíncronas (el sistema operativo las maneja).
- Ejemplo: las llamadas con `Dio` a ambas APIs usan `async/await`.

### ¿Cuándo usar `Isolate`?
- **Procesamiento intensivo de CPU** como cálculos matemáticos, parsing de grandes conjuntos de datos o transformaciones complejas.
- Si se ejecutan en el hilo principal, bloquean el renderizado y provocan **jank** (caídas de FPS).

### ¿Por qué se eligió Isolate para las estadísticas?
El endpoint de accidentes devuelve **~100,000 registros JSON**. Iterar sobre todos ellos para calcular 4 estadísticas (distribución por clase, gravedad, top barrios y día de la semana) es una operación **CPU-bound** que puede tardar cientos de milisegundos. Con `Isolate.run()` este trabajo se ejecuta en un hilo separado, manteniendo la UI completamente fluida.

```dart
// Se imprime en consola para evidenciar el Isolate:
// "[Isolate] Iniciado — N registros recibidos"
// "[Isolate] Completado en X ms"
```

---

## 🏗️ Arquitectura y Estructura del Proyecto

```
lib/
├── main.dart                          # Punto de entrada, configuración de tema claro
├── models/
│   ├── accidente_model.dart           # Modelo Accidente (fromJson)
│   ├── establecimiento_model.dart     # Modelo Establecimiento (fromJson/toJson)
│   └── estadisticas_model.dart        # Modelo EstadisticasAccidentes (fromMap)
├── services/
│   ├── accidente_service.dart         # Consumo API Datos Abiertos con Dio
│   └── establecimiento_service.dart   # CRUD API Parqueadero con Dio
├── isolates/
│   └── accidentes_isolate.dart        # Función de procesamiento en Isolate
├── routes/
│   └── app_router.dart                # Configuración de go_router
└── views/
    ├── dashboard_view.dart            # Home con cards de acceso a módulos
    ├── estadisticas_view.dart         # 4 gráficas con fl_chart
    ├── establecimientos_list_view.dart # ListView.builder con skeleton
    ├── establecimiento_detail_view.dart # Detalle + editar/eliminar
    └── establecimiento_form_view.dart  # Formulario crear/editar con image_picker
```

### Separación de capas
| Capa | Responsabilidad |
|------|----------------|
| `models/` | Estructuras de datos con serialización JSON |
| `services/` | Toda la lógica de red (Dio). No hay HTTP en widgets |
| `isolates/` | Procesamiento pesado fuera del hilo principal |
| `routes/` | Configuración declarativa de navegación |
| `views/` | Widgets de UI con gestión de estados |

---

## 🧭 Rutas implementadas con go_router

| Ruta | Nombre | Pantalla | Parámetros |
|------|--------|----------|------------|
| `/` | `dashboard` | Dashboard principal | — |
| `/estadisticas` | `estadisticas` | 4 gráficas de accidentes | — |
| `/establecimientos` | `establecimientos` | Listado de establecimientos | — |
| `/establecimientos/crear` | `establecimiento-crear` | Formulario de creación | — |
| `/establecimientos/:id` | `establecimiento-detalle` | Detalle de establecimiento | `id` (path) |
| `/establecimientos/:id/editar` | `establecimiento-editar` | Formulario de edición | `id` (path) |

### Paso de parámetros
- El `id` del establecimiento se pasa como **path parameter** (`pathParameters`).
- `context.pushNamed('establecimiento-detalle', pathParameters: {'id': est.id.toString()})`
- Al regresar de crear/editar/eliminar, se llama `_loadData()` para refrescar la vista.

---

## 📦 Paquetes utilizados

| Paquete | Uso |
|---------|-----|
| `dio` | Consumo de ambas APIs REST |
| `go_router` | Navegación declarativa entre pantallas |
| `flutter_dotenv` | Variables de entorno (URLs base en `.env`) |
| `fl_chart` | Gráficas PieChart y BarChart |
| `skeletonizer` | Efecto skeleton durante la carga |
| `image_picker` | Selección de logo desde galería o cámara |

---

## 🚀 Cómo ejecutar

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/jose-alejandro-loaiza-lopez/tulua-traffic-accidents.git
   ```

2. Instalar dependencias:
   ```bash
   flutter pub get
   ```

3. Verificar que existe el archivo `.env` en la raíz con:
   ```
   API_ACCIDENTES_URL=https://www.datos.gov.co/resource/ezt8-5wyj.json
   API_PARKING_URL=https://parking.visiontic.com.co/api
   ```

4. Ejecutar la aplicación:
   ```bash
   flutter run
   ```

---

## 📸 Capturas de pantalla

Panel Principal

![Dashboard](Screenshots/Screenshot_2026-04-23-16-42-40-162_com.example.tulua-traffic-accidents.jpg)

Estadisticas

![Estadisticas](Screenshots/Screenshot_2026-04-23-16-42-43-792_com.example.tulua-traffic-accidents.jpg)
![Estadisticas](Screenshots/Screenshot_2026-04-23-16-42-49-523_com.example.tulua-traffic-accidents.jpg)

Establecimientos CRUD

Ver
![Establecimientos](Screenshots/Screenshot_2026-04-23-16-43-01-566_com.example.tulua-traffic-accidents.jpg)
Crear
![Establecimientos](Screenshots/Screenshot_2026-04-23-16-44-11-137_com.example.tulua-traffic-accidents.jpg)
Ver detalles
![Establecimientos](Screenshots/Screenshot_2026-04-23-16-44-21-372_com.example.tulua-traffic-accidents.jpg)
Editar
![Establecimientos](Screenshots/Screenshot_2026-04-23-16-44-27-036_com.example.tulua-traffic-accidents.jpg)
Eliminar
![Establecimientos](Screenshots/Screenshot_2026-04-23-16-44-32-650_com.example.tulua-traffic-accidents.jpg)


---

## 🔀 Flujo GitFlow

- `main` — rama estable
- `dev` — rama de integración
- `feature/parcial_flutter_final` — rama de desarrollo del parcial
- Commits atómicos con prefijos: `feat:`, `fix:`, `docs:`, etc.
- Pull Request: `feature/parcial_flutter_final → dev → main`

