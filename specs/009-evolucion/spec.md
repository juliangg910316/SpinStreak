# Spec 009 — Evolución semanal y mensual
Estado: aprobada

## Resumen
**Qué cambia para el usuario:** un acceso nuevo, "Evolución", en el inicio abre una pantalla con los **totales por semana o por mes** (selector "Semanas | Meses"): distancia, tiempo, calorías, número de sesiones y días entrenados. La lista va del periodo actual (arriba) hacia atrás hasta el de la primera sesión, e incluye los periodos sin sesiones con ceros, para que se vean los huecos.

**RF principales:**
- RF-1 a RF-4: la pantalla, el selector y la lista de periodos (actual arriba, con huecos a cero).
- RF-5 a RF-7: qué se suma en cada periodo y cómo se cuentan los días.
- RF-8 a RF-10: recálculo, estado vacío y error de carga.

**Fuera de alcance:** gráficas, comparativas con el periodo anterior (porcentajes o flechas), metas, medias, totales por año o por día y tocar un periodo para ver sus sesiones.

## Contexto y objetivo
La racha mide la constancia día a día, pero no el volumen. Ver cuántos kilómetros, minutos y calorías suma cada semana o mes ayuda a notar la evolución y a mantener la motivación cuando la racha no dice mucho (p. ej. tras perderla).

## Usuarios
- El autor: un único usuario que entrena a diario.

## Historias de usuario
- HU-1. Como usuario, quiero ver cuántos km, cuánto tiempo y cuántas calorías llevo cada semana para saber si entreno más o menos que antes.
- HU-2. Como usuario, quiero lo mismo por meses para ver la tendencia a largo plazo.
- HU-3. Como usuario, quiero ver también las semanas o meses en los que no entrené, para no engañarme.

## Definiciones
- **Semana**: de lunes a domingo, según la fecha local del día de la sesión (la misma que usa la racha). Una semana que cruza dos meses o dos años pertenece a una sola semana (la de su lunes).
- **Mes**: mes natural según la fecha local del día de la sesión.
- **Periodo actual**: la semana o el mes que contiene "hoy" (aunque esté a medias).
- **Totales de un periodo**: suma de la distancia, del tiempo y de las calorías de todas sus sesiones; **sesiones**: cuántas hay; **días entrenados**: cuántos días distintos tienen al menos una sesión (varias sesiones el mismo día = un día).

## Requisitos funcionales

### Pantalla y periodos
- RF-1: CUANDO el usuario toca el acceso "Evolución" del inicio, EL SISTEMA abre la pantalla "Evolución" con un selector "Semanas | Meses", con "Semanas" seleccionado.
- RF-2: MIENTRAS está seleccionado "Semanas" (o "Meses"), EL SISTEMA muestra una lista de periodos semanales (o mensuales), desde el periodo actual, el primero, hasta el que contiene la sesión más antigua, el último.
- RF-3: EL SISTEMA incluye en la lista los periodos intermedios sin ninguna sesión, con todos sus totales a cero.
- RF-4: EL SISTEMA identifica cada periodo con un título:
  - semana: "7–13 dic 2026"; si cruza dos meses, "28 dic – 3 ene 2027" (el año es el del domingo); además, la semana actual se titula "Esta semana" y la anterior "Semana pasada";
  - mes: "Diciembre 2026" (nombre completo con mayúscula inicial); el mes actual se titula "Este mes".
  - Abreviaturas de mes en los títulos de semana, siempre en minúscula y sin punto: ene, feb, mar, abr, may, jun, jul, ago, sep, oct, nov, dic.

### Totales
- RF-5: EL SISTEMA muestra en cada periodo la distancia total, el tiempo total, las calorías totales, el número de sesiones y los días entrenados.
- RF-6: EL SISTEMA asigna cada sesión a su semana y a su mes por la fecha local del día en que se registró (nunca UTC), de modo que los cambios de hora no la mueven de periodo.
- RF-7: EL SISTEMA cuenta los días entrenados como días distintos con al menos una sesión dentro del periodo.

