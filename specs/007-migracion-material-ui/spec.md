# Spec 007 — Migración a material_ui y cupertino_ui
Estado: implementada

## Resumen
**Qué cambia para el usuario:** nada. La app se ve y se comporta exactamente igual en Android y en iOS, en modo claro y oscuro. Es un cambio interno: desde Flutter 3.50, el SDK marca como obsoletas sus bibliotecas de componentes Material y Cupertino. Han pasado a dos paquetes propios, `material_ui` y `cupertino_ui`, y la app pasa a usarlos.

**Por qué:** el análisis estático da 31 avisos de obsolescencia que la constitución (principio 6) no admite. Hoy el CI los tolera con un filtro. Cuando Flutter retire las bibliotecas antiguas, la app dejaría de compilar.

**RF principales:**
- Ningún archivo de la app ni de los tests usa las bibliotecas obsoletas (RF-1).
- El análisis termina sin avisos y el CI deja de tolerarlos (RF-2, RF-3).
- Los textos propios de los componentes siguen en español (RF-4).
- Colores, tipografía y comportamiento de las specs 001 a 006 no cambian (RF-5 a RF-7).

**Queda fuera:** actualizar otras dependencias, cambios visuales o de comportamiento, cambios en los datos.

## Contexto y objetivo
Flutter 3.50 (deprecación desde la 3.47) mueve los componentes Material y Cupertino del SDK a los paquetes `material_ui` y `cupertino_ui`. Con ellos se mueven también las traducciones de esos componentes (`GlobalMaterialLocalizations`). Hoy los usan 17 archivos de la app y 8 de los tests de aceptación (specs 001 a 004).

El objetivo es pasar a los paquetes nuevos sin que el usuario note ninguna diferencia, recuperar un `flutter analyze` sin avisos y endurecer el CI para que vuelva a exigirlo.

## Decisiones del autor (2026-12-16)
Estas decisiones cubren excepciones de la skill `sdd` y quedan aprobadas con la spec:
- **Dependencias nuevas aprobadas:** `material_ui` (^1.14.0) y `cupertino_ui` (^1.1.8).
- **Adaptación mecánica de los tests de aceptación aprobada:** en los 8 archivos de `test/acceptance/` (001 a 004) solo cambian los imports de las bibliotecas obsoletas por los de los paquetes nuevos. No cambia nada más. La aplica QA y el validador comprueba el diff.
- **Constitución y `AGENTS.md`:** `material_ui` y `cupertino_ui` se nombran de forma explícita en el stack (principio 1 y sección "Stack"), como parte de Flutter.
- **CI:** se quita el filtro que tolera los avisos `deprecated_member_use`.
- **Diferencias visibles:** si aparece alguna, se corrige hasta que la app se vea como antes, sin cambiar esta spec.
- **Comprobación visual:** el recorrido manual del autor.
- **`flutter_localizations` se quita de las dependencias** (decisión del autor tras la validación, 2026-12-16): ya no la importa nadie, porque sus traducciones llegan por los paquetes nuevos. Excepción a RNF-3.

## Usuarios
- El autor: único usuario de la app y mantenedor del código.

## Historias de usuario
- HU-1. Como usuario, quiero que la app se vea y funcione igual tras la migración, para no notar el cambio.
- HU-2. Como mantenedor, quiero que el análisis estático termine sin avisos, para que el CI detecte cualquier aviso nuevo.
- HU-3. Como mantenedor, quiero dejar de depender de bibliotecas que Flutter va a retirar, para poder seguir actualizando Flutter.

## Definiciones
- **Bibliotecas obsoletas**: `package:flutter/material.dart` y `package:flutter/cupertino.dart`, y cualquier símbolo que el SDK marque como obsoleto y que tenga un sustituto en `material_ui` o `cupertino_ui` (p. ej. `GlobalMaterialLocalizations`).
- **Paquetes nuevos**: `material_ui` y `cupertino_ui`.
- **Sin cambio visible**: en cada pantalla, en claro y en oscuro, se mantienen los mismos colores, textos, tipografía, tamaños, iconos, posiciones y respuestas a los toques que antes de la migración. Así lo comprueba el autor en su recorrido.
- **Aviso del análisis**: cualquier línea `error`, `warning` o `info` de `flutter analyze`.

## Requisitos funcionales

### Migración
- RF-1: EL SISTEMA no importa las bibliotecas obsoletas en ningún archivo Dart propio, ni de la app ni de los tests (se excluye el código generado). Usa en su lugar los paquetes nuevos.
- RF-2: EL SISTEMA no tiene ningún aviso de `flutter analyze`, tampoco de tipo `deprecated_member_use`.
- RF-3: CUANDO `flutter analyze` da cualquier aviso, también de tipo `info` o `deprecated_member_use`, EL SISTEMA de integración continua (job "Verificación") falla.

### Sin cambio visible
- RF-4: EL SISTEMA sigue mostrando en español los textos propios de los componentes Material y Cupertino (p. ej. el texto de ayuda del botón de volver o los del selector de tiempo), como exige RC-3.
- RF-5: EL SISTEMA mantiene en claro y en oscuro los colores de la paleta y los colores por modo de la spec 005 ("Definiciones" y "Colores por modo").
- RF-6: EL SISTEMA mantiene la tipografía de la spec 005: Figtree en los textos y Bricolage Grotesque en los títulos y números, con los mismos tamaños y pesos.
- RF-7: EL SISTEMA mantiene sin cambios el comportamiento de las specs 001 a 006: sus casos de aceptación siguen cumpliéndose.

