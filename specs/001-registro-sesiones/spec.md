# Spec 001 — Registro de sesiones
Estado: implementada

## Contexto y objetivo
Los datos de la pantalla de la bici estática se pierden al apagarla. El usuario necesita copiarlos a la app al terminar cada sesión, de forma rápida, y poder consultarlos, corregirlos o borrarlos después. Es la base de todo lo demás: rachas, calendario y récords leen estos datos.

## Usuarios
- El autor: un único usuario que entrena en su bici estática y registra sus sesiones a mano.

## Historias de usuario
- HU-1. Como usuario, quiero registrar una sesión con los datos de la bici para no perderlos.
- HU-2. Como usuario, quiero saber qué significa cada parámetro para entender mis datos.
- HU-3. Como usuario, quiero ver mis sesiones agrupadas por día, con sus totales, para revisar mi historial.
- HU-4. Como usuario, quiero corregir o borrar una sesión mal introducida, aunque sea de un día anterior.

## Definiciones
- **Sesión**: un entrenamiento registrado, con la fecha y hora del momento en que se guarda.
- **Campos obligatorios**: tiempo, distancia, calorías y odómetro.
- **Campos opcionales**: velocidad máxima, pulso máximo y nota.
- **Rangos válidos**:

| Campo | Rango válido | Decimales |
| --- | --- | --- |
| Tiempo | de 00:00:01 a 05:00:00 (horas, minutos y segundos) | — |
| Distancia | más de 0 y hasta 200 km | hasta 2 |
| Calorías | de 0 a 5.000 kcal | ninguno |
| Odómetro | de 0 a 999.999 km | hasta 2 |
| Velocidad máxima (opcional) | de 1 a 100 km/h | ninguno |
| Pulso máximo (opcional) | de 40 a 240 ppm | ninguno |

## Requisitos funcionales

### Registro
- RF-1: CUANDO el usuario guarda una sesión con todos los campos obligatorios válidos, EL SISTEMA la registra con la fecha y hora actuales del dispositivo.
- RF-2: EL SISTEMA no permite elegir ni modificar la fecha de una sesión; en la edición la muestra solo como lectura.
- RF-3: SI falta algún campo obligatorio, ENTONCES EL SISTEMA no guarda la sesión e indica qué campo falta.
- RF-4: SI un valor no es numérico, está fuera de su rango válido o tiene más decimales de los permitidos, ENTONCES EL SISTEMA no guarda la sesión e indica el campo y el rango o formato esperado.
- RF-5: EL SISTEMA permite introducir el tiempo solo mediante un selector de horas, minutos y segundos (no como texto libre), que no deja elegir valores por encima de 05:00:00.
- RF-6: CUANDO el usuario deja vacíos la velocidad máxima, el pulso máximo o la nota, EL SISTEMA guarda la sesión sin ellos.
- RF-7: EL SISTEMA acepta tanto la coma como el punto como separador decimal en los campos con decimales.
- RF-8: CUANDO el usuario pulsa la ayuda ⓘ de un parámetro, EL SISTEMA muestra qué significa y para qué sirve, con el texto del glosario de `docs/ESPECIFICACION.md`.

### Historial
- RF-9: EL SISTEMA muestra el historial de sesiones de la más reciente a la más antigua, agrupado por día.
- RF-10: EL SISTEMA muestra en la cabecera de cada día su fecha y los totales de distancia, tiempo y calorías de ese día, y el número de sesiones cuando hay más de una.
- RF-11: EL SISTEMA muestra en cada sesión del historial su hora, tiempo, distancia, velocidad media (distancia / tiempo, en km/h con un decimal) y calorías.
- RF-12: SI no hay ninguna sesión registrada, ENTONCES EL SISTEMA muestra en el historial un mensaje que invita a registrar la primera sesión (RC-2).

