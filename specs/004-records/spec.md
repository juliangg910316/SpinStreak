# Spec 004 — Récords personales
Estado: implementada

## Resumen
**Qué cambia para el usuario:** una pantalla "Récords", a la que se llega desde el inicio, muestra los mejores valores conseguidos en una sola sesión. Son cinco: sesión más larga, mayor distancia, más calorías, mayor velocidad máxima y mayor pulso máximo. Cada uno aparece con su valor y la fecha de su sesión. Al tocar un récord se abre su sesión para corregirla. Al registrar una sesión que bate algún récord, el aviso "Sesión guardada" pasa a celebrarlo: "Sesión guardada. ¡Nuevo récord de distancia!".

**RF principales:**
- RF-1 a RF-7: la pantalla de récords, con "Sin datos", el estado vacío, los empates (gana la sesión más antigua) y el error de carga.
- RF-8 y RF-9: corregir la sesión de un récord.
- RF-10 a RF-12: el aviso solo al registrar. Solo cuenta superar el récord, no igualarlo, y nunca avisa con la primera sesión.

**Cambio del 2026-12-16:** se añade el récord de **calorías** (de 4 a 5 récords), detrás de la distancia. Las calorías son obligatorias, así que siempre tienen dato, aunque sean una estimación de la bici. Cambian RF-1, RF-4, RF-10, la tabla de definiciones, los formatos, los casos límite y los casos de aceptación CA-1, CA-3, CA-7, CA-8, CA-11 a CA-14. Hay casos nuevos: CA-26 a CA-30.

**Fuera de alcance:** el aviso al editar, los récords por día, semana o mes, el récord de velocidad media, las celebraciones más allá del mensaje y el historial de récords anteriores.

## Contexto y objetivo
Superar las propias marcas es otra fuente de motivación. La app muestra en una pantalla propia los mejores valores alcanzados en una sola sesión y celebra el momento en que se bate uno al registrar una sesión. Desde los récords también se puede corregir una marca mal copiada.

## Usuarios
- El autor: un único usuario que entrena a diario.

## Historias de usuario
- HU-1. Como usuario, quiero ver mis récords personales para saber qué marcas puedo superar.
- HU-2. Como usuario, quiero saber cuándo conseguí cada récord.
- HU-3. Como usuario, quiero que la app me avise al registrar una sesión que bate un récord, para celebrarlo en el momento.
- HU-4. Como usuario, quiero abrir la sesión de un récord para corregirla si la copié mal.

## Definiciones
- **Récord**: el valor más alto de un parámetro en una sola sesión (no la suma de un día). Hay cinco, en este orden:

  | Récord | Parámetro | Tipo (spec 001) |
  | --- | --- | --- |
  | Sesión más larga | Tiempo | Horas, minutos y segundos, hasta 5:00:00 |
  | Mayor distancia | Distancia | km, hasta 2 decimales |
  | Más calorías | Calorías | kcal, entero de 0 a 5.000 (obligatorio) |
  | Mayor velocidad máxima | Velocidad máxima (opcional) | km/h, entero |
  | Mayor pulso máximo | Pulso máximo (opcional) | ppm, entero |

- **Sesión del récord**: la sesión que tiene el valor del récord. Si varias empatan, la más antigua (la primera vez que se consiguió).
- **Batir un récord**: que una sesión nueva tenga un valor **estrictamente mayor** que el récord que había antes de registrarla. Igualarlo no lo bate. Si antes no había ninguna sesión con ese dato, no hay récord que batir.

## Requisitos funcionales

