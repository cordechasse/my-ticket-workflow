#!/bin/bash
# Created by Nicolas Bush on 02/12/2026.
#
# Pool des simulateurs dédiés aux tickets (FORMAT § « Nom court, onglet herdr et simulateur »).
# Un simulateur libéré à la clôture garde son système (certificat, ressources iOS téléchargées
# après le premier démarrage, ~3 Go) et perd l'app staging. Il devient alors un libre, nommé
# `<modèle> · Pool disponible` (`iPhone 16 · Pool disponible`), et le ticket suivant le reprend
# au lieu d'en créer un neuf. Device Hub affiche déjà la version d'iOS et le type « Simulator ».
#
# Usage :
#   simulator-pool.sh find <nom court>
#       « <udid> <état> » du simulateur de ce nom, rien s'il n'existe pas.
#   simulator-pool.sh acquire <nom court>
#       « <udid> reused|recycled|created » : le simulateur de ce nom, sinon un libre arrêté du
#       type `simulator.device_type` et du runtime du SDK d'Xcode, renommé, sinon un neuf avec le
#       certificat `simulator.root_cert`. Le skill demande l'accord de l'utilisateur avant.
#   simulator-pool.sh release <udid>
#       « released » : app `app.staging_bundle_id` désinstallée, simulateur arrêté et renommé en
#       libre. « deleted » : simulateur supprimé, car le pool a déjà `simulator.max_free` libres
#       (2 par défaut), ou le simulateur n'a pas le type ou le runtime du pool, ou la config n'a
#       pas l'app staging.
#       Supprime aussi chaque libre hors du type ou du runtime du pool.
# Erreur : une ligne sur stderr, code 1. Les avertissements vont aussi sur stderr, code 0.
# Un script plutôt que des commandes à la main : une session dans un worktree refuse `$(…)`, et
# la prise doit relire le nom après le renommage sans faute.

set -uo pipefail

# Fin du nom d'un simulateur du pool en attente d'un ticket, après son modèle.
readonly FREE_SUFFIX=" · Pool disponible"

# Arrête le script avec un message d'erreur.
fail() {
  echo "simulator-pool.sh : $1" >&2
  exit 1
}

# Lit une clé de la config du projet, vide si elle est absente.
config() {
  yq -r "$1 // \"\"" "$config_file"
}

# Liste JSON des simulateurs, telle que `simctl` la donne.
devices_json() {
  xcrun simctl list devices -j
}

# Runtime iOS du SDK de l'Xcode sélectionné (`26.5` donne `…SimRuntime.iOS-26-5`).
current_runtime() {
  local version
  version=$(xcrun --sdk iphonesimulator --show-sdk-version) || fail "SDK iphonesimulator introuvable"
  echo "com.apple.CoreSimulator.SimRuntime.iOS-${version//./-}"
}

# Nom d'un libre du pool : le modèle de `simulator.device_type` tel que `simctl` le nomme, puis
# le suffixe du pool.
pool_free_name() {
  local model
  model=$(xcrun simctl list devicetypes -j | jq -r --arg type "$device_type" \
    'first(.devicetypes[] | select(.identifier == $type) | .name) // empty')
  [ -n "$model" ] || fail "type $device_type inconnu de simctl"
  echo "${model}${FREE_SUFFIX}"
}

# « <udid> <état> » du premier simulateur disponible qui porte ce nom.
find_by_name() {
  devices_json | jq -r --arg name "$1" \
    'first(.devices[][] | select(.name == $name and .isAvailable) | "\(.udid) \(.state)") // empty'
}

# Nom actuel du simulateur d'udid donné.
name_of() {
  devices_json | jq -r --arg udid "$1" 'first(.devices[][] | select(.udid == $udid) | .name) // empty'
}

# Arrête le simulateur s'il est démarré.
shutdown_if_booted() {
  local state
  state=$(devices_json | jq -r --arg udid "$1" 'first(.devices[][] | select(.udid == $udid) | .state) // empty')
  [ "$state" = "Shutdown" ] && return 0
  xcrun simctl shutdown "$1" >/dev/null 2>&1 || true
}

