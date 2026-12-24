# Funciones compartidas por los scripts de core-ai. Se carga con `source`.
CORE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SUBMODULO=".core-ai"
TEMA="core-ai" # tema (topic) de GitHub que marca los repos que usan estas reglas

error() { echo "Error: $*" >&2; exit 1; }

requerir_gh() {
  command -v gh >/dev/null || error "falta gh (GitHub CLI)"
  USUARIO="$(gh api user --jq .login)" || error "inicia sesión con: gh auth login"
  CORREO="$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
  NOMBRE_GIT="$(git -C "$CORE_DIR" config user.name)" || error "configura user.name en core-ai"
}

# Firma con el correo noreply de GitHub, solo en el repo indicado.
configurar_identidad() {
  git -C "$1" config user.name "$NOMBRE_GIT"
  git -C "$1" config user.email "$CORREO"
}