### Edición y borrado
- RF-13: EL SISTEMA permite editar y borrar cualquier sesión, sea del día actual o de días anteriores.
- RF-14: CUANDO el usuario edita una sesión, EL SISTEMA aplica las mismas reglas de los campos que al registrar (RF-3 a RF-7) y conserva su fecha y hora originales.
- RF-15: CUANDO el usuario pide borrar una sesión, EL SISTEMA pide confirmación y solo la borra si el usuario confirma.
- RF-16: CUANDO el usuario intenta salir del formulario con cambios sin guardar, EL SISTEMA pregunta si quiere descartarlos y solo sale si confirma.

## Requisitos no funcionales
- Registrar una sesión lleva menos de 30 segundos: el formulario se abre con un toque desde el inicio, el tiempo se elige con el selector y los demás campos numéricos usan teclado numérico.
- Los datos se guardan solo en el dispositivo.
- Se cumplen los requisitos comunes RC-1 a RC-3 de `docs/ESPECIFICACION.md`.

## Navegación
- **Inicio → Registrar sesión**: un botón flotante "Registrar sesión" en la pantalla de inicio abre el formulario vacío.
- **Inicio → Historial**: un botón "Historial" en la pantalla de inicio.
- **Historial → Editar sesión**: tocar una sesión abre el mismo formulario con sus datos y el título "Editar sesión".
- **Borrar**: botón con el icono de papelera (descripción accesible "Borrar") en la barra superior del formulario de edición, con confirmación (RF-15). Aspecto según la spec 005.
- **Tras guardar una sesión nueva**: vuelve al inicio, con la racha actualizada y el mensaje "Sesión guardada".
- **Tras editar o borrar**: vuelve al historial, actualizado, con el mensaje "Sesión actualizada" o "Sesión borrada".
- **Atrás desde el formulario**: si hay cambios sin guardar, aplica RF-16.

## Casos límite
- Varias sesiones el mismo día: se guardan todas y aparecen en el mismo grupo del historial, que suma sus totales.
- Tiempo 00:00:00 en el selector: no es válido (RF-4).
- Valores en el límite de su rango (p. ej. tiempo 05:00:00 o pulso 240): son válidos.
- Borrar la única sesión de un día: la racha puede romperse sin remedio, porque no se pueden registrar días pasados. Riesgo aceptado por el autor: basta con la confirmación de RF-15.
- Borrar la última sesión que queda: el historial muestra el mensaje de RF-12.
- Falla el guardado, la edición o el borrado: se aplica RC-1 (mensaje de error y se conservan los datos introducidos).

## Casos de aceptación
Añadidos el 2026-12-15 para los tests retroactivos y revisados por el autor. Sus tests están en `test/acceptance/001-registro-sesiones/`. "Hoy" es una fecha fija: sábado 10 de octubre de 2026, 18:30 (hora local). "Entrada válida" = tiempo 0:30:00, distancia "12,5", calorías "300", odómetro "1500" y el resto vacío. Los casos marcados "(UI)" se comprueban en las pantallas; el resto, en la validación y en los datos guardados.

