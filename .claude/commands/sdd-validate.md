---
description: SDD · Valida la spec con el subagente validador (RF por RF, tests de aceptación y recorrido en Android o iOS)
argument-hint: <NNN-nombre>
disable-model-invocation: true
---

Usa la skill sdd. No valides tú: valida el subagente `validador`, que no participó en la implementación.

1. Lanza el subagente `validador` con la herramienta Agent. En el prompt pasa **solo** la carpeta
   de la spec (`specs/$0/`). Nada de resúmenes ni de lo que se hizo.
2. Muéstrame su informe tal cual: veredicto, RF por RF, fallos clasificados (bug / test mal /
   spec ambigua), cambios sospechosos en test/acceptance/ y los recorridos manuales que debo hacer.
3. Para cada fallo, propón el siguiente paso: bug → corregir el código (sin tocar test/acceptance/);
   test mal → lanzar `qa-aceptacion` con el encargo "revisar los tests <nombres> de specs/$0/,
   clasificados como test mal por el validador" (solo eso: QA decide con la spec si los cambia);
   spec ambigua → `/sdd-change`. Máximo 3 rondas; si no se
   cierra, para y pregúntame. NO arregles nada sin que yo lo diga.
4. Cuando el veredicto sea CUMPLIDA (o PENDIENTE DE RECORRIDO MANUAL) y yo confirme mis pruebas
   manuales, cambia el estado de la spec a "implementada" y actualiza MEMORY.md.