### Estados
- RF-8: CUANDO se registra, edita o borra una sesión, EL SISTEMA recalcula los totales sin reiniciar la app (al volver a la pantalla "Evolución").
- RF-9: SI no hay ninguna sesión, ENTONCES EL SISTEMA muestra "Aún no hay evolución que mostrar. Registra tu primera sesión con «Registrar sesión» en el inicio." en lugar de la lista (RC-2).
- RF-10: SI falla la carga de las sesiones, ENTONCES EL SISTEMA muestra "No se pudo cargar la evolución." en lugar de la lista.

## Requisitos no funcionales
- Formatos (RC-3, coherentes con las specs 001 y 004):
  - distancia "123,45 km" (siempre 2 decimales, con separador de miles: "1.234,50 km");
  - tiempo total "12:05:20" (horas sin límite, p. ej. "105:00:00"); un periodo a cero, "0:00:00";
  - calorías "1.200 kcal";
  - sesiones "5 sesiones" / "1 sesión" / "0 sesiones";
  - días "4 días" / "1 día" / "0 días".
- Con 3 años de sesiones diarias, la pantalla se abre en menos de 1 segundo en un móvil de gama media y la lista se desplaza con fluidez.
- La pantalla y el acceso del inicio siguen el diseño de la spec 005 (claro y oscuro). Los periodos a cero se distinguen visualmente (p. ej. atenuados) sin dejar de leerse. El acceso usa un icono de gráfica o tendencia.
- Se cumplen los requisitos comunes RC-1 a RC-3 de `docs/ESPECIFICACION.md`.

## Navegación
- **Inicio → Evolución**: acceso "Evolución" en la zona de accesos del inicio, después de "Historial", "Calendario" y "Récords" y antes de "Exportar copia" (spec 008), con su mismo estilo (spec 005, RF-9). Si no caben en una fila, pasan a una segunda fila; todos se ven sin desplazamiento horizontal.
- **Evolución → Inicio**: con "Atrás". El selector vuelve a "Semanas" cada vez que se abre la pantalla.

## Casos límite
- Solo hay sesiones hoy: una única semana ("Esta semana") y un único mes ("Este mes").
- La sesión más antigua es de hace meses y hubo semanas sin entrenar: aparecen con ceros (RF-3).
- La semana actual aún no tiene sesiones (p. ej. hoy es lunes y no se ha entrenado): aparece arriba con ceros.
- Semana que cruza meses o años: RF-4 y definición de semana; en la vista "Meses", cada sesión cuenta en su mes.
- Cambio de hora (último domingo de marzo y de octubre): la sesión cuenta en su día local (RF-6).
- Varias sesiones el mismo día: suman en distancia, tiempo, calorías y sesiones, pero cuentan como un día.
- Se borra la sesión más antigua: la lista se acorta hasta la nueva más antigua.
- Totales grandes: más de 100 horas en un mes o más de 1.000 km: RNF de formatos.

## Casos de aceptación
"Hoy" es una fecha fija: miércoles 16 de diciembre de 2026, 18:30 (hora local, Europe/Madrid). Los casos "(UI)" se comprueban en las pantallas; el resto, en el cálculo de los totales.

**Datos base:**
- S1: lunes 30 de noviembre de 2026, 10:00 — 0:30:00, 10 km, 300 kcal.
- S2: miércoles 2 de diciembre de 2026, 10:00 — 1:00:00, 20,5 km, 600 kcal.
- S3: miércoles 2 de diciembre de 2026, 19:00 — 0:15:00, 5 km, 150 kcal.
- S4: miércoles 16 de diciembre de 2026, 18:00 — 0:45:00, 15,25 km, 450 kcal.

### Cálculo semanal
- CA-1 (RF-2, RF-3, RF-5, RF-7): Dado S1–S4, cuando se calculan los totales semanales, entonces hay tres semanas, en este orden: 14–20 dic (15,25 km, 0:45:00, 450 kcal, 1 sesión, 1 día), 7–13 dic (todo a cero) y 30 nov – 6 dic (35,5 km, 1:45:00, 1.050 kcal, 3 sesiones, 2 días).
- CA-2 (RF-3, caso límite): Dado solo S1, cuando se calculan los totales semanales, entonces hay tres semanas: la actual y la del 7–13 dic a cero, y la del 30 nov – 6 dic con S1.
- CA-3 (caso límite): Dado una sesión el domingo 3 de enero de 2027 y otra el lunes 28 de diciembre de 2026 (con "hoy" el 3 de enero de 2027), cuando se calculan los totales semanales, entonces las dos están en la misma semana, 28 dic – 3 ene 2027; y en los mensuales, una en diciembre de 2026 y otra en enero de 2027.

