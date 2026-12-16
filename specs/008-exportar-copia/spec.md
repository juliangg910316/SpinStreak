# Spec 008 — Exportar copia de seguridad
Estado: aprobada

## Resumen
**Qué cambia para el usuario:** un acceso nuevo, "Exportar copia", en el inicio abre una pantalla desde la que se exportan **todas** las sesiones a un archivo, en **CSV** (para abrirlo en una hoja de cálculo) o en **JSON** (copia completa, pensada para una futura importación). Al elegir el formato se abre el menú **Compartir** del sistema (Drive, correo, Archivos…) con el archivo ya preparado. Así los datos dejan de estar solo en el móvil.

**RF principales:**
- RF-1 a RF-3: la pantalla "Exportar copia", con el número de sesiones y el estado vacío.
- RF-4 a RF-6: generar el archivo y abrir el menú Compartir; cancelar no hace nada; los errores se explican.
- RF-7 a RF-10: el contenido de los archivos CSV (para Excel en español) y JSON.

**Fuera de alcance:** importar o restaurar una copia (será otra spec), copias automáticas o programadas, elegir qué sesiones exportar, subir a la nube desde la propia app y cualquier backend.

## Contexto y objetivo
Los datos solo están en el móvil (riesgo aceptado en la v1: desinstalar la app o cambiar de móvil borra el historial). La v2 añade una copia de seguridad manual: el usuario saca un archivo con todas sus sesiones y lo guarda donde quiera. La app no envía nada por su cuenta: el archivo solo sale del móvil cuando el usuario lo comparte.

## Usuarios
- El autor: un único usuario que entrena a diario.

## Historias de usuario
- HU-1. Como usuario, quiero exportar todas mis sesiones a un archivo para no perderlas si cambio de móvil o desinstalo la app.
- HU-2. Como usuario, quiero abrir la copia en una hoja de cálculo para revisar mis datos.
- HU-3. Como usuario, quiero una copia completa en un formato que una versión futura de la app pueda volver a leer.

## Definiciones
- **Copia**: un archivo con todas las sesiones guardadas en el momento de exportar, ordenadas de la más antigua a la más reciente (por fecha y hora de registro; con la misma fecha y hora, por orden de registro).
- **Formato CSV**: texto en UTF-8 con BOM, separador `;`, una cabecera y una fila por sesión, con los números y fechas en formato español (pensado para abrirlo con doble clic en Excel o Sheets en español).
- **Formato JSON**: texto en UTF-8 con un objeto que identifica la copia y la lista de sesiones, con números en formato estándar (punto decimal) y fechas ISO 8601.

## Requisitos funcionales

### Pantalla "Exportar copia"
- RF-1: CUANDO el usuario toca el acceso "Exportar copia" del inicio, EL SISTEMA abre la pantalla "Exportar copia", que muestra el número de sesiones que se van a exportar ("12 sesiones"; "1 sesión"; con separador de miles, "1.250 sesiones") y dos botones: "Exportar CSV" y "Exportar JSON".
- RF-2: EL SISTEMA explica en la pantalla, en una frase, para qué sirve cada formato: CSV "para abrirlo en una hoja de cálculo" y JSON "copia completa para restaurarla en el futuro".
- RF-3: SI no hay ninguna sesión, ENTONCES EL SISTEMA muestra "Aún no hay sesiones que exportar. Registra tu primera sesión con «Registrar sesión» en el inicio." (RC-2) y los dos botones desactivados.

### Exportar
- RF-4: CUANDO el usuario toca "Exportar CSV" o "Exportar JSON", EL SISTEMA genera la copia en ese formato con todas las sesiones y abre el menú Compartir del sistema con el archivo, llamado `rueda-viva-AAAA-MM-DD.csv` o `rueda-viva-AAAA-MM-DD.json` con la fecha local de hoy (p. ej. `rueda-viva-2026-12-16.csv`).
- RF-5: SI el usuario cierra el menú Compartir sin elegir destino, ENTONCES EL SISTEMA vuelve a la pantalla "Exportar copia" sin mostrar ningún mensaje de error.
- RF-6: SI falla la carga de las sesiones, la generación del archivo o la apertura del menú Compartir, ENTONCES EL SISTEMA muestra "No se pudo exportar la copia. Inténtalo de nuevo." y deja la pantalla como estaba.
- RF-7: EL SISTEMA no modifica ni borra ninguna sesión al exportar.

