#!/usr/bin/env bash
# Crea un proyecto nuevo que cumple las reglas: plantilla, submódulo, commit inicial,
# repositorio público en GitHub, Pages y protección de main.
# Uso: scripts/nuevo-repo.sh <nombre> "<Título>" "<Descripción sin punto final>" [--solo-local]
#   --solo-local   lo crea y compila, sin publicar nada en GitHub
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"

[ $# -ge 3 ] && [ $# -le 4 ] || error "uso: $0 <nombre> \"<Título>\" \"<Descripción>\" [--solo-local]"
NOMBRE="$1"; TITULO="$2"; DESCRIPCION="$3"; MODO="${4:-}"
[[ "$NOMBRE" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || error "el nombre va en minúsculas, números y guiones"
# Estos textos acaban dentro de HTML, JSON y TypeScript.
[[ "$TITULO$DESCRIPCION" != *[\"\'\<\>\&\\\`]* ]] || error "el título y la descripción no admiten comillas ni < > & \\ \`"
[ -z "$MODO" ] || [ "$MODO" = --solo-local ] || error "opción desconocida: $MODO"
requerir_gh

DESTINO="${DESTINO:-$(dirname "$CORE_DIR")/$NOMBRE}"
[ ! -e "$DESTINO" ] || error "ya existe $DESTINO"
if [ -z "$MODO" ] && gh api "repos/$USUARIO/$NOMBRE" --silent 2>/dev/null; then error "ya existe $USUARIO/$NOMBRE en GitHub"; fi

mkdir -p "$DESTINO"
git -C "$CORE_DIR" archive HEAD:plantilla | tar -x -C "$DESTINO"
cd "$DESTINO"
mv CLAUDE.plantilla.md CLAUDE.md
export NOMBRE TITULO DESCRIPCION USUARIO
grep -rlE '__(NOMBRE|TITULO|DESCRIPCION|USUARIO)__' . | while IFS= read -r archivo; do
  node -e '
    const fs = require("node:fs");
    const texto = fs.readFileSync(process.argv[1], "utf8");
    fs.writeFileSync(process.argv[1], texto.replace(/__(NOMBRE|TITULO|DESCRIPCION|USUARIO)__/g, (_, k) => process.env[k]));
  ' "$archivo"
done

git init -q -b main
configurar_identidad .
git config submodule.recurse true # git pull y git switch actualizan también las reglas
git submodule --quiet add -b main "https://github.com/$USUARIO/core-ai.git" "$SUBMODULO"
npm install --no-fund --no-audit
npm run build
git add -A
git commit -q -m "Otro:Crea el proyecto desde la plantilla de core-ai"
[ -z "$MODO" ] || { echo "✔ Creado solo en local: $DESTINO"; exit 0; }

gh repo create "$USUARIO/$NOMBRE" --public --description "$DESCRIPCION"
git remote add origin "git@github.com:$USUARIO/$NOMBRE.git"
git push -q -u origin main
gh api -X POST "repos/$USUARIO/$NOMBRE/pages" -f build_type=workflow --silent
"$CORE_DIR/scripts/configurar-github.sh" "$NOMBRE"
echo "✔ Código: https://github.com/$USUARIO/$NOMBRE"
echo "✔ App (en un par de minutos): https://$USUARIO.github.io/$NOMBRE/"