### Registro
- CA-1 (RF-1): Dado que son las 18:30 del 10 de octubre de 2026, cuando se registra una sesión válida, entonces queda guardada una sesión con fecha 10/10/2026 18:30, día 10/10/2026 y exactamente los datos introducidos.
- CA-2 (RF-1, caso límite): Dado que se registra una sesión a las 23:59:59 del 10 de octubre y otra a las 00:00:01 del 11 de octubre, cuando se consultan las sesiones, entonces la primera es del día 10 y la segunda del día 11.
- CA-3 (RF-2, RF-14): Dado una sesión registrada el 10 de octubre a las 18:30, cuando el 12 de octubre se edita cambiando todos sus datos, entonces conserva la fecha 10/10/2026 18:30 y el día 10/10/2026, y tiene los datos nuevos.
- CA-4 (RF-2, UI): Dado una sesión registrada el 10 de octubre de 2026 a las 18:30, cuando se abre su edición, entonces se ve "Registrada el sábado, 10 de octubre de 2026 a las 18:30" como texto no editable y no hay ningún control para cambiar la fecha; y el formulario de una sesión nueva no muestra ninguna fecha.
- CA-5 (RF-3): Dado una entrada sin tocar (tiempo 00:00:00 y todos los campos vacíos), cuando se valida, entonces no es válida y tiene a la vez los errores: falta distancia, falta calorías, falta odómetro y tiempo fuera de rango; la velocidad máxima y el pulso máximo no tienen error.
- CA-6 (RF-3): Dado una entrada válida con la distancia "   " (solo espacios), cuando se valida, entonces no es válida y la distancia tiene el error "falta".
- CA-7 (RF-4): Dado una entrada válida con la distancia "abc", "-5", "12," o "1e3", cuando se valida, entonces no es válida y la distancia tiene el error "no numérico".
- CA-8 (RF-4): Dado una entrada válida con el odómetro "1.234,5" (separador de miles), cuando se valida, entonces no es válida y el odómetro tiene el error "no numérico".
- CA-9 (RF-4): Dado una entrada válida con un único valor fuera de rango, cuando se valida, entonces no es válida y solo ese campo tiene el error "fuera de rango" con su rango: tiempo 05:00:01 (de 1 s a 5 h); distancia "0" y "200,01" (más de 0 y hasta 200); calorías "5001" (0 a 5.000); odómetro "1000000" (0 a 999.999); velocidad máxima "0" y "101" (1 a 100); pulso máximo "39" y "241" (40 a 240).
- CA-10 (RF-4): Dado una entrada válida con un único valor con demasiados decimales, cuando se valida, entonces no es válida y solo ese campo tiene el error "demasiados decimales" con el máximo permitido: distancia "12,555" (2); odómetro "1500,123" (2); calorías "10,5" (0); velocidad máxima "30,0" (0); pulso máximo "150.5" (0).
- CA-11 (RF-4, caso límite): Dado una entrada válida con el tiempo 00:00:00, cuando se valida, entonces no es válida y el tiempo tiene el error "fuera de rango".
- CA-12 (RF-4, caso límite): Dado entradas con cada campo en su límite (tiempo 00:00:01 y 05:00:00; distancia "0,01" y "200"; calorías "0" y "5000"; odómetro "0" y "999999"; velocidad máxima "1" y "100"; pulso máximo "40" y "240"), cuando se validan, entonces todas son válidas con esos valores.
- CA-13 (RF-5, UI): Dado el selector de tiempo abierto, cuando se eligen 5 horas, entonces minutos y segundos quedan en 0 y no se pueden cambiar mientras las horas sean 5, y al aceptar el campo muestra 5:00:00; y con 1 h 23 min 45 s el campo muestra 1:23:45.
- CA-14 (RF-6): Dado una entrada válida con la velocidad máxima, el pulso máximo y la nota vacíos (o solo con espacios), cuando se valida y se registra, entonces es válida y la sesión se guarda sin velocidad máxima, sin pulso máximo y sin nota.
- CA-15 (RF-6): Dado una entrada válida con velocidad máxima "32", pulso máximo "160" y nota "  Intervalos  ", cuando se valida y se registra, entonces la sesión guarda 32, 160 y "Intervalos".
- CA-16 (RF-7): Dado una entrada válida con la distancia "12,5", "12.5" o ",5", cuando se valida, entonces es válida con distancia 12,5, 12,5 y 0,5 respectivamente; y lo mismo con el odómetro "1500,25" y "1500.25" (1500,25).
- CA-17 (RF-8, UI): Dado el formulario abierto, cuando se pulsa la ayuda ⓘ de tiempo, distancia, calorías, odómetro, velocidad máxima o pulso máximo, entonces se ve el texto de ese parámetro del glosario de `docs/ESPECIFICACION.md`; la nota no tiene ayuda.

