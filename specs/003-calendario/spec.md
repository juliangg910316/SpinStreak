# Spec 003 — Calendario de días entrenados
Estado: implementada

## Contexto y objetivo
Un calendario mensual con los días entrenados permite ver la constancia de un vistazo. Un calendario lleno motiva y hace más difícil saltarse un día. Desde el calendario también se consultan, y se pueden corregir, las sesiones de un día concreto.

## Usuarios
- El autor: un único usuario que entrena a diario.

## Historias de usuario
- HU-1. Como usuario, quiero ver en un calendario mensual qué días he entrenado para ver mi constancia de un vistazo.
- HU-2. Como usuario, quiero moverme a meses anteriores para revisar mi constancia pasada.
- HU-3. Como usuario, quiero consultar las sesiones de un día concreto desde el calendario y corregirlas si hace falta.

## Definiciones
- **Día entrenado**: el mismo concepto que en la spec 002. El día de una sesión se fija al guardarla y no cambia al editarla (spec 001), el mismo criterio que agrupa el historial.
- **Día seleccionado**: el día cuyas sesiones (o, si es hoy y no tiene, el mensaje de RF-16) se muestran debajo del calendario. Es hoy, o un día entrenado que el usuario ha pulsado. En el mes de hoy siempre hay un día seleccionado.
- **Hoy**: el día local del dispositivo en el momento en que se abre o se actualiza el calendario.

## Requisitos funcionales

### Vista del mes
- RF-1: EL SISTEMA muestra un calendario mensual en forma de cuadrícula de lunes a domingo, con el nombre del mes y el año en español (p. ej. "octubre de 2026"), y lo abre en el mes de hoy.
- RF-2: CUANDO el usuario pulsa la flecha ‹, EL SISTEMA muestra el mes anterior; CUANDO pulsa ›, muestra el mes siguiente.
- RF-3: MIENTRAS se muestre el mes de hoy, EL SISTEMA no permite avanzar al mes siguiente.
- RF-4: EL SISTEMA marca cada día entrenado con un círculo de color y deja sin color los días no entrenados. Todos los días entrenados tienen el mismo aspecto, sin intensidad según distancia o tiempo y sin distinguir la racha actual.
- RF-5: EL SISTEMA marca el día de hoy de forma distinta al resto, también cuando hoy está entrenado.
- RF-6: EL SISTEMA no muestra los días futuros como entrenados ni como fallados.

### Sesiones de un día
- RF-15: CUANDO se abre el calendario, o el usuario vuelve al mes de hoy, EL SISTEMA selecciona el día de hoy, tenga o no sesiones.
- RF-7: CUANDO el usuario pulsa un día entrenado o el día de hoy, EL SISTEMA lo resalta como día seleccionado y muestra debajo del calendario sus sesiones con el mismo formato que el historial (spec 001, RF-10 y RF-11): la fecha y los totales de distancia, tiempo y calorías del día, el número de sesiones si hay más de una, y por sesión su hora, tiempo, distancia, velocidad media y calorías.
- RF-16: MIENTRAS el día seleccionado sea hoy y no tenga sesiones, EL SISTEMA muestra debajo del calendario la fecha de hoy y, debajo, el mensaje "Hoy aún no has entrenado. Registra una sesión con «Registrar sesión» en el inicio."
- RF-8: CUANDO el usuario pulsa un día no entrenado que no es hoy, o un día futuro, EL SISTEMA no cambia nada.
- RF-9: MIENTRAS no haya día seleccionado (solo puede pasar en un mes distinto del de hoy), EL SISTEMA muestra debajo del calendario el texto "Toca un día marcado para ver sus sesiones."
- RF-10: CUANDO el usuario cambia de mes, EL SISTEMA quita la selección de día, salvo al llegar al mes de hoy, donde selecciona hoy (RF-15).
- RF-11: CUANDO el usuario toca una sesión del día seleccionado, EL SISTEMA abre la edición de la spec 001 ("Editar sesión", con "Borrar").
- RF-12: CUANDO el usuario vuelve de editar o borrar una sesión, EL SISTEMA actualiza el calendario y las sesiones del día seleccionado y muestra "Sesión actualizada" o "Sesión borrada". Si el día seleccionado ya no tiene sesiones, deja de marcarse y:
  - si es hoy, sigue seleccionado y muestra el mensaje de RF-16;
  - si es otro día del mes de hoy, se selecciona hoy;
  - si es un día de otro mes, se quita la selección (RF-9).