### Pantalla de récords
- RF-1: EL SISTEMA muestra en la pantalla "Récords" los cinco récords, en el orden de la tabla de definiciones, cada uno con su nombre y su valor.
- RF-2: EL SISTEMA muestra junto a cada récord la fecha de su sesión.
- RF-3: SI ninguna sesión tiene velocidad máxima o pulso máximo, ENTONCES EL SISTEMA muestra ese récord como "Sin datos".
- RF-4: SI no hay ninguna sesión, ENTONCES EL SISTEMA muestra los cinco récords como "Sin datos" y, encima, el mensaje "Aún no hay récords. Registra tu primera sesión con «Registrar sesión» en el inicio." (RC-2).
- RF-5: CUANDO se registra, edita o borra una sesión, EL SISTEMA recalcula los récords sin reiniciar la app.
- RF-6: SI dos o más sesiones empatan en un récord, ENTONCES EL SISTEMA muestra la fecha de la más antigua.
- RF-7: SI falla la carga de las sesiones, ENTONCES EL SISTEMA muestra "No se pudieron cargar los récords." en lugar de los récords.

### Corregir un récord
- RF-8: CUANDO el usuario toca un récord con valor, EL SISTEMA abre la edición de su sesión (spec 001: "Editar sesión", con "Borrar"). Un récord "Sin datos" no hace nada al tocarlo.
- RF-9: CUANDO el usuario vuelve de editar o borrar esa sesión, EL SISTEMA recalcula los récords y muestra "Sesión actualizada" o "Sesión borrada".

### Aviso de récord al registrar
- RF-10: CUANDO el usuario registra una sesión nueva que bate uno o más récords, EL SISTEMA muestra al volver al inicio, en lugar de "Sesión guardada" (spec 001):
  - con un récord: "Sesión guardada. ¡Nuevo récord de <récord>!";
  - con varios: "Sesión guardada. ¡Nuevos récords de <récord>, <récord> y <récord>!".

  Los récords se nombran "tiempo", "distancia", "calorías", "velocidad máxima" y "pulso máximo", en el orden de la tabla de definiciones.
- RF-11: SI la sesión registrada no bate ningún récord (incluida la primera sesión de todas, y la primera con velocidad máxima o pulso máximo), ENTONCES EL SISTEMA muestra solo "Sesión guardada".
- RF-12: CUANDO el usuario edita una sesión, EL SISTEMA no muestra aviso de récord, aunque la sesión pase a tener uno.

## Requisitos no funcionales
- Cada valor se muestra con su unidad y el mismo formato que el historial de la spec 001:
  - tiempo como "1:05:20";
  - distancia como "12,34 km";
  - calorías como "500 kcal" (con separador de miles: "1.200 kcal");
  - velocidad máxima como "32 km/h";
  - pulso como "160 ppm";
  - fecha en español, como "sábado, 10 de octubre de 2026".
- La tarjeta "Más calorías" sigue el diseño de las demás (spec 005, RF-29 y RF-30) con un icono de **rayo**. Así amplía la lista de iconos de RF-29 (cronómetro, ruta, rayo, velocímetro y corazón). No se usa la llama, que es el símbolo de la racha.
- Se cumplen los requisitos comunes RC-1 a RC-3 de `docs/ESPECIFICACION.md`.

## Navegación
- **Inicio → Récords**: acceso "Récords" en la fila de accesos del inicio, junto a "Historial" y "Calendario" y con su mismo estilo (spec 005, RF-9). Al volver, el inicio se actualiza (spec 002, RF-6).
- **Récords → Editar sesión**: tocar un récord con valor (RF-8); al volver se aplica RF-9.
- **Récords → Inicio**: con "Atrás".
- **Registrar sesión → Inicio**: el aviso de RF-10 sustituye a "Sesión guardada".

