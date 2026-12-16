---
description: SDD · Implementa UNA tarea de una spec (uso - /sdd-implement 001-registro-sesiones T3)
argument-hint: <NNN-nombre> <Tn>
disable-model-invocation: true
---

Si specs/$0/spec.md no está "aprobada" o specs/$0/tasks.md no está en "Estado: listo", para y avísame.

Si esta sesión es el PM (`claude --agent pm`), no implementes: lanza el subagente `dev` con la
herramienta Agent pasándole solo `specs/$0/` y la tarea `$1`, y muéstrame su informe. Lo que sigue
es para una sesión normal que implementa ella misma.

Implementa SOLO la tarea $1 de specs/$0/tasks.md, siguiendo specs/$0/plan.md,
docs/constitution.md, AGENTS.md y la skill sdd.

1. Tests primero: escribe los tests unitarios o de widget de la tarea en test/ (replicando lib/)
   y comprueba que fallan.
2. Escribe el código de la tarea. Si necesitas desviarte del plan, para y pregúntame.
3. Si cambian tablas de drift: sube schemaVersion, escribe la migración que conserve los datos
   y ejecuta `dart run build_runner build`.
4. Ejecuta `dart format .`, `flutter analyze` y `flutter test`, y muéstrame el resultado: sin
   errores ni avisos, los tests de la tarea en verde y los de aceptación de los RF que completa
   esta tarea también. Nunca modifiques test/acceptance/: si un test de aceptación te parece
   incorrecto, para y dímelo.
5. Marca $1 como hecha en tasks.md e indica qué RF cubre.
6. Actualiza MEMORY.md si hubo una decisión o un error a evitar.

Después PÁRATE. No empieces la siguiente tarea.
