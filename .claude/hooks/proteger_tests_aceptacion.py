#!/usr/bin/env python3
"""Hook PreToolUse de Claude Code: separa los roles del SDD (constitución, principio 7).

El rol sale del campo `agent_type` de la entrada del hook (nombre del subagente) o, en una sesión
lanzada a mano, de la variable de entorno SDD_ROL:

- QA (subagente `qa-aceptacion` o SDD_ROL=qa): solo escribe archivos .dart dentro de una carpeta de spec
  (test/acceptance/NNN-nombre/), solo con Write/Edit (no escribe desde la terminal) y no lee lib/.
- Validador (subagente `validador` o SDD_ROL=validador): no escribe nada.
- PM (agente de sesión `pm`, con claude --agent pm, o SDD_ROL=pm): no escribe en lib/ ni en test/.
- Dev (subagente `dev`) y cualquier otro (sesión normal, worker de Orca): no escribe en test/acceptance/.
- Solo el PM lanza al subagente `qa-aceptacion` (herramienta Agent/Task): así ni un Dev ni un worker
  de Orca pueden pedirle a QA que cambie un test.

Edit/Write/MultiEdit/NotebookEdit y Read/Grep/Glob se comprueban por ruta. En Bash la comprobación
es aproximada (patrones de escritura o lectura); la revisión del validador cubre el resto.
Exit code 2 = bloquear; el mensaje de stderr le llega a Claude.
"""
import json
import os
import re
import sys

ACEPTACION = 'test/acceptance'
CODIGO = 'lib'
ROLES_QA = {'qa-aceptacion', 'qa'}
ROLES_VALIDADOR = {'validador'}
ROLES_PM = {'pm'}

ESCRITURA = ('Edit', 'Write', 'MultiEdit', 'NotebookEdit')
LANZAR_AGENTE = ('Agent', 'Task')
LECTURA = ('Read', 'Grep', 'Glob')
ESCRITURA_BASH = re.compile(
    r'(>|\btee\b|\brm\b|\bmv\b|\bcp\b|\btouch\b|\bmkdir\b|\bsed\s+-i|\bperl\s+-[a-z]*i|'
    r'\bgit\s+(add|commit|checkout|switch|restore|rm|mv|apply|stash|reset|merge|rebase|push|pull)\b|'
    r'\bdart\s+(format|fix)\b|\bbuild_runner\b|\bpub\s+(get|add|upgrade|remove)\b|\bpython3?\b)'
)
LECTURA_CODIGO_BASH = re.compile(r'(^|[\s"\'=/])lib/')
COMANDO_FLUTTER = re.compile(r'^\s*flutter\s+(test|analyze)\b')
FORMATO_ACEPTACION = re.compile(r'^\s*dart\s+format\s+((\./)?test/acceptance/\d{3}-[a-z0-9-]+/?\S*\s*)+$')
CARPETA_SPEC = re.compile(r'^test/acceptance/\d{3}-[a-z0-9-]+/.+\.dart$')
REDIRECCION_INOFENSIVA = re.compile(r'\d?>&\d|\d?>\s*/dev/null')
# Comandos que escriben con una ruta de test/acceptance/ como destino (no basta con mencionarla).
ESCRIBE_EN_ACEPTACION = re.compile(
    r'(>>?\s*["\']?(\./)?test/acceptance\b'
    r'|\b(rm|mv|cp|touch|tee|mkdir|rmdir|truncate|ln)\b[^|;&]*\btest/acceptance\b'
    r'|\bsed\s+-i[^|;&]*\btest/acceptance\b'
    r'|\bperl\s+-[a-z]*i[^|;&]*\btest/acceptance\b'
    r'|\bgit\s+(checkout|restore|rm|mv|reset|clean)\b[^|;&]*\btest/acceptance\b)'
)
DART_FIX = re.compile(r'\bdart\s+fix\b([^|;&]*)')


def dart_fix_sin_ruta_segura(comando: str) -> bool:
    """`dart fix --apply` sin rutas (todo el proyecto) o con una ruta que incluye test/acceptance/."""
    for m in DART_FIX.finditer(comando):
        argumentos = m.group(1).split()
        if '--apply' not in argumentos:
            continue
        rutas = [a.strip('"\'') for a in argumentos if not a.startswith('-')]
        if not rutas:
            return True
        for r in rutas:
            r = r.rstrip('/')
            if r in ('', '.', './', 'test', './test') or r.lstrip('./').startswith(ACEPTACION):
                return True
    return False


ESCRIBE_EN_CODIGO = re.compile(
    r'(>>?\s*["\']?(\./)?(lib|test)/'
    r'|\b(rm|mv|cp|touch|tee|mkdir|rmdir|truncate|ln)\b[^|;&]*\b(lib|test)/'
    r'|\bsed\s+-i[^|;&]*\b(lib|test)/'
    r'|\bgit\s+(checkout|restore|rm|mv|reset|clean)\b[^|;&]*\b(lib|test)/)'
)


def relativa(ruta: str, raiz: str) -> str:
    absoluta = os.path.normpath(os.path.join(raiz, ruta))
    return os.path.relpath(absoluta, raiz).replace(os.sep, '/')


def dentro(ruta: str, raiz: str, carpeta: str) -> bool:
    if not ruta:
        return False
    rel = relativa(ruta, raiz)
    return rel == carpeta or rel.startswith(carpeta + '/')


def escribe(comando: str) -> bool:
    """Patrón de escritura, sin contar redirecciones como 2>&1 o >/dev/null."""
    return bool(ESCRITURA_BASH.search(REDIRECCION_INOFENSIVA.sub(' ', comando)))