## Casos límite
- Se borra o edita la sesión de un récord: el récord pasa a la siguiente mejor sesión, o a "Sin datos" si ya no queda ninguna con ese dato.
- Sesiones sin velocidad máxima ni pulso (campos opcionales): no compiten en esos récords.
- Las calorías son obligatorias: toda sesión compite en ese récord, que solo está "Sin datos" cuando no hay ninguna sesión. Un récord de 0 kcal (todas las sesiones con 0) es un récord válido y se muestra como "0 kcal". Una sesión nueva con 0 kcal nunca lo bate.
- Las calorías son una estimación de la bici (glosario de `docs/ESPECIFICACION.md`): el récord se trata igual que los demás, sin avisos ni matices especiales.
- Con cinco tarjetas, la pantalla "Récords" puede no caber entera en un móvil pequeño: se desplaza en vertical y se llega a todos los récords.
- Varias sesiones el mismo día: cada una compite por separado.
- La velocidad máxima, el pulso y las calorías son enteros, así que los empates son frecuentes: se aplica RF-6, y un empate no bate el récord (no hay aviso).
- Se edita una sesión: su fecha no cambia (spec 001, RF-14), pero sus valores sí, así que puede ganar o perder un récord (sin aviso, RF-12).
- La primera sesión de todas, o la primera tras borrar todas: no avisa (RF-11).
- Se baten varios récords a la vez: un único mensaje con todos (RF-10).
- Falla el guardado de la sesión: se aplica RC-1 y no hay aviso de récord.
- Al registrar, falla la lectura de las sesiones anteriores (necesaria para saber si se bate un récord): la sesión se guarda igual (RC-1: guardar es lo importante) y se muestra solo "Sesión guardada", sin aviso de récord.

## Casos de aceptación
Añadidos el 2026-12-15 para los tests retroactivos y revisados por el autor; actualizados el 2026-12-16 con el récord de calorías. Sus tests están en `test/acceptance/004-records/`. "Hoy" es una fecha fija: sábado 10 de octubre de 2026, 18:30 (hora local). Las sesiones de días anteriores se registran con el reloj en ese día. Los casos marcados "(UI)" se comprueban en las pantallas; el resto, en el cálculo de los récords.

**Datos base** (se usan en varios casos):
- S1: jueves 8 de octubre, 10:00 — 1:05:20, 12,34 km, 500 kcal, sin velocidad máxima ni pulso.
- S2: viernes 9 de octubre, 10:00 — 0:30:00, 10 km, 300 kcal, velocidad máxima 32, pulso 160.
- S3: sábado 10 de octubre, 18:30 — 0:20:00, 8 km, 200 kcal, velocidad máxima 32, pulso 140.

Si un caso no dice las calorías de una sesión nueva, tiene menos de 500 kcal, así que no bate el récord de calorías de S1.

### Cálculo de los récords
- CA-1 (RF-1, RF-2, RF-6): Dado S1, S2 y S3, cuando se calculan los récords, entonces hay cinco, en el orden tiempo, distancia, calorías, velocidad máxima y pulso máximo: tiempo, distancia y calorías de S1, velocidad máxima de S2 (empata con S3, que es más reciente) y pulso de S2.
- CA-2 (RF-3): Dado solo sesiones sin velocidad máxima ni pulso, cuando se calculan los récords, entonces la velocidad máxima y el pulso máximo no tienen sesión ("Sin datos") y el tiempo, la distancia y las calorías sí.
- CA-3 (RF-4): Dado que no hay ninguna sesión, cuando se calculan los récords, entonces los cinco están sin sesión.
- CA-4 (RF-6, caso límite): Dado dos sesiones registradas con la misma fecha y hora y la misma distancia, cuando se calculan los récords, entonces el de distancia es de la que se registró primero.
- CA-5 (caso límite): Dado dos sesiones el mismo día, de 10 km y de 12 km, cuando se calculan los récords, entonces el de distancia es la de 12 km (compiten por separado, no se suman).
- CA-6 (RF-5, caso límite): Dado S1, S2 y S3, cuando se edita S1 a 9 km y se recargan los récords, entonces el de distancia pasa a S2; y cuando después se borran S2 y S3, el de velocidad máxima y el de pulso máximo pasan a "Sin datos".
- CA-26 (RF-1, RF-6, caso límite): Dado S1 y una sesión posterior también de 500 kcal, cuando se calculan los récords, entonces el de calorías es de S1 (empate: la más antigua); y dado solo sesiones de 0 kcal, el de calorías tiene sesión (la más antigua), no está "Sin datos".
- CA-27 (RF-5, caso límite): Dado S1, S2 y S3, cuando se borra S1 y se recargan los récords, entonces el de calorías pasa a S2 (300 kcal); y cuando después se edita S3 a 350 kcal, pasa a S3.

