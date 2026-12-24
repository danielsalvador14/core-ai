# core-ai

Reglas de IA compartidas por mis repositorios y receta para crear nuevos. Cada proyecto lo
incluye como submódulo en `.core-ai/` y su `CLAUDE.md` importa las reglas.

```
reglas/
  base.md                  branches, merge requests, autoría, idioma (todos los repos)
  react-vite.md            stack, TypeScript, saneado e imprenta (apps React + Vite)
plantilla/                 proyecto inicial: configuración, app mínima y publicación
scripts/
  nuevo-repo.sh            crea un repositorio completo desde la plantilla
  propagar.sh              lleva las reglas nuevas a todos los repositorios
  configurar-github.sh     solo squash, main protegido, tema core-ai
.claude/skills/nuevo-repo/ receta guiada para Claude Code
```

Requisitos: `git` con SSH a GitHub, `gh` con sesión iniciada y Node.js.

## Cambiar una regla

1. Edita `reglas/` en un branch de este repositorio e integra el merge request.
2. Ejecuta `scripts/propagar.sh`: abre un merge request en cada repositorio con el tema
   `core-ai`. Con `--integrar`, además los integra.
3. Actualiza tus copias locales con `git pull`.

Un submódulo apunta a un commit fijo: **sin el paso 2 los demás repositorios siguen con las
reglas anteriores**.

## Crear un repositorio

Abre Claude Code aquí y pídelo (`/nuevo-repo`), o directamente:

```bash
scripts/nuevo-repo.sh mi-app "Mi app" "Qué hace en una frase"
```

## Agregar las reglas a un repositorio existente

```bash
git submodule add -b main https://github.com/danielsalvador14/core-ai.git .core-ai
git config submodule.recurse true
```

Importa las reglas en su `CLAUDE.md` como en `plantilla/CLAUDE.plantilla.md`, excluye
`.core-ai` de Tailwind (`@source not`, ver `plantilla/src/index.css`) y, tras integrar,
ejecuta `scripts/configurar-github.sh <repo>`.

## Clonar un proyecto que usa core-ai

```bash
git clone --recurse-submodules <url>
git submodule update --init   # si ya lo clonaste sin submódulos
```
