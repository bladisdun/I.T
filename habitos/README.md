# Hábitos

App personal para gestionar hábitos, hecha con Flutter. Todo se guarda en el
teléfono (SQLite); no hay cuentas, servidor ni internet.

## Qué puede hacer

**Siete formas de medir un hábito**

| Tipo | Ejemplo | Cómo se registra |
|---|---|---|
| Sí / No | Meditar | Un toque |
| Veces | Vasos de agua | Botones − / + |
| Cantidad | Correr (km), leer (páginas) | Número con unidad |
| Tiempo haciendo | Leer 30 min | Cronómetro (sigue corriendo aunque cierres la app) o minutos manuales |
| Tiempo sin hacerlo | Sin azúcar, sin fumar | Contador en vivo; "Reiniciar" registra una recaída y conserva la mejor racha |
| Valoración | Ánimo, calidad del sueño | Nota de 1 a 5 |
| Hora | Hora de despertar | Selector de hora |

**"No lo hice"**: además de registrar, puedes marcar explícitamente que un día no lo hiciste (el Sí/No pasa por tres estados con un toque; los demás tipos tienen un botón ✗ que se oculta al registrar algo). La marca corta la racha de inmediato, aparece como × en la tabla y el calendario, y suma en "Sin hacer" del detalle. No se ofrece en "tiempo sin hacerlo" (ya tiene recaídas) ni en límites máximos.

**Recordatorios** (notificaciones locales, sin servidor ni internet): menú ⋯ de *Hoy* → *Recordatorios*.
Hay un **aviso por hábito** (se activa al crear o editar el hábito, a la hora que elijas) y un **repaso del día**
("te faltan 3 hábitos por registrar"). Son *inteligentes*: si ya registraste el hábito ese día antes de la
hora, el aviso de hoy no suena; la agenda se recalcula cada vez que registras algo. El permiso de
notificaciones se pide solo cuando activas el primer aviso. Se programan sin alarma exacta (no requiere
permiso especial), así que pueden retrasarse unos minutos con el ahorro de batería. Implementación:
`flutter_local_notifications` + `timezone`; la lógica de qué avisar es pura y está en
`domain/reminder_planner.dart` (probada), el programador en `application/reminder_scheduler.dart` y la
parte de Android en `platform/local_notification_service.dart`.

**Metas opcionales**: "al menos" o "como máximo", por día, semana o mes
(ej.: 3 veces por semana, máx. 45 min de redes al día, despertar antes de las 6:30).
Las rachas se calculan sobre el periodo de la meta (días, semanas o meses).

**Vistas**: *Hoy* (lista + selector de día para registrar atrasados), *Tabla*
(hábitos × días del mes), *Calendario* (todos o un hábito), y el *detalle* de cada
hábito (rachas, cumplimiento, total, mapa de calor de 18 semanas, barras de 30 días, historial).

**Copia de seguridad**: menú ⋯ de *Hoy* → copiar / restaurar desde el portapapeles (JSON).

## Cómo instalarla en tu Android

1. En GitHub abre **Actions → Hábitos APK** (se ejecuta sola en cada push a `habitos/`,
   o con *Run workflow*).
2. Descarga el artefacto `habitos-apk`, descomprímelo y pasa `app-release.apk` al teléfono.
3. Ábrelo y acepta "instalar de orígenes desconocidos".

