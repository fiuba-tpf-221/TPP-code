#!/usr/bin/env bash
set -euo pipefail
# Solo lectura. Mismas variables KC_ADMIN_TOKEN_FILE, KC_ADMIN_URL, KC_LOCAL_ONLY.
# No sustituye los 35 escenarios de aceptación sobre instancia real.
DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
exec bash "$DIR/03-configure-realm.sh" --verify