### Documentación
- RF-8: (requisito del proyecto, no de la app) La constitución (principio 1) y `AGENTS.md` (sección "Stack") nombran `material_ui` y `cupertino_ui` como parte del stack permitido.

## Requisitos no funcionales
- RNF-1: La base de datos, sus tablas y su `schemaVersion` no cambian. Instalar la versión nueva encima de la anterior conserva todas las sesiones.
- RNF-2: Los identificadores de la app, su nombre, su icono y sus permisos no cambian.
- RNF-3: No se añade ninguna dependencia aparte de las dos aprobadas ni se actualizan las existentes (salvo quitar `flutter_localizations`, ver "Decisiones del autor"): la resolución de versiones solo añade `material_ui` y `cupertino_ui` (comprobado con `flutter pub add --dry-run` el 2026-12-16). Si cambiara alguna otra, se para y se pregunta.
- RNF-4: Los paquetes nuevos se incluyen al compilar la app: no se descarga nada en tiempo de ejecución.

## Navegación
No cambia. Las mismas pantallas (inicio, formulario, historial, calendario, récords), con las mismas rutas y transiciones.

## Casos límite
- **Un símbolo sin equivalente directo en los paquetes nuevos** (p. ej. algo que solo exista en `widgets.dart` o en otro paquete del SDK): se importa de donde corresponda sin usar las bibliotecas obsoletas. Si no hay forma de hacerlo sin cambiar algo visible, se para y se pregunta al autor.
- **Un componente con un valor por defecto distinto en el paquete nuevo** (color, margen, animación): se ajusta el tema o el widget hasta recuperar el aspecto anterior (decisión del autor).
- **Traducciones**: si al cambiar de biblioteca algún texto propio de los componentes saliera en inglés, es un fallo de RF-4.
- **Iconos**: los iconos Material y Cupertino siguen viéndose igual. El paquete de iconos Cupertino ya existente se mantiene.
- **Tests de aceptación 005 y 006**: no tienen carpeta en `test/acceptance/`, así que no hay nada que adaptar. Su cumplimiento lo cubre el recorrido manual.

## Casos de aceptación
- CA-1 (RF-1): Dado el código del proyecto, cuando se buscan imports de `package:flutter/material.dart` o `package:flutter/cupertino.dart` en los archivos `.dart` de `lib/` y `test/` (sin contar `*.g.dart` ni `*.freezed.dart`), entonces no hay ninguno.
- CA-2 (RF-4): Dada la app en marcha en español, cuando se abre una pantalla secundaria, entonces el texto de ayuda del botón de volver de Material está en español ("Atrás").
- CA-3 (RF-4): Dada la app en marcha en español, cuando se consultan las traducciones de los componentes Material y Cupertino de la app, entonces las dos están en español.
- CA-4 (RF-5): Dado el tema claro de la app, cuando se consultan el fondo de pantalla, el color principal y el texto principal, entonces son `#FFF8F3`, `#FF5A1F` y `#1F1A17`.
- CA-5 (RF-5): Dado el tema oscuro de la app, cuando se consultan el fondo de pantalla, el color principal y el texto principal, entonces son `#1C1B1F`, `#FF5A1F` y `#F4EDE8`.
- CA-6 (RF-6): Dado el tema de la app, en claro y en oscuro, cuando se consultan las familias tipográficas de los textos y de los títulos, entonces son Figtree y Bricolage Grotesque.
- CA-7 (RF-7): Dados los tests de aceptación de las specs 001 a 004 con los imports adaptados, cuando se ejecutan, entonces pasan todos. El diff de `test/acceptance/` respecto a `master` en el commit `44c8b31` (antes de esta spec) solo cambia líneas de import (lo comprueba el validador).
- CA-8 (RF-2): Dado el proyecto migrado, cuando se ejecuta `flutter analyze`, entonces termina con "No issues found!" (lo comprueba el validador; no es un test de QA).
- CA-9 (RF-3): Dado el workflow de CI, cuando se revisa el paso de análisis, entonces ya no tolera los avisos `deprecated_member_use` y falla con cualquier aviso (lo comprueba el validador; no es un test de QA).
- CA-10 (RF-8): Dados la constitución y `AGENTS.md`, cuando se leen el principio 1 y la sección "Stack", entonces nombran `material_ui` y `cupertino_ui` (lo comprueba el validador; no es un test de QA).
- CA-11 (RF-5, RF-6, RF-7, RNF-1): Dada la app instalada encima de la versión anterior con sesiones registradas, cuando el autor recorre todas las pantallas en claro y en oscuro (incluidos el formulario, el selector de tiempo, la ayuda ⓘ, el borrado con confirmación, el calendario y los récords), entonces todo se ve y responde como antes y las sesiones siguen ahí (recorrido manual del autor).

## Fuera de alcance
- Actualizar otras dependencias (hay 32 con versiones mayores disponibles) o la versión de Flutter.
- Cualquier cambio visual o de comportamiento, aunque sea una mejora.
- Tests de aceptación nuevos para las specs 005 y 006.
- Golden tests o comparación automática de capturas (el autor eligió el recorrido manual).
- Cambios en la base de datos.

## Criterios de finalización
- `dart format .` sin cambios, `flutter analyze` con "No issues found!" y `flutter test` en verde, en local y en el CI ya sin el filtro.
- Ningún import de las bibliotecas obsoletas en `lib/` ni en `test/`.
- Constitución y `AGENTS.md` actualizadas.
- Recorrido manual del autor sin diferencias visibles y con sus sesiones intactas.

## Dudas abiertas
- Ninguna.