# Crée un simulateur neuf et y installe le certificat racine de la config.
create_device() {
  local name=$1 udid cert
  udid=$(xcrun simctl create "$name" "$device_type" "$runtime") || fail "création de « $name » refusée par simctl"
  cert=$(config '.simulator.root_cert')
  cert=${cert/#\~/$HOME}
  if [ -n "$cert" ]; then
    if [ -f "$cert" ]; then
      xcrun simctl bootstatus "$udid" -b >/dev/null || fail "démarrage de $udid impossible"
      xcrun simctl keychain "$udid" add-root-cert "$cert" || fail "certificat refusé par $udid"
      xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true
    else
      echo "simulator-pool.sh : certificat absent ($cert), simulateur créé sans lui" >&2
    fi
  fi
  echo "$udid created"
}

# Simulateur du nom court : le sien, sinon un libre renommé, sinon un neuf.
acquire() {
  local name=$1 found udid free_name
  found=$(find_by_name "$name")
  if [ -n "$found" ]; then
    echo "${found%% *} reused"
    return
  fi

  # Calculé après la recherche : le simulateur déjà pris d'un ticket se retrouve même quand le
  # type du pool a disparu de `simctl`.
  free_name=$(pool_free_name) || exit 1

  # Une autre session peut renommer le même libre en même temps : le nom relu les départage.
  for udid in $(devices_json | jq -r --arg rt "$runtime" --arg type "$device_type" --arg free "$free_name" \
    '.devices[$rt][]? | select(.name == $free and .state == "Shutdown" and .deviceTypeIdentifier == $type and .isAvailable) | .udid'); do
    xcrun simctl rename "$udid" "$name" 2>/dev/null || continue
    if [ "$(name_of "$udid")" = "$name" ]; then
      echo "$udid recycled"
      return
    fi
  done

  create_device "$name"
}

# Supprime chaque libre hors du type ou du runtime du pool : il ne servira plus. Un libre est
# reconnu à son suffixe, car son nom porte le modèle d'un type peut-être retiré de la config.
purge_stale_free() {
  local udid
  for udid in $(devices_json | jq -r --arg rt "$runtime" --arg type "$device_type" --arg suffix "$FREE_SUFFIX" \
    '.devices | to_entries[] | .key as $key | .value[]
     | select((.name | endswith($suffix)) and ($key != $rt or .deviceTypeIdentifier != $type)) | .udid'); do
    shutdown_if_booted "$udid"
    xcrun simctl delete "$udid" || echo "simulator-pool.sh : suppression du libre $udid refusée" >&2
  done
}

# Libère le simulateur d'un ticket, ou le supprime si le pool n'en veut pas.
release() {
  local udid=$1 info free_count bundle_id max_free free_name
  # Libres gardés au plus : le nombre de tickets avec simulateur que l'utilisateur mène en
  # parallèle, ~3 Go chacun au repos.
  max_free=$(config '.simulator.max_free')
  max_free=${max_free:-2}
  [[ "$max_free" =~ ^[0-9]+$ ]] || fail "clé simulator.max_free invalide : « $max_free », entier positif ou nul attendu"
  info=$(devices_json | jq -r --arg udid "$udid" \
    'first(.devices | to_entries[] | .key as $key | .value[] | select(.udid == $udid) | "\($key) \(.deviceTypeIdentifier)") // empty')
  [ -n "$info" ] || fail "simulateur $udid introuvable"

  purge_stale_free
  free_count=$(devices_json | jq --arg rt "$runtime" --arg suffix "$FREE_SUFFIX" --arg udid "$udid" \
    '[.devices[$rt][]? | select((.name | endswith($suffix)) and .udid != $udid)] | length')
  bundle_id=$(config '.app.staging_bundle_id')

  if [ "$info" != "$runtime $device_type" ] || [ "$free_count" -ge "$max_free" ] || [ -z "$bundle_id" ]; then
    shutdown_if_booted "$udid"
    xcrun simctl delete "$udid" || fail "suppression de $udid refusée par simctl"
    echo "deleted"
    return
  fi

  # Calculé avant tout geste sur le simulateur : un type inconnu de `simctl` arrête la libération
  # sans laisser un simulateur à moitié libéré.
  free_name=$(pool_free_name) || exit 1

  # L'app staging seule est désinstallée, sans `simctl erase` : erase efface aussi le certificat
  # et les ~3 Go de ressources iOS, et un libre coûterait alors autant qu'un neuf.
  # `simctl uninstall` demande un simulateur démarré. Une app absente n'est pas une erreur.
  xcrun simctl bootstatus "$udid" -b >/dev/null || fail "démarrage de $udid impossible"
  xcrun simctl uninstall "$udid" "$bundle_id" 2>/dev/null || true
  xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true
  xcrun simctl rename "$udid" "$free_name" || fail "renommage de $udid refusé par simctl"
  echo "released"
}

command=${1:-}
argument=${2:-}
[ -n "$command" ] && [ -n "$argument" ] || fail "usage : simulator-pool.sh find|acquire <nom court> | release <udid>"

root=$(git rev-parse --show-toplevel) || fail "pas dans un dépôt git"
config_file="$root/.claude/workflow.yml"
[ -f "$config_file" ] || fail "config absente : $config_file"
device_type=$(config '.simulator.device_type')
[ -n "$device_type" ] || fail "clé simulator.device_type absente de la config"
runtime=$(current_runtime) || exit 1

case "$command" in
  find) find_by_name "$argument" ;;
  acquire) acquire "$argument" ;;
  release) release "$argument" ;;
  *) fail "sous-commande inconnue : $command (find, acquire, release)" ;;
esac
