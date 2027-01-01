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
  configurar-github.sh     solo squash, main protegido, tema core-ai (repos públicos)
  configurar-gitlab.sh     lo mismo para los privados, en gitlab.com
.claude/skills/nuevo-repo/ receta guiada para Claude Code
```

Requisitos: `git` con SSH a GitHub, `gh` con sesión iniciada y Node.js. Para repos privados,
además `glab` con sesión en gitlab.com.

## Cambiar una regla

1. Edita `reglas/` en un branch de este repositorio e integra el merge request.
2. Ejecuta `scripts/propagar.sh`: abre un merge request en cada repositorio con el tema
   `core-ai`. Con `--integrar`, además los integra.
3. Actualiza tus copias locales con `git pull`.

Un submódulo apunta a un commit fijo: **sin el paso 2 los demás repositorios siguen con las
reglas anteriores**.

`propagar.sh` solo alcanza los repos de GitHub. Los privados se actualizan a mano: ver
[Repositorios privados](#repositorios-privados-gitlab).

## Crear un repositorio

Abre Claude Code aquí y pídelo (`/nuevo-repo`), o directamente:

```bash
scripts/nuevo-repo.sh mi-app "Mi app" "Qué hace en una frase"
```

## Repositorios privados (GitLab)

| Repositorio | Dónde vive | Publicación | `main` protegido |
|-------------|------------|-------------|------------------|
| Público     | GitHub     | GitHub Pages | Sí |
| Privado     | gitlab.com, espacio personal | Ninguna: corre en local | Sí |

Los privados van en GitLab porque el plan gratuito de GitHub no permite proteger `main` en un
repositorio privado. Usa uno privado si el contenido no se puede publicar: textos con derechos
reservados, datos personales, etc.

**Preparación, una sola vez.** Entra en el navegador con la cuenta **personal** de gitlab.com y:

```bash
glab auth login --hostname gitlab.com --git-protocol ssh --web
glab auth status --hostname gitlab.com   # comprueba que la cuenta sea la correcta
```

`glab` admite varios servidores: una sesión en el GitLab del trabajo no se modifica. Los scripts
siempre indican `gitlab.com`, aunque el predeterminado sea otro.

**Crear uno:**

```bash
scripts/nuevo-repo.sh mi-app "Mi app" "Qué hace en una frase" --privado
```

Crea el proyecto desde la plantilla, lo sube como privado, deja solo squash con fast-forward y
protege `main`. Git se conecta por HTTPS con la sesión de `glab`, configurada solo en ese
repositorio, así que no importa a qué cuenta pertenezca la llave SSH.

**Trabajar en él.** Las reglas son las mismas. Desde la carpeta del proyecto:

```bash
git push -u origin <branch>
glab mr create --title "Feature:Agrega algo" --description "Qué cambia" --target-branch main
glab mr merge <número> --squash --remove-source-branch
```

**Traer las reglas nuevas de `core-ai`**, en un branch `otro_actualizar-core-ai`:

```bash
git submodule update --remote .core-ai
git commit -m "Actualiza las reglas compartidas" -- .core-ai
```

**Clonar en otro equipo**, con la sesión de `glab` ya iniciada:

```bash
git -c credential.https://gitlab.com.helper='!glab auth git-credential' \
  clone --recurse-submodules https://gitlab.com/<usuario>/<nombre>.git
cd <nombre>
git config credential.https://gitlab.com.helper '!glab auth git-credential'
```

## Agregar las reglas a un repositorio existente

```bash
git submodule add -b main https://github.com/danielsalvador14/core-ai.git .core-ai
git config submodule.recurse true
```

Importa las reglas en su `CLAUDE.md` como en `plantilla/CLAUDE.plantilla.md`, excluye
`.core-ai` de Tailwind (`@source not`, ver `plantilla/src/index.css`) y, tras integrar,
ejecuta `scripts/configurar-github.sh <repo>` o, si es privado, `scripts/configurar-gitlab.sh <repo>`.

## Clonar un proyecto que usa core-ai

```bash
git clone --recurse-submodules <url>
git submodule update --init   # si ya lo clonaste sin submódulos
```
