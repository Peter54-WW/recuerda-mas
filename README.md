<div align="center">

# 🧠 Recuerda Más

**Tu día, ordenado por áreas de vida.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Estado](https://img.shields.io/badge/estado-en%20desarrollo-orange?style=for-the-badge)

</div>

---

## 📑 Contenido

1. [Descripción breve](#1-descripción-breve)
2. [Roles de usuario y dashboards](#2-roles-de-usuario-y-dashboards)
3. [Manejo de estado elegido (y por qué)](#3-manejo-de-estado-elegido-y-por-qué)
4. [Cómo ejecutar la app](#4-cómo-ejecutar-la-app)
5. [Demostración al docente](#5-demostración-al-docente)
6. [Screenshots](#6-screenshots)

---

## 1. Descripción breve

**Recuerda Más** es una app móvil hecha con **Flutter** para gestionar pendientes por **áreas de vida**: Trabajo, Hogar, Estudio y Finanzas. En lugar de abrir cuatro listas distintas, el usuario ve en un solo lugar qué sigue, qué ya hizo hoy y cuánto avance lleva.

### ✨ Funciones principales

- Splashscreen, bienvenida, registro e inicio de sesión con validaciones.
- Dashboard distinto según el tipo de usuario.
- Lista de tareas con filtros (**Hoy**, **Semana**, **Todas**, **Hechas**).
- Detalle de tarea con pasos que se marcan, agregan, editan y eliminan, y notas.
- Formulario de **crear y editar tareas** (título, nota, área, fecha, hora opcional, prioridad y pasos), con **archivar** y **eliminar** con confirmación.
- **Mis áreas**: crear, editar (nombre y color), archivar, restaurar y eliminar áreas propias.
- **Recordatorios**: crear, editar, activar/desactivar y eliminar avisos (tipo y hora) y editar el horario sin avisos (puede cruzar la medianoche).
- **Modo enfoque** con duración a elegir (15, 25, 45, 60 min o a medida) e **historial de sesiones**.
- **Perfil**: editar nombre y correo, apariencia (claro, oscuro o automático) y eliminar la cuenta con confirmación y contraseña.
- **Recuperar acceso** desde el inicio de sesión (código de verificación + contraseña nueva).
- **Roles** Administrador, Cliente y Operador/Invitado con permisos validados en el dominio, y panel de administración.
- **Persistencia local** con `shared_preferences`: cuentas, sesión, rol y tareas por usuario.
- Seguridad básica: la contraseña se guarda como hash **SHA-256 con sal**.

### 🧱 Arquitectura

Capas `domain` / `data` / `presentation` con ViewModels.

```
lib/
├── main.dart
├── app.dart                  # Composition Root (inyección de dependencias manual)
├── domain/
│   ├── entities/             # Tarea, Usuario, RolUsuario, AreaVida, Prioridad...
│   ├── usecases/             # IniciarSesion, RegistrarUsuario, GuardarTarea...
│   └── validaciones.dart
├── data/
│   ├── datasources/          # Acceso local (shared_preferences)
│   ├── models/
│   └── repositories/
└── presentation/
    ├── views/                # Pantallas
    ├── viewmodels/           # SesionViewModel, TareasViewModel
    ├── widgets/              # Componentes reutilizables
    ├── theme/
    └── utils/
```

---

## 2. Roles de usuario y dashboards

La app separa **qué puede hacer** una cuenta (**rol**) de **qué dashboard ve** (**perfil de uso**).

### Roles (permisos)

| Rol | Qué hace | Funciones principales |
|---|---|---|
| 🛡️ **Administrador** | Control total y máxima jerarquía. | Gestiona usuarios (cambiar rol, editar datos, eliminar); supervisa todas las tareas de la plataforma; ve métricas globales y configura el sistema (permitir registro, tareas de ejemplo). |
| 👤 **Cliente** | Usuario final: gestiona su propia productividad. | Usa los dashboards; crea, edita, organiza y completa sus tareas; edita su perfil. Es el rol de toda cuenta que se registra. |
| 👁️ **Operador / Invitado** | Permisos limitados, solo lectura. | Consulta dashboards, listas y detalles; no puede crear, editar ni completar tareas ni editar sus datos. Sirve para demos y soporte. |

Los permisos se validan en el **dominio** (`Autorizacion` y los casos de uso), no solo en la interfaz: ocultar un botón no basta, la regla se vuelve a comprobar al ejecutar la acción. Un administrador no puede eliminarse ni quitarse su propio rol.

### Dashboards (perfil de uso)

Lo eligen Cliente y Operador al registrarse o desde **Perfil**. El Administrador no usa dashboards: tiene su propio panel (Resumen · Usuarios · Tareas · Perfil).

| Perfil | Áreas en foco | Qué muestra su dashboard |
|---|---|---|
| 💼 **Profesional** | Trabajo y finanzas | Métricas de *Alta prioridad* y *Pendientes en Trabajo*, y "Tu agenda" con las próximas tareas de trabajo y finanzas. |
| 🎓 **Estudiante** | Estudio y hogar | Métricas de *Por estudiar* y *Próxima entrega*, y la lista "Por estudiar". |
| 🏠 **Personal** | Hogar y finanzas | Métricas *En el hogar* y *En finanzas*, y la lista "Casa y cuentas". |

### Cuentas de demostración

| Cuenta | Correo | Contraseña |
|---|---|---|
| Administrador | `admin@recuerdamas.app` | `Admin123` |
| Invitado (Operador) | `invitado@recuerdamas.app` | `Invitado123` |

El administrador se crea al abrir la app si no existe ninguno; el invitado también se puede abrir con **Entrar como invitado** en la bienvenida. Cambia la contraseña del administrador antes de usar la app con datos reales.

> Las cuentas guardadas con la versión anterior (rol Profesional/Estudiante/Personal) se migran solas: pasan a **Cliente** y conservan su dashboard.

---

## Pantallas del diseño (12 mockups)

| # | Pantalla | Dónde se abre |
|---|---|---|
| 01 | Bienvenida | Al abrir sin sesión |
| 02 | Inicio (dashboard por perfil) | Pestaña Inicio |
| 03 | Lista de tareas | Pestaña Tareas |
| 04 | Detalle de tarea | Tocar una tarea |
| 05 | Crear tarea | Botón + |
| 06 | Mis áreas | Pestaña Categorías, o Perfil › Mis áreas |
| 07 | Dentro de un área | Tocar un área en Mis áreas |
| 08 | Vista de semana | Ícono de calendario en Tareas |
| 09 | Modo enfoque | Detalle de tarea › Iniciar enfoque |
| 10 | Progreso | Perfil › Mi progreso (o tocar las estadísticas) |
| 11 | Recordatorios | Perfil › Recordatorios |
| 12 | Perfil | Pestaña Perfil (estadísticas, menú, dashboard, datos) |

Detalles de comportamiento:

- **Progreso:** el porcentaje es "pendientes a tiempo": de las tareas de la semana que ya vencieron o están hechas, cuántas se completaron en su día o antes. Los días seguidos cuentan hasta hoy (o ayer si hoy aún no hay nada hecho). Las barras se colorean con el área que más completaste ese día.
- **Modo enfoque:** cuenta regresiva con la duración que elijas (25 min por defecto); al terminar guarda los minutos completos en la tarea y suman al "tiempo enfocado" de la semana. Cancelar descarta la sesión.
- **Recordatorios:** las preferencias se guardan por usuario. El Operador las ve pero no las cambia.
- **Cuenta y privacidad:** datos de la cuenta, qué permite el rol y dónde se guarda la información.

### Pantallas obligatorias del documento «Pantallas-Obligatorias-App-Rumbo»

| Pantalla | Dónde está |
|---|---|
| Splash, Bienvenida, Registro, Inicio de sesión | `splash_screen`, `bienvenida_screen`, `registro_screen`, `login_screen` |
| Inicio / Dashboard, Tareas, Detalle, Semana, Progreso | pestañas Inicio y Tareas; `detalle_tarea_screen`, `semana_screen`, `progreso_screen` |
| **Formulario de tarea (crear y editar)** | `formulario_tarea_screen` (botón **+** y «Editar» en el detalle) |
| **Formulario de área** | `formulario_area_screen` (Mis áreas → «Crear nueva área»; «Editar» dentro de un área) |
| **Formulario de recordatorio** (+ horario de silencio) | `formulario_recordatorio_screen`, `recordatorios_screen` |
| **Historial de sesiones de enfoque** | `historial_enfoque_screen` (Progreso → «Ver historial» y Perfil → «Historial de enfoque») |
| **Duración de enfoque configurable** | `selector_duracion_enfoque` (hoja antes de empezar el enfoque) |
| **Formulario de perfil** (datos, apariencia, eliminar cuenta) | `formulario_perfil_screen` (Perfil → «Editar perfil») |
| **Recuperar acceso** | `recuperar_acceso_screen` (Inicio de sesión → «¿Olvidaste tu contraseña?») |

Navegación: la barra inferior tiene Inicio, Tareas, Áreas y Perfil. Semana se abre desde Tareas; Progreso, Recordatorios e Historial desde Perfil; Enfoque desde el detalle de una tarea.

### Reglas de negocio que conviene conocer

- **Archivar vs. eliminar una tarea:** una tarea *hecha* o con *sesiones de enfoque* solo se **archiva** (sale de las listas, se ve en el filtro «Archivadas» y conserva su historial para el progreso). Solo se elimina del todo una tarea pendiente y sin enfoque.
- **Áreas:** archivar conserva tareas hechas e historial. Eliminar solo se permite si el área no tiene **ninguna** tarea. Siempre debe quedar al menos un área activa.
- **Fechas y horas:** una tarea nueva no puede tener fecha pasada ni más allá de 2 años; una tarea ya vencida puede conservar su fecha al editarla. La hora es opcional (0:00 a 23:59).
- **Recordatorios:** no se permiten dos iguales (mismo tipo y hora). «Antes de cada tarea» usa minutos de anticipación (5 a 180); los demás, hora del día. El horario sin avisos puede cruzar la medianoche (22:00 a 07:00).
- **Eliminar cuenta:** solo el rol Cliente (el Administrador no, siempre debe haber uno; el Operador es de solo lectura). Pide la contraseña y borra cuenta, tareas, áreas y recordatorios.
- **Recuperar acceso:** solo cuentas de rol Cliente. Como la app no tiene servidor de correo, **el código se muestra en pantalla** (vale 10 minutos y 5 intentos). Al conectar un backend, ahí se enviaría por correo (`domain/usecases/recuperar_acceso.dart`).
- **Apariencia:** el modo oscuro invierte la luminosidad de la interfaz conservando los tonos (filtro de color en `app.dart`). Funciona en todas las pantallas sin duplicarlas; si quieres una paleta oscura diseñada a mano, habría que migrar `Colores` a un `ThemeExtension`.
- **Datos anteriores:** las tareas, recordatorios y sesiones guardadas con la versión previa se leen sin perder nada (las áreas de fábrica mantienen sus ids; los recordatorios se migran al formato nuevo).

### Pendiente respecto al diseño

- **Avisos reales en el teléfono:** la pantalla Recordatorios guarda las preferencias (y ya sabe si un aviso caería en el horario sin avisos: `PreferenciasRecordatorios.sonaria`), pero todavía no programa notificaciones (requiere un plugin como `flutter_local_notifications` y permisos por plataforma).
- Los recordatorios son **generales** (no se asocian a una tarea concreta).
- Las pantallas secundarias se abren a pantalla completa con botón «volver», sin la barra inferior que muestran los mockups.

---

## 3. Manejo de estado elegido (y por qué)

Se usan **ViewModels con `ChangeNotifier`** y `ListenableBuilder`, solo con Flutter, sin paquetes externos de estado.

| ViewModel | Responsabilidad |
|---|---|
| `SesionViewModel` | Estado de la sesión (`cargando`, `sinSesion`, `activa`), registro, login, invitado, cambio de dashboard y cierre de sesión. La pantalla raíz cambia según este estado: splash → bienvenida → app. |
| `AdminViewModel` | Panel del administrador: usuarios, tareas globales y configuración del sistema; cada acción revalida el rol en el dominio. |
| `TareasViewModel` | **Única fuente de verdad** de las tareas. Inicio, Tareas, Detalle y Mis áreas leen del mismo objeto, así que marcar una tarea como hecha se refleja al instante en todas las pantallas y se guarda en disco. |

**¿Por qué?**

- `ChangeNotifier` ya viene incluido en Flutter, sin dependencias extra.
- Separa la lógica de la interfaz (patrón MVVM).
- Es fácil de probar: el proyecto incluye pruebas unitarias de los ViewModels, validaciones, persistencia y flujo de la app.
- Es suficiente para el tamaño del proyecto, sin sobreingeniería.

---

## 4. Cómo ejecutar la app

**Requisitos**

- [Flutter](https://docs.flutter.dev/get-started/install) con Dart SDK `^3.13.2`
- Un emulador Android o un dispositivo físico conectado

**Pasos**

```bash
# 1. Clonar el repositorio
git clone https://github.com/<tu-usuario>/<tu-repositorio>.git
cd <tu-repositorio>

# 2. Instalar dependencias
flutter pub get

# 3. (Opcional) Analizar el código y correr las pruebas
flutter analyze
flutter test

# 4. Ejecutar
flutter run
```

---

## 5. Demostración al docente

- **Dispositivo/emulador usado:** [Android/iOS · modelo/versión]
- **Fecha y modalidad de la demostración:** [presencial / videollamada]

---

## 6. Screenshots

### Splashscreen
![Splash](screenshots/01-splash.png)

### Autenticación
![Login](screenshots/02-login.png)
![Registro](screenshots/03-registro.png)

### Dashboards
![Dashboard Profesional](screenshots/04-dashboard-profesional.png)
![Dashboard Estudiante](screenshots/05-dashboard-estudiante.png)
![Dashboard Personal](screenshots/06-dashboard-personal.png)

### Listas
![Lista principal](screenshots/07-lista-principal.png)
![Lista detalle](screenshots/08-lista-detalle.png)
![Estado vacío](screenshots/09-lista-vacia.png)

### Formularios
![Formulario crear tarea](screenshots/10-formulario.png)

### Evidencia funcional
![Foto equipo](screenshots/11-foto-equipo.png)
![Navegación](screenshots/12-navegacion.png)

---

<div align="center">

Hecho con 💙 y Flutter · **Recuerda Más**

</div>