### Contenido del CSV
- RF-8: EL SISTEMA escribe en el CSV la cabecera `Fecha;Hora;Tiempo;Distancia (km);Calorías (kcal);Odómetro (km);Velocidad máxima (km/h);Pulso máximo (ppm);Nota` y, por cada sesión, una fila con:
  - fecha local como `16/12/2026`; hora local como `8:05` (H:mm);
  - tiempo como `1:05:20` (H:mm:ss);
  - distancia y odómetro con coma decimal y sin separador de miles, con los decimales guardados (`12,34`; `1234,5`; `10`);
  - calorías, velocidad máxima y pulso como enteros sin separador de miles (`1200`);
  - los campos opcionales sin dato (velocidad máxima, pulso, nota) como celda vacía.
- RF-9: SI una nota contiene `;`, comillas dobles o saltos de línea, ENTONCES EL SISTEMA la escribe entre comillas dobles y duplica las comillas internas (`"Dijo ""uf""; duro"`), de modo que la nota se lee intacta en una sola celda.

### Contenido del JSON
- RF-10: EL SISTEMA escribe en el JSON un objeto con:
  - `"app": "Rueda Viva"`, `"formato": 1` y `"exportado"`: fecha y hora local de la exportación en ISO 8601 con desfase horario (`"2026-12-16T18:30:00+01:00"`);
  - `"sesiones"`: una lista con un objeto por sesión con las claves `fecha` (ISO 8601 local con desfase horario), `dia` (`"2026-12-16"`), `tiempoSegundos` (entero), `distanciaKm` (número), `calorias` (entero), `odometroKm` (número), `velocidadMaxKmh` (entero o `null`), `pulsoMax` (entero o `null`) y `nota` (texto o `null`).

## Requisitos no funcionales
- La exportación no necesita conexión ni envía nada por su cuenta: solo el usuario decide el destino en el menú Compartir (constitución, principio 4).
- Con 1.000 sesiones, el menú Compartir se abre en menos de 2 segundos desde que se toca el botón en un móvil de gama media.
- La pantalla y el acceso del inicio siguen el diseño de la spec 005 (claro y oscuro). El acceso usa un icono de descarga o copia de seguridad (no la llama, que es la racha).
- Se cumplen los requisitos comunes RC-1 a RC-3 de `docs/ESPECIFICACION.md` (los formatos del archivo los fija esta spec).

## Navegación
- **Inicio → Exportar copia**: acceso "Exportar copia" en la zona de accesos del inicio, después de "Historial", "Calendario", "Récords" y "Evolución" (spec 009), con su mismo estilo (spec 005, RF-9). Si no caben en una fila, pasan a una segunda fila; todos se ven sin desplazamiento horizontal.
- **Exportar copia → menú Compartir** del sistema (RF-4) → vuelve a "Exportar copia".
- **Exportar copia → Inicio**: con "Atrás".

## Casos límite
- Sin sesiones: RF-3 (no se genera un archivo vacío).
- Una sola sesión: "1 sesión" y un archivo con una fila (CSV) o una lista de un elemento (JSON).
- Varias sesiones el mismo día: se exportan todas, cada una en su fila.
- Distancia con 0, 1 o 2 decimales: se escribe tal cual se guardó, sin rellenar ceros (`10`, `10,5`, `10,25` en CSV; `10`, `10.5`, `10.25` en JSON).
- Nota con acentos, eñes o emojis: se conserva (UTF-8; el BOM del CSV hace que Excel la muestre bien).
- Nota con `;`, comillas o saltos de línea: RF-9.
- Sesiones registradas en horario de verano y de invierno: cada fecha lleva su propio desfase en el JSON (`+02:00` / `+01:00`); en el CSV, fecha y hora locales.
- Se exporta dos veces el mismo día: el archivo se llama igual; el destino decide si lo sustituye o lo renombra.
- El usuario cancela el menú Compartir: RF-5.

## Casos de aceptación
"Hoy" es una fecha fija: miércoles 16 de diciembre de 2026, 18:30 (hora local, Europe/Madrid, +01:00). Los casos "(UI)" se comprueban en las pantallas; el resto, en la generación del contenido del archivo.

**Datos base:**
- S1: viernes 10 de julio de 2026, 8:05 (+02:00) — 1:05:20, 12,34 km, 1200 kcal, odómetro 1234,5 km, velocidad máxima 32, pulso 160, nota «Dijo "uf"; duro».
- S2: miércoles 16 de diciembre de 2026, 18:00 — 0:30:00, 10 km, 300 kcal, odómetro 1244,5 km, sin velocidad máxima, pulso ni nota.

