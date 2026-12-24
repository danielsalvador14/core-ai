#!/usr/bin/env bash
# Aplica a un repositorio de GitHub la configuración que exigen las reglas.
# Se puede repetir sin efectos secundarios.
# Uso: scripts/configurar-github.sh <nombre-del-repo>
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"

[ $# -eq 1 ] || error "uso: $0 <nombre-del-repo>"
requerir_gh
REPO="$USUARIO/$1"
REGLA="main protegido"

# Solo squash, con el título del merge request como mensaje, y borrado del branch al integrar.
gh api -X PATCH "repos/$REPO" --silent \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -F delete_branch_on_merge=true \
  -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=COMMIT_MESSAGES

# main: solo por merge request (sin aprobaciones, para poder trabajar en solitario).
ID="$(gh api "repos/$REPO/rulesets" --jq ".[] | select(.name == \"$REGLA\") | .id")"
if [ -n "$ID" ]; then METODO=PUT; RUTA="repos/$REPO/rulesets/$ID"; else METODO=POST; RUTA="repos/$REPO/rulesets"; fi
gh api -X "$METODO" "$RUTA" --silent --input - <<JSON
{
  "name": "$REGLA",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "required_linear_history" },
    { "type": "pull_request", "parameters": {
      "required_approving_review_count": 0,
      "dismiss_stale_reviews_on_push": false,
      "require_code_owner_review": false,
      "require_last_push_approval": false,
      "required_review_thread_resolution": false,
      "allowed_merge_methods": ["squash"]
    } }
  ]
}
JSON

# El tema marca los repos que propagar.sh debe actualizar. core-ai no se incluye a sí mismo.
[ "$1" = core-ai ] || gh repo edit "$REPO" --add-topic "$TEMA" >/dev/null
echo "✔ $REPO configurado"