### Cálculo mensual
- CA-4 (RF-2, RF-5, RF-7): Dado S1–S4, cuando se calculan los totales mensuales, entonces hay dos meses, en este orden: diciembre 2026 (40,75 km, 2:00:00, 1.200 kcal, 3 sesiones, 2 días) y noviembre 2026 (10 km, 0:30:00, 300 kcal, 1 sesión, 1 día).
- CA-5 (RF-3): Dado una sesión el 15 de septiembre de 2026 y otra hoy, cuando se calculan los totales mensuales, entonces hay cuatro meses: diciembre, noviembre (a cero), octubre (a cero) y septiembre.
- CA-6 (RF-6, caso límite): Dado una sesión registrada el domingo 25 de octubre de 2026 a las 0:30 hora local (día del cambio de hora; en UTC aún es 24 de octubre), cuando se calculan los totales, entonces cuenta en la semana del 19–25 oct y en octubre, en el día 25.

### Pantalla
- CA-7 (RF-1, RF-4, RF-5) (UI): Dado S1–S4, cuando se abre "Evolución" desde el acceso del inicio, entonces "Semanas" está seleccionado y se ven, en este orden, "Esta semana" con "15,25 km", "0:45:00", "450 kcal", "1 sesión" y "1 día"; "Semana pasada" con "0,00 km", "0:00:00", "0 kcal", "0 sesiones" y "0 días"; y "30 nov – 6 dic 2026" con "35,50 km", "1:45:00", "1.050 kcal", "3 sesiones" y "2 días".
- CA-8 (RF-2, RF-4) (UI): Dado S1–S4, cuando se toca "Meses", entonces se ven "Este mes" con "40,75 km", "2:00:00", "1.200 kcal", "3 sesiones" y "2 días", y después "Noviembre 2026" con "10,00 km".
- CA-9 (RF-4) (UI): Dado S1–S4 y "hoy" el miércoles 23 de diciembre de 2026, cuando se abre "Evolución", entonces las semanas se titulan, en orden, "Esta semana", "Semana pasada", "7–13 dic 2026" y "30 nov – 6 dic 2026".
- CA-10 (RF-8) (UI): Dado S4, cuando se registra otra sesión hoy de 5 km y se vuelve a "Evolución", entonces "Esta semana" muestra "20,25 km", "2 sesiones" y "1 día".
- CA-11 (RF-9) (UI): Dado que no hay sesiones, cuando se abre "Evolución", entonces se ve el mensaje de RF-9 y no hay lista.
- CA-12 (RF-10) (UI): Dado que falla la carga de las sesiones, cuando se abre "Evolución", entonces se ve "No se pudo cargar la evolución.".
- CA-13 (RNF formatos, caso límite): Dado sesiones en diciembre que suman 105 horas y 1.234,5 km, cuando se calculan y muestran los totales del mes, entonces se ven "105:00:00" y "1.234,50 km".

### Inicio
- CA-14 (Navegación) (UI): Dado el inicio, entonces se ve el acceso "Evolución" junto a los demás accesos, sin desplazamiento horizontal, y al tocarlo se abre la pantalla "Evolución".

## Fuera de alcance
- Gráficas (barras o líneas): spec posterior.
- Comparar con el periodo anterior (porcentajes, flechas), medias por sesión o por día y velocidad media del periodo.
- Totales por año, por día o desde siempre.
- Tocar un periodo para ver sus sesiones.
- Metas de distancia ("100 km/mes") y diferencia de odómetro: otras specs de la v2.

## Criterios de finalización
- Todos los casos de aceptación en verde en `test/acceptance/009-evolucion/`.
- `dart format .` sin cambios, `flutter analyze` sin avisos y `flutter test` en verde.
- Recorrido manual del autor en el móvil: abrir "Evolución", cambiar entre Semanas y Meses, y comprobar con su historial real que los totales de esta semana y de este mes cuadran.

## Dudas abiertas
- Ninguna.
