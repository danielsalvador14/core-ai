#!/usr/bin/env bash
# Aplica a un proyecto privado de gitlab.com la configuración que exigen las reglas.
# Se puede repetir sin efectos secundarios.
# Uso: scripts/configurar-gitlab.sh <nombre-del-proyecto>
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"

[ $# -eq 1 ] || error "uso: $0 <nombre-del-proyecto>"
requerir_glab
RUTA="projects/$USUARIO_GITLAB%2F$1"

# Privado, squash obligatorio con fast-forward, título del merge request como mensaje y
# borrado del branch al integrar.
gitlab -X PUT "$RUTA" -f visibility=private -f merge_method=ff -f squash_option=always \
  -F remove_source_branch_after_merge=true -f squash_commit_template='%{title}' -F "topics=[\"$TEMA\"]" >/dev/null

# main: solo por merge request. GitLab lo protege al crearlo, pero deja hacer push directo;
# se vuelve a crear la regla sin ese permiso (0 = nadie, 40 = responsables del proyecto).
if gitlab "$RUTA/protected_branches/main" >/dev/null 2>&1; then gitlab -X DELETE "$RUTA/protected_branches/main" >/dev/null; fi
gitlab -X POST "$RUTA/protected_branches" -f name=main \
  -F push_access_level=0 -F merge_access_level=40 -F allow_force_push=false >/dev/null
echo "✔ $USUARIO_GITLAB/$1 configurado en $GITLAB"