### Historial
- CA-18 (RF-9): Dado sesiones registradas el 9 de octubre a las 10:00, el 10 de octubre a las 08:00 y el 10 de octubre a las 18:30, cuando se consulta el historial, entonces el primer día es el 10 de octubre con las sesiones de las 18:30 y las 08:00 (en ese orden) y el segundo el 9 de octubre con la de las 10:00.
- CA-19 (RF-9, caso límite): Dado dos sesiones registradas el mismo día con la misma fecha y hora, cuando se consulta el historial, entonces aparece primero la registrada en segundo lugar.
- CA-20 (RF-10, caso límite): Dado dos sesiones el 10 de octubre (12,5 km, 0:30:00, 300 kcal y 12,9 km, 0:35:20, 310 kcal) y una el 9 de octubre, cuando se consulta el historial, entonces el día 10 tiene 2 sesiones y totales de 25,4 km, 1:05:20 y 610 kcal, y el día 9, 1 sesión con sus propios totales.
- CA-21 (RF-10, UI): Con los datos de CA-20, cuando se abre el historial, entonces la cabecera del día 10 muestra "sábado, 10 de octubre de 2026", "2 sesiones", "25,4 km", "1:05:20" y "610 kcal", y la del día 9 muestra su fecha y totales sin el número de sesiones.
- CA-22 (RF-11): Dado una sesión de 12,5 km en 0:30:00, cuando se consulta, entonces su velocidad media es 25 km/h; y una de 12,9 km en 0:35:20 tiene 21,9 km/h redondeada a un decimal.
- CA-23 (RF-11, UI): Dado una sesión registrada a las 18:30 con 0:30:00, 12,5 km y 300 kcal, cuando se abre el historial, entonces su fila muestra "18:30", "0:30:00", "12,5 km", "25,0 km/h" y "300 kcal".
- CA-24 (RF-12, UI, caso límite): Dado que no hay ninguna sesión, cuando se abre el historial, entonces se ve "Aún no hay sesiones. Registra la primera con «Registrar sesión» en el inicio."; y lo mismo al borrar la última sesión que quedaba y volver al historial.

### Edición y borrado
- CA-25 (RF-13): Dado una sesión registrada hace 5 días y otra hoy, cuando se edita la de hace 5 días y después se borra, entonces la edición se guarda (con su fecha original), el borrado la elimina y la sesión de hoy no cambia.
- CA-26 (RF-13, RF-14, UI): Dado el historial con una sesión de un día anterior, cuando se toca, entonces se abre "Editar sesión" con sus datos; si se cambia la distancia a "250" y se guarda, se ve el error de rango y la sesión no cambia; si se cambia a "13" y se guarda, vuelve al historial con "Sesión actualizada" y la sesión tiene 13 km y su fecha original.
- CA-27 (RF-15, UI): Dado la edición de una sesión, cuando se pulsa "Borrar", entonces se pregunta "¿Borrar esta sesión? No se puede deshacer."; si se cancela, la sesión sigue en el formulario y en los datos; si se confirma, vuelve al historial con "Sesión borrada" y la sesión ya no existe.
- CA-28 (RF-16, UI): Dado la edición de una sesión con un campo cambiado, cuando se pulsa atrás, entonces se pregunta "¿Descartar los cambios?"; con "Seguir editando" sigue en el formulario con el cambio; con "Descartar" sale sin guardar. Si se escribe en un campo y se vuelve a dejar como estaba, atrás sale sin preguntar.

### Navegación y errores
- CA-29 (Navegación, UI): Dado el inicio, cuando se pulsa "Registrar sesión", se rellena una entrada válida y se guarda, entonces vuelve al inicio con el mensaje "Sesión guardada" y la sesión aparece en el historial (botón "Historial" del inicio).
- CA-30 (RC-1, UI, caso límite): Dado que el guardado falla, cuando se pulsa guardar con una entrada válida, entonces se ve "No se pudo guardar la sesión. Inténtalo de nuevo.", el formulario sigue abierto y conserva todos los datos introducidos.

## Fuera de alcance
- Registrar sesiones de días pasados o cambiar la fecha de una sesión.
- Comprobar el odómetro contra otras sesiones; solo se valida su rango.
- Totales por semana y por mes, y diferencia de odómetro entre sesiones (v2).
- Importar o exportar datos (v2).
- Leer los datos de la bici por Bluetooth u OCR.
- Buscar o filtrar en el historial.
- Barra de navegación inferior.

## Criterios de finalización
- Todos los RF se cumplen en un recorrido manual en Android.
- `dart format .` no deja cambios y `flutter analyze` termina sin errores ni avisos.

## Dudas abiertas
- Ninguna.
