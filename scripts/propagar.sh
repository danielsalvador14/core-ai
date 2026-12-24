#!/usr/bin/env bash
# Lleva la última versión de core-ai (main en GitHub) a todos los repos con el tema
# `core-ai`: abre en cada uno un merge request que actualiza el submódulo.
# Trabaja en clones temporales: no toca tus copias locales.
# Uso: scripts/propagar.sh [--integrar]
#   --integrar   además integra (squash) cada merge request
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"

INTEGRAR=no
case "${1:-}" in
  "") ;;
  --integrar) INTEGRAR=si ;;
  *) error "opción desconocida: $1" ;;
esac
requerir_gh

BRANCH="otro_actualizar-core-ai"
TITULO="Otro:Actualiza las reglas compartidas de core-ai"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

actualizar() {
  local repo="$1" dir="$TMP/$1" antes despues cuerpo url
  git clone -q "git@github.com:$USUARIO/$repo.git" "$dir"
  cd "$dir"
  [ -f .gitmodules ] && [ -n "$(git ls-files "$SUBMODULO")" ] || { echo "– $repo: no tiene $SUBMODULO, se omite"; return 0; }
  configurar_identidad .
  git switch -q -C "$BRANCH" origin/main
  git submodule --quiet update --init "$SUBMODULO"
  antes="$(git -C "$SUBMODULO" rev-parse HEAD)"
  git submodule --quiet update --remote "$SUBMODULO"
  despues="$(git -C "$SUBMODULO" rev-parse HEAD)"
  [ "$antes" != "$despues" ] || { echo "✔ $repo: ya está al día"; return 0; }

  cuerpo="Cambios incluidos:

$(git -C "$SUBMODULO" log --format='- %s' "$antes..$despues")"
  git commit -q -m "$TITULO" -- "$SUBMODULO"
  git push -q --force-with-lease -u origin "$BRANCH"
  url="$(gh pr list --head "$BRANCH" --state open --json url --jq '.[0].url // empty')"
  if [ -n "$url" ]; then gh pr edit "$url" --body "$cuerpo" >/dev/null
  else url="$(gh pr create --base main --head "$BRANCH" --title "$TITULO" --body "$cuerpo")"; fi
  if [ "$INTEGRAR" = si ]; then
    gh pr merge "$url" --squash
    echo "✔ $repo: integrado $url"
  else
    echo "✔ $repo: $url"
  fi
}

REPOS="$(gh api --paginate "user/repos?affiliation=owner&per_page=100" --jq ".[] | select(.archived | not) | select(.topics | index(\"$TEMA\")) | .name")"
[ -n "$REPOS" ] || error "ningún repositorio tiene el tema '$TEMA'"
FALLOS=0
for r in $REPOS; do
  # Subproceso aparte: el fallo de un repo no detiene a los demás y `set -e` sigue activo dentro.
  set +e; (set -e; actualizar "$r"); estado=$?; set -e
  [ $estado -eq 0 ] || { echo "✖ $r: falló" >&2; FALLOS=1; }
done
exit $FALLOS
