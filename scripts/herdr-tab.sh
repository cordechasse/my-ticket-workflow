#!/bin/bash
# Created by Nicolas Bush on 17/11/2026.
#
# Renomme l'onglet herdr de la session Claude Code : nom court d'un ticket ou d'une chore,
# `<action>-X.Y.Z` d'un skill de version, ou `<action>` d'un skill sans version
# (FORMAT § « Nom court, onglet herdr et simulateur »).
# Usage :
#   herdr-tab.sh --branch "<branche>"   skill de ticket ou de chore : le script calcule le nom court
#   herdr-tab.sh "<nom>"                skill de version ou sans version : nom donné tel quel
# Le nom court vient de la branche, lue par git, et non d'une déduction de Claude : la branche
# sans son préfixe `<type>/`, avec `CHORE_` devant pour une chore (`feature/APP-1_x` → `APP-1_x`,
# `chore/x` → `CHORE_x`).
# Jamais bloquant pour le skill :
#   - session hors herdr (HERDR_TAB_ID absente) : rien, code 0, sans message
#   - branche sans préfixe `<type>/`, commande herdr absente ou en erreur : une ligne sur stderr,
#     code 1, que le skill reprend dans son résumé, sans nouvel essai.
# Un script plutôt qu'une commande à la main : une session dans un worktree refuse `$(…)`.

usage='Usage : herdr-tab.sh --branch "<branche>" | "<nom>"'
if [ "$1" = "--branch" ]; then
  branch=$2
  # Branche sans préfixe `<type>/` (develop, release/…) : aucun ticket, donc aucun nom court.
  if [[ ! $branch =~ ^(feature|fix|chore)/.+ ]]; then
    echo "herdr-tab.sh : branche « $branch » sans préfixe feature/, fix/ ou chore/, onglet non renommé" >&2
    exit 1
  fi
  name=${branch#*/}
  [[ $branch == chore/* ]] && name="CHORE_$name"
else
  name=$1
fi
if [ -z "$name" ]; then
  echo "$usage" >&2
  exit 1
fi

[ -n "$HERDR_TAB_ID" ] || exit 0

if ! command -v herdr >/dev/null 2>&1; then
  echo "herdr-tab.sh : commande herdr introuvable, onglet non renommé" >&2
  exit 1
fi

if ! error=$(herdr tab rename "$HERDR_TAB_ID" "$name" 2>&1 >/dev/null); then
  echo "herdr-tab.sh : renommage de l'onglet refusé par herdr (${error:-sans message})" >&2
  exit 1
fi
