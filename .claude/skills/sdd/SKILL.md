---
name: sdd
description: Úsala siempre que trabajes con Spec-Driven Development en este proyecto (docs/constitution.md o cualquier archivo dentro de specs/ o test/acceptance/) - redactar, revisar o cambiar specs, planes y tareas, escribir tests de aceptación, o implementar y validar tareas de una spec.
---

# Spec-Driven Development (SDD)

## Flujo
Constitución → Spec → Clarificación → Plan → Tareas → Tests de aceptación → Implementación → Validación → Cambio.
- **El autor solo aprueba la spec** (incluida su lista de casos de aceptación). Sin spec aprobada no empieza nada más.
- Con la spec aprobada, plan, tareas, tests e implementación siguen **sin esperar aprobación**, salvo las **excepciones** (abajo). Al final el autor revisa el informe de validación y prueba a mano.
- La spec manda: si algo no está en la spec, no se implementa. Si falta una decisión que la spec no resuelve, para y pregunta.
- Un cambio de requisitos se hace primero en la spec, luego en el plan, las tareas y los tests, y por último en el código.
- Cada spec vive en su carpeta: `specs/NNN-nombre/` con `spec.md`, `plan.md` y `tasks.md`. Sus tests de aceptación, en `test/acceptance/NNN-nombre/`.
- `docs/ESPECIFICACION.md` es la visión global del producto (decisiones, modelo de datos, glosario, alcance y **requisitos comunes**, que aplican a todas las specs). Los requisitos de cada funcionalidad viven solo en su spec: no los dupliques.
- Antes de planificar, revisa qué parte de la spec ya existe en el código: el plan parte de ahí, no lo rehace.
- Al terminar cada fase, actualiza `MEMORY.md`.

## Excepciones: siempre paran y preguntan al autor
Aunque la spec esté aprobada, para y pregunta antes de:
- añadir una **dependencia** nueva;
- cambiar **tablas de drift** o el `schemaVersion` (están en juego los datos reales del móvil);
- cambiar la **arquitectura** o la **constitución**;
- cambiar un **test de aceptación** ya escrito;
- **desviarte del plan** o tomar una decisión que ni la spec ni el plan resuelven.

## Roles
| Rol | Quién | Qué hace |
| --- | --- | --- |
| **PM** | Agente de sesión `pm` (`claude --agent pm`, `.claude/agents/pm.md`) | Spec, plan, tareas; lanza los subagentes; integra y propone qué hacer con cada fallo. **No escribe en `lib/` ni `test/`**. Único que actualiza `MEMORY.md` y los estados |
| **QA** | Subagente `qa-aceptacion` (`.claude/agents/`) | Escribe `test/acceptance/NNN-nombre/` desde `spec.md` y las "Interfaces para los tests" de `plan.md`. **No lee `lib/`** |
| **Dev** | Subagente `dev` (`.claude/agents/dev.md`, Sonnet) que lanza el PM, o un worker de Orca por tarea | Implementa una tarea, tests primero. **No toca `test/acceptance/`** ni puede lanzar a QA (no tiene la herramienta Agent); sus dudas vuelven al PM |
| **Validador** | Subagente `validador` (`.claude/agents/`) | Valida RF por RF contra la spec. **Solo lectura** |