### Sin datos y errores
- RF-13: SI no hay ninguna sesión, ENTONCES EL SISTEMA muestra el calendario del mes de hoy, con hoy marcado y seleccionado (RF-16 debajo) y, encima, el mensaje "Aún no hay días entrenados. Registra tu primera sesión con «Registrar sesión» en el inicio." (RC-2).
- RF-14: SI falla la carga de las sesiones, ENTONCES EL SISTEMA muestra "No se pudo cargar el calendario." en lugar del calendario.

## Requisitos no funcionales
- Las semanas empiezan en lunes, con las iniciales de los días en español (L, M, X, J, V, S, D).
- Cada día de la cuadrícula se puede pulsar con comodidad con el dedo.
- Se cumplen los requisitos comunes RC-1 a RC-3 de `docs/ESPECIFICACION.md`.

## Navegación
- **Inicio → Calendario**: botón "Calendario" debajo de los contadores, con el mismo estilo que "Historial" (spec 002).
- **Calendario → Editar sesión**: tocar una sesión del día seleccionado abre la edición de la spec 001; al volver, se aplica RF-12.
- **Calendario → Inicio**: con "Atrás". El inicio se actualiza al volver (spec 002, RF-6).

## Casos límite
- Varias sesiones el mismo día: el día se marca una sola vez y, al pulsarlo, se listan todas con sus totales.
- Hoy entrenado: se ve a la vez la marca de hoy y el círculo de día entrenado.
- Meses anteriores a la primera sesión: se pueden visitar y se muestran sin días marcados.
- Meses de 28, 29, 30 o 31 días y meses que empiezan cualquier día de la semana (p. ej. febrero de 2028, bisiesto).
- Se edita una sesión: su día no cambia (spec 001, RF-14), así que la marca del día no varía. Los totales del día seleccionado sí se actualizan.
- Hoy sin sesiones: está seleccionado al abrir y se puede volver a pulsar, aunque no tenga círculo (RF-7, RF-15, RF-16).
- Se borra la única sesión del día seleccionado: el día deja de marcarse; la selección sigue en hoy, pasa a hoy o se quita según RF-12.
- Se borra la última sesión que queda: se muestra el mensaje de RF-13 y hoy queda seleccionado con el mensaje de RF-16.
- Día del cambio de hora: las sesiones siguen en su día (se usa el día guardado al registrar).
- El calendario abierto de un día para otro: "hoy" se actualiza al volver de editar o al abrir de nuevo el calendario. Si el día seleccionado era el "hoy" anterior y no tiene sesiones, se aplica RF-12 como a cualquier otro día.

## Casos de aceptación
Añadidos el 2026-12-15 para los tests retroactivos y revisados por el autor. Sus tests están en `test/acceptance/003-calendario/`. Aclaración del 2026-12-15 (aprobada por el autor): formato de la hora en CA-18, CA-21 y CA-23, sin cambio de comportamiento. "Hoy" es una fecha fija: jueves 15 de octubre de 2026, 18:30 (hora local); octubre de 2026 empieza en jueves. "Datos de ejemplo" = dos sesiones el sábado 10 de octubre (8:00: 0:30:00, 12,5 km, 300 kcal; 18:00: 0:35:20, 12,9 km, 310 kcal), una el 14 de octubre, una el 3 de octubre y una el 22 de septiembre, y ninguna hoy. Las horas se escriben como en la app, sin cero delante en las de una cifra ("8:00", "18:00"). Los casos marcados "(UI)" se comprueban en las pantallas; el resto, en la cuadrícula del mes, en la selección de día o en el estado del calendario. El aspecto visual de las marcas (círculo, borde de hoy, resalte) se revisa en el recorrido manual.