Para desarrollar en tu computador: instala [Flutter](https://docs.flutter.dev/get-started/install)
(3.50.1 o superior) y ejecuta `flutter run` con el teléfono conectado.

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Por qué Flutter y no Android nativo

- Un solo lenguaje y herramienta para UI y lógica; hot reload para pulir el diseño.
- Control total del dibujo (mapa de calor, barras, celdas) sin librerías de gráficos.
- Si algún día quieres iOS, ya está hecho. Android nativo (Compose) también era válido,
  pero implica más código para lo mismo.
- Sin sobreingeniería: **sin** Riverpod/Bloc, **sin** generación de código, **sin** ORM.
  Solo dos dependencias externas: `sqflite` y `path`.

## Arquitectura

```
lib/
  core/          fechas y tema (tokens de diseño estilo Notion)
  domain/        modelos y reglas; Dart puro, sin Flutter ni base de datos
    habit_log.dart   ← todos los cálculos: progreso del día, rachas, tasas, resumen
  data/          SQLite, repositorio en memoria (tests/web) y copia de seguridad
  application/   HabitController (ChangeNotifier) + HabitScope (InheritedNotifier)
  presentation/  pantallas y widgets (today, table, calendar, detail, form, widgets)
  dev/           datos de ejemplo, solo para la vista previa web
```

Decisiones:

- **Dependencias hacia adentro**: `presentation → application → domain ← data`.
  El dominio no conoce SQLite ni Flutter, por eso se prueba sin emulador.
- **Un modelo único de registro** (`Entry` = fecha + valor) sirve para los siete tipos;
  el significado lo da el tipo del hábito. Añadir un tipo nuevo = un valor en `MeasureType`
  + una rama en `HabitLog` y en `LogControl`.
- **Todo en memoria, persistido al escribir**: para uso personal son pocos miles de filas;
  recalcular es instantáneo y evita consultas por pantalla.
- **Repositorio como interfaz**: SQLite en el teléfono, memoria en tests.

## Investigación que guió el diseño

Se revisaron apps como Loop Habit Tracker, Habitify, Streaks, HabitKit, HabitGrids, Atomic Streaks,
Habit Pocket, QuitanDo y Countiful. Lo que se adoptó:

- Tipos de medición más allá del sí/no (cantidad, tiempo, hora) y **cronómetro** que registra solo.
- **Hábitos para dejar** con contador "tiempo desde" y mejor racha (QuitanDo, Countiful).
- Metas por frecuencia (3/semana) con rachas por semana (HabitKit) y **límites** ("máximo"), no solo mínimos.
- **Mapa de calor** como vista protagonista (HabitGrids, HabitKit).
- Datos propios y sin cuenta (Loop).

Lo que se dejó fuera a propósito (sobreingeniería para uso personal): sincronización en la nube,
gamificación, cuentas, suscripción, widgets y notificaciones.

## Diseño

Minimalista tipo Notion: lienzo blanco (o negro suave en modo oscuro), tinta `#37352F`, líneas
finas, emojis como iconos de página. **El color vive solo en los datos**: cada hábito tiene el
suyo y la intensidad indica el avance; rojo significa "te pasaste del límite". Copy en español,
con verbos directos y estados vacíos que invitan a actuar.

## Siguientes pasos posibles

Recordatorios (notificaciones locales), widget de pantalla de inicio, archivar hábitos,
reordenar por arrastre, exportar a archivo, ícono propio de la app.

## Sistema de diseño

Monocromo, con **un punto por día** como lenguaje de todos los datos: punto lleno = hecho, gris =
parcial o sin registro, anillo = "no lo hice", anillo rojo = "te pasaste", anillo ámbar = hoy.
Tarjetas blancas sobre lienzo gris, barra de navegación flotante con la pestaña activa en píldora y
botón + aparte, números grandes (Inter Display) y cifras tabulares.
Tokens en `lib/core/theme.dart` (`Tokens`, `Radii`, `Space`); el aspecto de cada estado de día vive en
`presentation/widgets/cell_style.dart` y lo comparten las tarjetas de Hoy, la tabla, el calendario y el detalle.

## Iconos y referencias de diseño

Todos los iconos son [Lucide](https://lucide.dev) (`lucide_icons_flutter`), incluido el de cada hábito (47 a elegir, en `core/habit_icons.dart`); no se usan emojis. El análisis del sistema de diseño de Vercel y qué aplicar está en `docs/analisis-vercel-geist.md`.

## Estándares de trabajo

Las reglas de diseño, UX, accesibilidad y calidad que guían este proyecto están en `CLAUDE.md`.
En pantallas ≥600 dp (tabletas y teléfono en horizontal) la navegación pasa a un riel lateral y el
contenido se limita a 720 dp.