### Récords batidos
- CA-7 (RF-10, caso límite): Dado S1, S2 y S3, cuando se comprueba una sesión nueva de 1:10:00, 13 km, 400 kcal, velocidad máxima 32 y pulso 170, entonces bate tiempo, distancia y pulso máximo, en ese orden; las calorías (400 < 500) y la velocidad máxima (empata) no cuentan.
- CA-8 (RF-10): Dado S1, S2 y S3, cuando se comprueba una sesión nueva de 1:10:00, 13 km, 600 kcal, velocidad máxima 33 y pulso 170, entonces bate los cinco, en el orden tiempo, distancia, calorías, velocidad máxima y pulso máximo.
- CA-9 (RF-11, caso límite): Dado que no hay ninguna sesión anterior (la primera de todas, o la primera tras borrarlas todas), cuando se comprueba una sesión nueva con todos los datos, entonces no bate ningún récord.
- CA-10 (RF-11, caso límite): Dado solo S1 (sin velocidad máxima ni pulso), cuando se comprueba una sesión nueva de 0:10:00, 13 km, velocidad máxima 30 y pulso 150, entonces solo bate distancia: la primera velocidad máxima y el primer pulso no cuentan.
- CA-11 (RF-11, caso límite): Dado S1, S2 y S3, cuando se comprueba una sesión nueva igual al récord en todo (1:05:20, 12,34 km, 500 kcal, 32, 160) o menor en todo, entonces no bate ninguno.
- CA-28 (RF-10, caso límite): Dado S1, S2 y S3, cuando se comprueba una sesión nueva de 0:10:00, 5 km y 501 kcal, sin opcionales, entonces solo bate calorías; y con 0 kcal en lugar de 501, no bate ninguno.

### Pantalla de récords
- CA-12 (RF-1, RF-2, RF-6, UI): Dado S1, S2 y S3, cuando se abre "Récords", entonces se ven de arriba abajo "Sesión más larga" con "1:05:20" y "jueves, 8 de octubre de 2026"; "Mayor distancia" con "12,34 km" y "jueves, 8 de octubre de 2026"; "Más calorías" con "500 kcal" y "jueves, 8 de octubre de 2026"; "Mayor velocidad máxima" con "32 km/h" y "viernes, 9 de octubre de 2026" (empate: la más antigua); y "Mayor pulso máximo" con "160 ppm" y "viernes, 9 de octubre de 2026".
- CA-13 (RF-3, UI): Dado solo S1, cuando se abre "Récords", entonces "Mayor velocidad máxima" y "Mayor pulso máximo" muestran "Sin datos", sin valor ni fecha, y el tiempo, la distancia y las calorías muestran sus valores.
- CA-14 (RF-4, UI): Dado que no hay ninguna sesión, cuando se abre "Récords", entonces se ve "Aún no hay récords. Registra tu primera sesión con «Registrar sesión» en el inicio." encima de los cinco récords, y los cinco muestran "Sin datos".
- CA-15 (RF-7, UI): Dado que falla la carga de las sesiones, cuando se abre "Récords", entonces se ve "No se pudieron cargar los récords." y no se ve ningún récord.
- CA-29 (RNF de formato, UI): Dado una única sesión de 1.200 kcal, cuando se abre "Récords", entonces "Más calorías" muestra "1.200 kcal" con su fecha.