### Pantalla
- CA-1 (RF-1, RF-2) (UI): Dado S1 y S2, cuando se abre "Exportar copia" desde el acceso del inicio, entonces se ven "2 sesiones", las frases de RF-2 y los botones "Exportar CSV" y "Exportar JSON" activos.
- CA-2 (RF-1, caso límite) (UI): Dado solo S2, cuando se abre "Exportar copia", entonces se ve "1 sesión".
- CA-3 (RF-3) (UI): Dado que no hay sesiones, cuando se abre "Exportar copia", entonces se ve el mensaje de RF-3 y los dos botones están desactivados.

### Exportar
- CA-4 (RF-4) (UI): Dado S1 y S2, cuando se toca "Exportar CSV", entonces se pide compartir un archivo llamado `rueda-viva-2026-12-16.csv` con el contenido CSV de las dos sesiones; y con "Exportar JSON", `rueda-viva-2026-12-16.json` con el contenido JSON.
- CA-5 (RF-5) (UI): Dado S1, cuando se toca "Exportar CSV" y el usuario cierra el menú Compartir sin elegir destino, entonces la pantalla sigue igual y no aparece ningún mensaje de error.
- CA-6 (RF-6) (UI): Dado que falla la carga de las sesiones, o que falla la apertura del menú Compartir, cuando se toca "Exportar JSON", entonces se ve "No se pudo exportar la copia. Inténtalo de nuevo.".
- CA-7 (RF-7): Dado S1 y S2, cuando se exporta en los dos formatos, entonces siguen guardadas exactamente las mismas dos sesiones con los mismos datos.

### CSV
- CA-8 (RF-8, RF-9): Dado S1 y S2, cuando se genera el CSV, entonces empieza por el BOM de UTF-8, la primera línea es la cabecera de RF-8 y las filas son, en este orden:
  `10/07/2026;8:05;1:05:20;12,34;1200;1234,5;32;160;"Dijo ""uf""; duro"` y
  `16/12/2026;18:00;0:30:00;10;300;1244,5;;;`.
- CA-9 (RF-9, caso límite): Dado una sesión con la nota «Línea 1» + salto de línea + «Línea 2», cuando se genera el CSV y se vuelve a leer con un lector CSV estándar con separador `;`, entonces la nota es exactamente la original, en una sola celda.
- CA-10 (caso límite): Dado una sesión con la nota «Pedaleo en el salón 🚴 ñandú», cuando se genera el CSV, entonces la nota aparece tal cual (sin comillas, al no tener `;`, comillas ni saltos de línea).

### JSON
- CA-11 (RF-10): Dado S1 y S2, cuando se genera el JSON y se lee, entonces `app` es "Rueda Viva", `formato` es 1, `exportado` es "2026-12-16T18:30:00+01:00" y `sesiones` tiene dos objetos en el orden S1, S2: S1 con `fecha` "2026-07-10T08:05:00+02:00", `dia` "2026-07-10", `tiempoSegundos` 3920, `distanciaKm` 12.34, `calorias` 1200, `odometroKm` 1234.5, `velocidadMaxKmh` 32, `pulsoMax` 160 y `nota` «Dijo "uf"; duro»; S2 con `tiempoSegundos` 1800, `distanciaKm` 10, `velocidadMaxKmh`, `pulsoMax` y `nota` a `null`.
- CA-12 (caso límite): Dado dos sesiones el mismo día registradas a las 10:00 y a las 18:00, cuando se genera cualquiera de los dos formatos, entonces aparecen las dos, primero la de las 10:00.

### Inicio
- CA-13 (Navegación) (UI): Dado el inicio, entonces se ve el acceso "Exportar copia" junto a los demás accesos, sin desplazamiento horizontal, y al tocarlo se abre la pantalla "Exportar copia".

## Fuera de alcance
- Importar o restaurar una copia (otra spec; deberá decidir cómo encaja con "no se registran días pasados").
- Copias automáticas, programadas o en la nube; recordatorios de hacer copia.
- Exportar solo algunas sesiones o un rango de fechas.
- Otros formatos (Excel nativo, PDF).
- Guardar directamente en una carpeta elegida (el menú Compartir ya ofrece "Guardar en Archivos" o similar).

## Criterios de finalización
- Todos los casos de aceptación en verde en `test/acceptance/008-exportar-copia/`.
- `dart format .` sin cambios, `flutter analyze` sin avisos y `flutter test` en verde.
- Recorrido manual del autor en el móvil: exportar CSV, abrirlo en una hoja de cálculo y ver los datos bien en columnas; exportar JSON y guardarlo (p. ej. en Drive o Archivos).

## Dudas abiertas
- Ninguna. (La forma de abrir el menú Compartir necesita una dependencia nueva: se aprobará en el plan.)
