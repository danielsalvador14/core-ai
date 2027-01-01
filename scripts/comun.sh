# Funciones compartidas por los scripts de core-ai. Se carga con `source`.
CORE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SUBMODULO=".core-ai"
TEMA="core-ai" # tema (topic) que marca los repos que usan estas reglas
GITLAB="gitlab.com" # servidor de los repos privados; explícito, por si glab usa otro por defecto

error() { echo "Error: $*" >&2; exit 1; }

requerir_gh() {
  command -v gh >/dev/null || error "falta gh (GitHub CLI)"
  USUARIO="$(gh api user --jq .login)" || error "inicia sesión con: gh auth login"
  CORREO="$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')"
  NOMBRE_GIT="$(git -C "$CORE_DIR" config user.name)" || error "configura user.name en core-ai"
}

gitlab() { glab api --hostname "$GITLAB" "$@"; }

requerir_glab() {
  command -v glab >/dev/null || error "falta glab (GitLab CLI)"
  USUARIO_GITLAB="$(gitlab user 2>/dev/null | node -pe 'JSON.parse(require("node:fs").readFileSync(0, "utf8")).username ?? ""' 2>/dev/null)" || USUARIO_GITLAB=""
  [ -n "$USUARIO_GITLAB" ] || error "inicia sesión con: glab auth login --hostname $GITLAB --git-protocol ssh --web"
}

# Git usa HTTPS con la sesión de glab, solo en el repo indicado: no depende de qué cuenta de
# GitLab tenga la llave SSH. El valor vacío descarta las credenciales globales.
configurar_credencial_gitlab() {
  git -C "$1" config --replace-all "credential.https://$GITLAB.helper" ''
  git -C "$1" config --add "credential.https://$GITLAB.helper" '!glab auth git-credential'
}

# Firma con el correo noreply de GitHub, solo en el repo indicado.
configurar_identidad() {
  git -C "$1" config user.name "$NOMBRE_GIT"
  git -C "$1" config user.email "$CORREO"
}
