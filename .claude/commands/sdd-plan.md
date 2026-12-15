---
description: SDD · Genera el plan técnico de una spec aprobada
argument-hint: <NNN-nombre>
disable-model-invocation: true
---

Lee docs/constitution.md, AGENTS.md, MEMORY.md y specs/$0/spec.md, y el código relacionado. Usa la skill sdd.
NO escribas código.

Si la spec no está en "Estado: aprobada" o tiene dudas abiertas, para y avísame.

Genera specs/$0/plan.md con "Estado: borrador" y: qué parte de la spec ya existe en el código,
archivos que se crean o modifican y la responsabilidad de cada uno (capas ui → domain → data),
funciones puras de lógica y validaciones en lib/domain/ (con "hoy" como parámetro), algoritmo
en pseudocódigo, cómo se pinta en la interfaz (pantalla, Cubit y estado, ruta, navegación y DI),
cambios en tablas de drift con su schemaVersion y migración si los hay, decisiones técnicas
justificadas (con su alternativa descartada), la sección "Interfaces para los tests" (firmas
públicas exactas que usarán los tests de aceptación) y estrategia de verificación.

Todo debe respetar la constitución y cubrir todos los RF y los requisitos comunes. Marca qué RF
cubre cada parte.

Revisa tú mismo el plan contra la spec (todos los RF y casos de aceptación cubiertos) y la
constitución. Si incluye una excepción de la skill sdd (dependencia nueva, cambio de tablas de
drift, cambio de arquitectura o de la constitución), ponlo en "Estado: pendiente-autor",
explícame la excepción y espera. Si no, ponlo en "Estado: listo" y dame un resumen de 3-5
líneas, sin esperar aprobación.