- **Modelos** (para ahorrar cuota): PM, QA y validador con **Opus** (`model: opus`); los **Dev con Sonnet** (`model: sonnet` en `dev.md`; worker de Orca con `--model sonnet`).
- **`MEMORY.md` solo lo actualiza el PM** (al cerrar cada fase o spec). Así dos ramas en paralelo no chocan en ese archivo. Sin agente PM (sesión normal), lo actualiza esa sesión.
- **Escalado:** si un Dev con Sonnet falla dos veces la misma tarea, o el validador encuentra el mismo bug en dos rondas, el PM repite esa tarea con Opus (parámetro de modelo de la herramienta Agent, o `orca orchestration worker-start --retry-of <dispatchId> --model opus`). El validador siempre usa Opus.
- **QA trabaja para la spec, no para quien lo lanza:** solo acepta cuatro encargos (tests nuevos, tests retroactivos, revisar tests concretos que el validador clasificó como "test mal", o una **adaptación mecánica** de imports y nombres fijada en el plan tras una dependencia o un renombre aprobados por el autor) y rechaza cualquier otro, como "cambia este test para que espere X". Si un test molesta a quien implementa, el camino es el validador o `/sdd-change`, nunca pedírselo a QA.
- Los subagentes empiezan sin la conversación. Al lanzarlos (herramienta Agent), pasa **solo rutas** de archivos y la tarea: nunca resúmenes ni lo que "quiso decir" el autor, porque les contagiarías tus puntos ciegos.
- El hook `.claude/hooks/proteger_tests_aceptacion.py` impone los roles según el subagente (`agent_type`) o, en una sesión lanzada a mano, según `SDD_ROL` (`qa`, `validador` o `pm`): QA solo escribe archivos `.dart` en `test/acceptance/NNN-nombre/` con Write/Edit (nunca desde la terminal) y no lee `lib/`; el validador no escribe; el PM no escribe en `lib/` ni `test/`; el resto (Dev, sesión normal, worker de Orca) no toca `test/acceptance/`; y **solo el PM puede lanzar a `qa-aceptacion`**.
- **Workers de Orca:** no pueden arrancar como `dev`; la tarea les indica leer `.claude/agents/dev.md`. Trabajan en un worktree hijo, hacen commit en su rama y el PM integra (detalles en `pm.md`).

## Estados
`spec.md`, `plan.md` y `tasks.md` empiezan con una línea `Estado:`.
- **spec.md:** `borrador` → `aprobada` (**solo cuando el autor la apruebe explícitamente**; nunca por tu cuenta) → `implementada` (cuando el autor confirma la validación).
- **plan.md y tasks.md:** `borrador` → `listo` (los pones tú cuando los has revisado contra la spec y la constitución) o `pendiente-autor` (si contienen una excepción; pasan a `listo` cuando el autor la aprueba).
- Una fase solo empieza si la anterior lo permite: el plan exige la spec `aprobada`; las tareas, el plan `listo`; los tests y la implementación, las tareas `listo`.
- Si cambia la spec (`/sdd-change`), vuelve a `borrador`, y `plan.md` y `tasks.md` (si existen) también, hasta que se revisen.

## Plantilla de spec (spec.md)
```
# Spec NNN — <Nombre>
Estado: borrador | aprobada | implementada
## Resumen (máx. una página: qué cambia para el usuario, RF principales y lo que queda fuera)
## Contexto y objetivo
## Usuarios
## Historias de usuario
- HU-1. Como <rol>, quiero <acción> para <beneficio>.
## Definiciones (solo si hay términos que puedan interpretarse de varias formas)
## Requisitos funcionales
## Requisitos no funcionales
## Navegación (desde dónde se llega a esta funcionalidad y a dónde se puede ir)
## Casos límite
## Casos de aceptación
- CA-1 (RF-x): Dado <situación>, cuando <acción>, entonces <resultado observable>.
## Fuera de alcance
## Criterios de finalización
## Dudas abiertas
- [NECESITA ACLARACIÓN] <duda>
```
La spec describe el QUÉ y el POR QUÉ. Nada de stack, arquitectura ni nombres de archivos. Cada spec define su propia navegación. Los **casos de aceptación** son la lista de lo que QA va a probar: cada RF tiene al menos uno, y los casos límite importantes también. El autor los aprueba junto con la spec.

## Requisitos en EARS (en español)
- RF-x: CUANDO <evento>, EL SISTEMA <respuesta>.
- RF-x: SI <condición no deseada>, ENTONCES EL SISTEMA <respuesta>.
- RF-x: MIENTRAS <estado>, EL SISTEMA <respuesta>.
- RF-x: EL SISTEMA <comportamiento permanente>.

Cada RF debe ser verificable: nada de "rápido", "intenso" o "bonito" sin un criterio medible.

## Plan (plan.md)
`Estado: borrador` · Archivos y responsabilidades (respetando las capas de `AGENTS.md`: `ui` → `domain` → `data`) · Funciones puras en `lib/domain/` (con "hoy" como parámetro; también las validaciones) · Algoritmo en pseudocódigo · Interfaz (pantallas, Cubit y estado, ruta, navegación y registro en DI) · Cambios en tablas de drift: `schemaVersion` y migración que conserve los datos · Decisiones justificadas con su alternativa descartada · **Interfaces para los tests** · Estrategia de verificación. Indica qué RF cubre cada parte.

