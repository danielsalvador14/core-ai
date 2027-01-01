#!/usr/bin/env bash
# Crea un proyecto nuevo que cumple las reglas: plantilla, submódulo, commit inicial,
# repositorio remoto y protección de main. Los públicos van en GitHub, con Pages; los
# privados, en el espacio personal de gitlab.com y sin publicar la app.
# Uso: scripts/nuevo-repo.sh <nombre> "<Título>" "<Descripción sin punto final>" [--solo-local | --privado]
#   --solo-local   lo crea y compila, sin subir nada
#   --privado      lo sube a gitlab.com como proyecto privado; la app solo corre en local
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"

[ $# -ge 3 ] && [ $# -le 4 ] || error "uso: $0 <nombre> \"<Título>\" \"<Descripción>\" [--solo-local | --privado]"
NOMBRE="$1"; TITULO="$2"; DESCRIPCION="$3"; MODO="${4:-}"
[[ "$NOMBRE" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || error "el nombre va en minúsculas, números y guiones"
# Estos textos acaban dentro de HTML, JSON y TypeScript.
[[ "$TITULO$DESCRIPCION" != *[\"\'\<\>\&\\\`]* ]] || error "el título y la descripción no admiten comillas ni < > & \\ \`"
[[ "$MODO" =~ ^(--solo-local|--privado)?$ ]] || error "opción desconocida: $MODO"
requerir_gh
[ "$MODO" != --privado ] || requerir_glab

DESTINO="${DESTINO:-$(dirname "$CORE_DIR")/$NOMBRE}"
[ ! -e "$DESTINO" ] || error "ya existe $DESTINO"
if [ -z "$MODO" ] && gh api "repos/$USUARIO/$NOMBRE" --silent 2>/dev/null; then error "ya existe $USUARIO/$NOMBRE en GitHub"; fi
if [ "$MODO" = --privado ] && gitlab "projects/$USUARIO_GITLAB%2F$NOMBRE" >/dev/null 2>&1; then error "ya existe $USUARIO_GITLAB/$NOMBRE en $GITLAB"; fi

mkdir -p "$DESTINO"
git -C "$CORE_DIR" archive HEAD:plantilla | tar -x -C "$DESTINO"
cd "$DESTINO"
mv CLAUDE.plantilla.md CLAUDE.md
if [ "$MODO" = --privado ]; then
  rm -r .github # sin Pages no hay nada que publicar
  sed -i -e '/^\[Abrir la aplicación\]/c\El repositorio es privado: la app no se publica y solo corre en local.' \
    -e '/se publica solo en GitHub Pages/,+1d' \
    -e "s#https://github.com/__USUARIO__/__NOMBRE__#https://$GITLAB/$USUARIO_GITLAB/__NOMBRE__#" README.md
fi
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
[ "$MODO" != --solo-local ] || { echo "✔ Creado solo en local: $DESTINO"; exit 0; }

if [ "$MODO" = --privado ]; then
  gitlab -X POST projects -f name="$NOMBRE" -f path="$NOMBRE" -f description="$DESCRIPCION" -f visibility=private >/dev/null
  git remote add origin "https://$GITLAB/$USUARIO_GITLAB/$NOMBRE.git"
  configurar_credencial_gitlab .
  git push -q -u origin main
  "$CORE_DIR/scripts/configurar-gitlab.sh" "$NOMBRE"
  echo "✔ Código (privado): https://$GITLAB/$USUARIO_GITLAB/$NOMBRE"
  exit 0
fi

gh repo create "$USUARIO/$NOMBRE" --public --description "$DESCRIPCION"
git remote add origin "git@github.com:$USUARIO/$NOMBRE.git"
git push -q -u origin main
gh api -X POST "repos/$USUARIO/$NOMBRE/pages" -f build_type=workflow --silent
"$CORE_DIR/scripts/configurar-github.sh" "$NOMBRE"
echo "✔ Código: https://github.com/$USUARIO/$NOMBRE"
echo "✔ App (en un par de minutos): https://$USUARIO.github.io/$NOMBRE/"
