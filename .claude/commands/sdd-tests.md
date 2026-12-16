---
description: SDD · Tests de aceptación de una spec con el subagente QA, que no lee la implementación (uso - /sdd-tests 002-rachas)
argument-hint: <NNN-nombre>
disable-model-invocation: true
---

Usa la skill sdd. No escribas tú los tests: los escribe el subagente `qa-aceptacion`.
Solo el PM puede lanzarlo (`claude --agent pm`, o una sesión con `SDD_ROL=pm`): en otra sesión el hook lo bloquea.

1. Si specs/$0/spec.md no está "aprobada" ni "implementada", para y avísame.
2. Si la spec no tiene casos de aceptación o plan.md no tiene la sección "Interfaces para los
   tests" (pasa en las specs antiguas, 001–006), para y dímelo: hay que añadirlos antes
   (ver "Tests retroactivos" en la skill sdd).
3. Lanza el subagente `qa-aceptacion` con la herramienta Agent. En el prompt pasa **solo** la
   carpeta de la spec (`specs/$0/`) y si los tests son nuevos (spec "aprobada") o retroactivos
   (spec "implementada"). Nada de resúmenes ni explicaciones tuyas.
4. Muéstrame su informe tal cual y, debajo, tu propuesta para cada fallo o hueco que señale.
   No cambies los tests ni el código sin que yo lo diga.