**Adaptación mecánica de los tests de aceptación** (solo si una dependencia o un renombre aprobados por el autor obligan a cambiar imports o nombres en `test/acceptance/`): la lista exacta de sustituciones y las carpetas afectadas. La aplica QA (encargo 4), nunca el Dev; el validador comprueba que el diff de `test/acceptance/` no cambia nada más.

**Interfaces para los tests:** las firmas públicas exactas que usarán los tests de aceptación (funciones de dominio con sus parámetros y tipos, constructores de modelos, métodos de repositorio, estados de Cubit, y los textos o `Key` de los widgets que el test busca). Es lo único del código que QA conoce: si falta algo, QA no puede escribir el test.

## Tareas (tasks.md)
```
Estado: borrador

- [ ] **Tn. <Descripción>.** RF-x, RF-y
  - Tests: <tests unitarios o de widget de la tarea, en test/ replicando lib/>.
  - Hecho cuando: <comprobación verificable; si la tarea completa un RF, sus casos de aceptación en verde>.
```
Máximo 20-30 min por tarea, en orden de dependencia. Si salen más de 10, propón dividir la spec.

## Tests de aceptación (`/sdd-tests`, subagente `qa-aceptacion`)
- Un archivo por área en `test/acceptance/NNN-nombre/`, terminado en `_test.dart`. Cada test lleva el id del caso en el nombre (`'CA-3 (RF-5): ...'`).
- A partir de los casos de aceptación de la spec y de las "Interfaces para los tests" del plan. Sin leer la implementación.
- **Tests nuevos:** deben fallar antes de implementar (en rojo).
- **Tests retroactivos** (spec ya `implementada`): se ejecutan y se informa de cuáles fallan, sin "arreglarlos" para que pasen.
  - Los planes antiguos (001–006) no tienen "Interfaces para los tests" ni casos de aceptación. Antes de lanzar a QA, **otra sesión** (no la de QA) añade al `plan.md` esa sección con las firmas públicas que ya existen en el código (solo firmas, sin cuerpos ni lógica) y a `spec.md` los casos de aceptación derivados de sus RF y casos límite. Esos casos los revisa el autor, porque son nuevos.
- Reglas de `.claude/rules/testing-standards.md`: reloj fijado, drift en memoria, fakes a mano, sin dependencias nuevas.

## Implementación
Una sola tarea cada vez, **tests primero**: tests unitarios o de widget de la tarea (en rojo) → código → si cambian tablas de drift (excepción: pregunta antes), subir `schemaVersion`, escribir la migración y `dart run build_runner build` → `dart format .` → `flutter analyze` sin errores ni avisos → `flutter test` (los de la tarea y los de aceptación de los RF que completa, en verde) → marcar la tarea y parar.
Nunca modifiques `test/acceptance/`. Si un test de aceptación te parece incorrecto, para y dilo.

## Validación (`/sdd-validate`, subagente `validador`)
La hace el subagente `validador`, nunca la sesión que implementó. Cada RF se verifica:
- con `flutter test` (todos en verde) y revisando que cada caso de aceptación tiene su test;
- revisando el código contra el RF y sus casos límite;
- **interfaz**: con un recorrido manual en un emulador, simulador o dispositivo Android o iOS (`flutter run`). Indica los pasos exactos para que el autor los ejecute y confirme el resultado.

Además:
- Revisa los cambios en `test/acceptance/` desde que QA los escribió (`git log`/`git diff` de esa carpeta): señala tests borrados, saltados (`skip`), debilitados o con un fake que sustituye justo el código que se prueba.
- Clasifica cada test que falla: **(1) bug** en la implementación, **(2) test mal** (QA entendió mal la spec) o **(3) spec ambigua** (propón la aclaración con `/sdd-change`).
- Máximo 3 rondas de corrección (el PM decide: bug → Dev, test mal → QA, spec ambigua → `/sdd-change`); si no se cierra, para y pregunta.
- El validador termina con un informe para el autor: veredicto por RF, fallos clasificados y los recorridos manuales que debe hacer.