### Vista del mes
- CA-1 (RF-1): Dado hoy, cuando se construye el mes de octubre de 2026, entonces tiene 5 semanas de 7 celdas: 3 huecos al principio, el día 1 en jueves, el 31 en sábado y 1 hueco al final.
- CA-2 (RF-1, caso límite): Dado hoy, cuando se construyen otros meses, entonces la cuadrícula es correcta: junio de 2026 empieza en lunes (sin huecos al principio, 30 días); marzo de 2026 empieza en domingo (6 huecos al principio, 6 semanas); febrero de 2028 es bisiesto (29 días, empieza en martes); febrero de 2027 tiene 28 días y empieza en lunes (4 semanas exactas, sin huecos).
- CA-3 (RF-1, UI): Dado hoy, cuando se abre el calendario, entonces se ve "Calendario", "octubre de 2026", las iniciales L, M, X, J, V, S, D en ese orden y los días del 1 al 31.
- CA-4 (RF-2, UI): Dado el calendario abierto en octubre de 2026, cuando se pulsa ‹, entonces se ve "septiembre de 2026"; y al pulsar › se vuelve a ver "octubre de 2026".
- CA-5 (RF-2, caso límite): Dado el calendario en octubre de 2026, cuando se retrocede 10 meses, entonces se muestra diciembre de 2025.
- CA-6 (RF-3): Dado hoy, cuando se construyen los meses, entonces octubre de 2026 no permite avanzar y septiembre de 2026 y diciembre de 2025 sí; y en el mes de hoy, pedir el mes siguiente no cambia el mes visible.
- CA-7 (RF-3, UI): Dado el calendario en el mes de hoy, entonces la flecha › está desactivada; tras pulsar ‹ está activa, y al volver a octubre se desactiva otra vez.
- CA-8 (RF-4, caso límite): Dado los datos de ejemplo, cuando se abre el calendario, entonces en octubre los días 3, 10 y 14 están entrenados y el resto no; el día 10, con dos sesiones, es una sola celda.
- CA-9 (RF-4, caso límite): Dado los datos de ejemplo (la primera sesión es de septiembre), cuando se muestra agosto de 2026, entonces ningún día está entrenado.
- CA-10 (RF-5): Dado hoy, cuando se construye octubre de 2026, entonces solo el día 15 es "hoy"; y si hoy tiene una sesión, el día 15 es a la vez "hoy" y entrenado.
- CA-11 (RF-6): Dado hoy y un conjunto de días entrenados que incluye por error el 20 de octubre, cuando se construye octubre de 2026, entonces los días 16 a 31 son futuros y ninguno sale entrenado; el 15 no es futuro y en septiembre no hay días futuros.
- CA-12 (RF-4, caso límite): Dado dos sesiones registradas el 29 de marzo de 2026 (día del cambio de hora) a las 01:30 y a las 23:30, cuando se muestra marzo de 2026, entonces solo el día 29 está entrenado.

### Selección de día
- CA-13 (RF-15): Dado hoy, con o sin sesiones hoy, cuando se abre el calendario, entonces el día seleccionado es el 15 de octubre de 2026 (sin hora).
- CA-14 (RF-10, RF-15): Dado el calendario en octubre con hoy seleccionado, cuando se pasa a septiembre, entonces no hay día seleccionado; y al volver a octubre, hoy vuelve a estar seleccionado.
- CA-15 (RF-12, RF-15): Dado la regla de qué día queda seleccionado, entonces: al abrir en el mes de hoy → hoy; al abrir en otro mes → ninguno; al recargar con un día seleccionado que sigue teniendo sesiones → ese día; con hoy seleccionado sin sesiones → hoy; con otro día del mes de hoy que ya no tiene sesiones → hoy; con un día de otro mes que ya no tiene sesiones → ninguno.
- CA-16 (RF-7, RF-8): Dado octubre con los datos de ejemplo, entonces se pueden seleccionar los días entrenados (3, 10, 14) y hoy (15), y no se pueden seleccionar un día pasado sin sesiones (12) ni uno futuro (20).
- CA-17 (RF-7, RF-8): Dado el calendario con los datos de ejemplo, cuando se selecciona el día 10, queda seleccionado; si después se intenta seleccionar el 12 o el 20, la selección sigue en el 10; y si se selecciona el 15 (hoy, sin sesiones), queda seleccionado hoy.
- CA-18 (RF-7, UI, caso límite): Dado los datos de ejemplo, cuando se pulsa el día 10, entonces debajo del calendario se ve "sábado, 10 de octubre de 2026", "2 sesiones · 25,4 km · 1:05:20 · 610 kcal" y dos filas, primero la de las 18:00 ("18:00", "0:35:20 · 12,9 km", "21,9 km/h · 310 kcal") y después la de las 8:00 ("8:00", "0:30:00 · 12,5 km", "25,0 km/h · 300 kcal"); y al pulsar el 14, su fecha y totales sin el número de sesiones.
- CA-19 (RF-8, UI): Dado el calendario abierto con hoy seleccionado, cuando se pulsa el día 12 (sin sesiones) o el 20 (futuro), entonces no cambia nada: siguen la fecha de hoy y el mensaje de RF-16.
- CA-20 (RF-15, RF-16, UI): Dado los datos de ejemplo (ninguna sesión hoy), cuando se abre el calendario, entonces debajo se ve "jueves, 15 de octubre de 2026" y "Hoy aún no has entrenado. Registra una sesión con «Registrar sesión» en el inicio."; y tras pulsar el 10 y luego el 15, vuelve a verse lo mismo.
- CA-21 (RF-7, RF-15, UI): Dado una sesión hoy a las 9:00, cuando se abre el calendario, entonces debajo se ven la fecha de hoy y la fila de esa sesión (con la hora "9:00"), y no el mensaje de RF-16.
- CA-22 (RF-9, RF-10, UI): Dado los datos de ejemplo, cuando se pulsa ‹, entonces se ve "Toca un día marcado para ver sus sesiones."; al pulsar el 22 se ven sus sesiones; al pulsar ‹ otra vez, vuelve el texto de ayuda; y al volver con › hasta octubre, hoy está seleccionado con el mensaje de RF-16.

