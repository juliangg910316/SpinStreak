#!/usr/bin/env python3
"""Hook PreToolUse de Claude Code: separa los roles del SDD (constitución, principio 7).

El rol sale del campo `agent_type` de la entrada del hook (nombre del subagente) o, en una sesión
lanzada a mano, de la variable de entorno SDD_ROL:

- QA (subagente `qa-aceptacion` o SDD_ROL=qa): solo escribe archivos .dart dentro de una carpeta de spec
  (test/acceptance/NNN-nombre/), solo con Write/Edit (no escribe desde la terminal) y no lee lib/.
- Validador (subagente `validador` o SDD_ROL=validador): no escribe nada.
- Cualquier otro (PM, Dev, sesión normal): no escribe en test/acceptance/.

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

ESCRITURA = ('Edit', 'Write', 'MultiEdit', 'NotebookEdit')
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
        if rol == 'otro' and ACEPTACION in comando and escribe(comando):
            bloquear(
                'Bloqueado: este comando parece modificar test/acceptance/, que solo toca el rol QA '
                '(constitución, principio 7). Para ejecutar los tests usa "flutter test".'
            )


if __name__ == '__main__':
    main()