### Corregir un récord
- CA-16 (RF-8, UI): Dado S1, S2 y S3, cuando se toca "Mayor distancia", entonces se abre "Editar sesión" con los datos de S1 (distancia "12,34") y el botón "Borrar"; y dado solo S1, cuando se toca "Mayor pulso máximo" ("Sin datos"), entonces no pasa nada y sigue en "Récords".
- CA-17 (RF-9, RF-5, UI): Dado S1, S2 y S3, cuando se toca "Mayor distancia", se cambia la distancia a "9" y se guarda, entonces vuelve a "Récords" con "Sesión actualizada" y "Mayor distancia" muestra "10 km" y "viernes, 9 de octubre de 2026".
- CA-18 (RF-9, RF-5, UI): Dado S1, S2 y S3, cuando se toca "Mayor pulso máximo", se pulsa "Borrar" y se confirma, entonces vuelve a "Récords" con "Sesión borrada" y "Mayor pulso máximo" muestra "140 ppm" y "sábado, 10 de octubre de 2026".

### Aviso de récord al registrar
- CA-19 (RF-10, UI): Dado S1, S2 y S3, cuando desde el inicio se registra una sesión de 1:10:00, 13 km, velocidad máxima 32 y pulso 170, entonces vuelve al inicio con "Sesión guardada. ¡Nuevos récords de tiempo, distancia y pulso máximo!".
- CA-20 (RF-10, UI): Dado S1, S2 y S3, cuando desde el inicio se registra una sesión de 0:10:00 y 13 km, sin opcionales, entonces vuelve al inicio con "Sesión guardada. ¡Nuevo récord de distancia!".
- CA-21 (RF-11, UI): Dado que no hay ninguna sesión, cuando desde el inicio se registra una sesión con todos los datos, entonces vuelve al inicio solo con "Sesión guardada"; y dado S1, S2 y S3, una sesión de 0:10:00 y 5 km también muestra solo "Sesión guardada".
- CA-22 (RF-12, UI): Dado S1, S2 y S3, cuando desde "Récords" se toca "Mayor velocidad máxima" (S2), se cambia a 1:30:00 y 20 km y se guarda, entonces se ve "Sesión actualizada" sin aviso de récord; y la edición termina sin récords batidos aunque S2 pase a tener los de tiempo y distancia.
- CA-23 (RC-1, caso límite): Dado S1, S2 y S3 y que el guardado falla, cuando se intenta registrar una sesión que batiría récords, entonces se ve "No se pudo guardar la sesión. Inténtalo de nuevo.", el formulario sigue abierto y no hay aviso de récord ni récords batidos.
- CA-25 (RF-11, RC-1, caso límite, UI): Dado S1, S2 y S3 y que falla la lectura de las sesiones anteriores pero no el guardado, cuando desde el inicio se registra una sesión de 1:10:00, 13 km, velocidad máxima 32 y pulso 170, entonces la sesión queda guardada y vuelve al inicio solo con "Sesión guardada".
- CA-30 (RF-10, UI): Dado S1, S2 y S3, cuando desde el inicio se registra una sesión de 0:10:00, 5 km y 600 kcal, sin opcionales, entonces vuelve al inicio con "Sesión guardada. ¡Nuevo récord de calorías!"; y una de 1:10:00, 13 km, 600 kcal y pulso 170 muestra "Sesión guardada. ¡Nuevos récords de tiempo, distancia, calorías y pulso máximo!".

### Navegación
- CA-24 (Navegación, RF-5, UI): Dado S1, S2 y S3, cuando desde el inicio se toca "Récords", entonces se abre la pantalla "Récords"; con "Atrás" vuelve al inicio; y si después se registra una sesión de 13 km y se vuelve a abrir "Récords", "Mayor distancia" muestra "13 km" con la fecha de hoy.

## Fuera de alcance
- Aviso de récord al editar una sesión.
- Récords por día, semana o mes.
- Récord de velocidad media.
- Insignias, animaciones y celebraciones más allá del mensaje (v2).
- Historial de récords anteriores (solo se ve el récord actual).

## Criterios de finalización
- Todos los RF se cumplen en la revisión del código y en un recorrido manual en Android o iOS.
- `dart format .` no deja cambios y `flutter analyze` termina sin errores ni avisos.

## Dudas abiertas
- Ninguna.