### Edición desde el calendario
- CA-23 (RF-11, UI): Dado el día 10 seleccionado, cuando se toca la sesión de las 8:00 (fila con "8:00"), entonces se abre "Editar sesión" con sus datos (distancia "12,5").
- CA-24 (RF-12, UI, caso límite): Dado la edición de la sesión de las 8:00 del día 10, cuando se cambia la distancia a "13" y se guarda, entonces vuelve al calendario con "Sesión actualizada", el día 10 sigue seleccionado y entrenado, y sus totales son "2 sesiones · 25,9 km · 1:05:20 · 610 kcal".
- CA-25 (RF-12, UI): Dado septiembre visible con el día 22 seleccionado, cuando se borra su única sesión, entonces vuelve al calendario con "Sesión borrada", el 22 ya no está entrenado, no hay día seleccionado y se ve "Toca un día marcado para ver sus sesiones."
- CA-26 (RF-12, UI): Dado el día 14 seleccionado, cuando se borra su única sesión, entonces vuelve con "Sesión borrada", el 14 ya no está entrenado y la selección pasa a hoy, con la fecha de hoy y el mensaje de RF-16.
- CA-27 (RF-12, RF-16, UI): Dado los datos de ejemplo más una sesión hoy, con hoy seleccionado, cuando se borra la sesión de hoy, entonces vuelve con "Sesión borrada", hoy sigue seleccionado y ya no está entrenado, y se ve el mensaje de RF-16.
- CA-28 (RF-12, caso límite): Dado el calendario cargado a las 23:50 de hoy sin sesiones hoy (hoy seleccionado), cuando se recarga a las 00:10 del 16 de octubre, entonces "hoy" pasa a ser el 16, el 16 deja de ser futuro y el día seleccionado es el 16.

### Sin datos y errores
- CA-29 (RF-13, UI): Dado que no hay ninguna sesión, cuando se abre el calendario, entonces se ve octubre de 2026 sin días entrenados, encima el mensaje "Aún no hay días entrenados. Registra tu primera sesión con «Registrar sesión» en el inicio." y debajo la fecha de hoy con el mensaje de RF-16.
- CA-30 (RF-13, UI, caso límite): Dado una única sesión, hoy, seleccionada, cuando se borra, entonces vuelve con "Sesión borrada", se ve el mensaje de RF-13 encima y hoy sigue seleccionado con el mensaje de RF-16.
- CA-31 (RF-14, UI): Dado que falla la carga de las sesiones, cuando se abre el calendario, entonces se ve "No se pudo cargar el calendario." y no se ven el mes ni las iniciales.

### Navegación
- CA-32 (Navegación, UI): Dado el inicio, cuando se pulsa "Calendario", entonces se abre el calendario en "octubre de 2026"; y al pulsar atrás, se vuelve al inicio.
- CA-33 (Navegación, UI): Dado una única sesión, hoy, cuando desde el inicio se abre el calendario, se borra esa sesión y se vuelve atrás, entonces el inicio está actualizado: muestra "Aún no has registrado ninguna sesión. Toca «Registrar sesión» para empezar tu racha."

## Fuera de alcance
- Heatmap anual o resumen del año.
- Intensidad de color según distancia o tiempo.
- Marcar de forma especial los días de la racha actual.
- Registrar sesiones desde el calendario (se registran desde el inicio).
- Ver meses futuros.
- Gráficas de evolución (v2).

## Criterios de finalización
- Todos los RF se cumplen en un recorrido manual en Android.
- `dart format .` no deja cambios y `flutter analyze` termina sin errores ni avisos.

## Dudas abiertas
- Ninguna.
