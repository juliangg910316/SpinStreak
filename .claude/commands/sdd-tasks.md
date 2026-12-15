---
description: SDD · Divide el plan en tareas pequeñas y verificables
argument-hint: <NNN-nombre>
disable-model-invocation: true
---

Si specs/$0/plan.md no está en "Estado: listo", para y avísame. No modifiques código.

A partir de specs/$0/spec.md y specs/$0/plan.md, genera specs/$0/tasks.md
con "Estado: borrador", siguiendo el formato de la skill sdd:
- Tareas pequeñas (máx. 20-30 min cada una), en orden de dependencia.
- Cada una con los RF que cubre, sus tests unitarios o de widget (tests primero) y una línea
  "Hecho cuando:" verificable.
- Checkboxes.
- Intenta que no sean más de 10: si salen más, propón dividir la spec.

Pon tasks.md en "Estado: listo" y muéstrame las tareas, sin esperar aprobación. Si al dividir
aparece una excepción de la skill sdd, ponlo en "Estado: pendiente-autor" y espera.