def bloquear(mensaje: str) -> None:
    print(mensaje, file=sys.stderr)
    sys.exit(2)


def rol_actual(datos: dict) -> str:
    agente = (datos.get('agent_type') or '').strip().lower()
    entorno = os.environ.get('SDD_ROL', '').strip().lower()
    nombre = agente or entorno
    if nombre in ROLES_QA:
        return 'qa'
    if nombre in ROLES_VALIDADOR:
        return 'validador'
    if nombre in ROLES_PM:
        return 'pm'
    return 'otro'


def rutas_de_lectura(herramienta: str, entrada: dict) -> list:
    if herramienta == 'Read':
        return [entrada.get('file_path', '')]
    rutas = [entrada.get('path', '')]
    if herramienta == 'Glob':
        rutas.append(entrada.get('pattern', ''))
    if herramienta == 'Grep':
        rutas.append(entrada.get('glob', ''))
    return [r for r in rutas if r]


def main() -> None:
    try:
        datos = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return
    herramienta = datos.get('tool_name', '')
    entrada = datos.get('tool_input') or {}
    raiz = os.environ.get('CLAUDE_PROJECT_DIR') or datos.get('cwd') or os.getcwd()
    rol = rol_actual(datos)

    if herramienta in LANZAR_AGENTE:
        tipo = (entrada.get('subagent_type') or '').strip().lower()
        if tipo in ROLES_QA and rol != 'pm':
            bloquear(
                'Bloqueado: solo el PM (claude --agent pm) lanza al subagente qa-aceptacion. '
                'Si un test de aceptación te parece incorrecto, devuélvelo como pregunta al PM.'
            )
        return

    if herramienta in ESCRITURA:
        ruta = entrada.get('file_path') or entrada.get('notebook_path') or ''
        en_aceptacion = dentro(ruta, raiz, ACEPTACION)
        if rol == 'validador':
            bloquear('Bloqueado: el validador no modifica archivos. Informa de lo que encuentres.')
        if rol == 'qa' and not CARPETA_SPEC.match(relativa(ruta, raiz) if ruta else ''):
            bloquear(
                'Bloqueado: QA solo escribe archivos .dart dentro de la carpeta de una spec '
                '(test/acceptance/NNN-nombre/). No modifiques lib/, specs/, el README ni otros archivos.'
            )
        if rol == 'pm' and (dentro(ruta, raiz, CODIGO) or dentro(ruta, raiz, 'test')):
            bloquear(
                'Bloqueado: el PM no escribe código ni tests (lib/, test/). Lanza el subagente dev '
                'para el código o qa-aceptacion para los tests de aceptación.'
            )
        if rol == 'otro' and en_aceptacion:
            bloquear(
                'Bloqueado: test/acceptance/ solo lo escribe el rol QA (constitución, principio 7). '
                'Si un test de aceptación te parece incorrecto, para y explícaselo al autor.'
            )

    elif herramienta in LECTURA and rol == 'qa':
        for ruta in rutas_de_lectura(herramienta, entrada):
            if dentro(ruta, raiz, CODIGO) or ruta.lstrip('./').startswith(CODIGO + '/'):
                bloquear(
                    'Bloqueado: QA no lee la implementación (lib/). Usa la sección "Interfaces para los tests" '
                    'de plan.md; si falta una firma, dilo en tu informe.'
                )
        if herramienta == 'Grep' and not entrada.get('path'):
            bloquear('Bloqueado: QA debe indicar la carpeta en Grep (specs/, docs/ o test/acceptance/), nunca buscar en todo el proyecto.')

    elif herramienta == 'Bash':
        comando = entrada.get('command', '')
        if rol == 'validador' and escribe(comando):
            bloquear('Bloqueado: el validador solo ejecuta flutter test, flutter analyze y comandos de lectura.')
        permitido_qa = COMANDO_FLUTTER.search(comando) or FORMATO_ACEPTACION.match(comando)
        if rol == 'qa' and not permitido_qa:
            if LECTURA_CODIGO_BASH.search(comando):
                bloquear('Bloqueado: QA no lee lib/ desde la terminal. Usa las interfaces del plan.')
            if escribe(comando):
                bloquear(
                    'Bloqueado: QA no escribe desde la terminal. Crea y edita los tests con Write/Edit; '
                    'en la terminal solo flutter test, flutter analyze y dart format test/acceptance/NNN-nombre/.'
                )
        if rol == 'pm' and ESCRIBE_EN_CODIGO.search(comando):
            bloquear('Bloqueado: el PM no escribe en lib/ ni en test/ desde la terminal. Lanza el subagente dev.')
        if rol in ('otro', 'pm') and dart_fix_sin_ruta_segura(comando):
            bloquear(
                'Bloqueado: "dart fix --apply" sin ruta (o con test/) también cambiaría test/acceptance/. '
                'Indica las carpetas: p. ej. "dart fix --apply lib test/domain test/data". '
                'Los cambios en test/acceptance/ los hace QA (adaptación mecánica, encargo 4).'
            )
        if rol in ('otro', 'pm') and ESCRIBE_EN_ACEPTACION.search(REDIRECCION_INOFENSIVA.sub(' ', comando)):
            bloquear(
                'Bloqueado: este comando parece modificar test/acceptance/, que solo toca el rol QA '
                '(constitución, principio 7). Para ejecutar los tests usa "flutter test".'
            )


if __name__ == '__main__':
    main()
