#!/usr/bin/env bash
# Created by Nicolas Bush on 02/12/2026.
#
# Rend le style de sortie du paquet visible à Claude Code (README § « Style de sortie ») :
# `~/.claude/output-styles/sections.md` devient un lien absolu vers `output-styles/sections.md`
# du paquet, dans le checkout principal. Le style suit ainsi la branche de ce checkout, jamais
# celle d'un worktree qui sera supprimé.
# Un fichier réel à la place du lien est sauvegardé, jamais supprimé. Un lien vers une autre
# cible (autre projet, worktree) est remplacé. Le style n'est pas activé : `outputStyle` des
# réglages de l'utilisateur le choisit.
# Usage, depuis un dossier du projet : .claude/scripts/setup-output-style.sh
# Sortie : lignes préfixées `[output-style]`, code 0 quand Claude Code est absent ou le lien
# déjà en place.

set -euo pipefail

# Checkout principal par git : le script est atteint par le lien `.claude/scripts` du projet, et
# peut être lancé depuis un worktree.
main_checkout=$(dirname "$(git -C "$(dirname "$0")" rev-parse --path-format=absolute --git-common-dir)")
readonly STYLE="$main_checkout/.claude/vendor/my-ticket-workflow/output-styles/sections.md"
readonly CLAUDE_ROOT="$HOME/.claude"
readonly LINK="$CLAUDE_ROOT/output-styles/sections.md"

if [ ! -d "$CLAUDE_ROOT" ]; then
	echo "[output-style] Claude Code absent, rien à faire."
	exit 0
fi

# Branche du checkout principal sans le style (avant la fusion qui l'apporte) : un lien mort
# serait signalé par `check.sh`.
if [ ! -f "$STYLE" ]; then
	echo "[output-style] $STYLE introuvable, rien à faire."
	exit 0
fi

if [ -L "$LINK" ] && [ "$(readlink "$LINK")" = "$STYLE" ]; then
	echo "[output-style] Lien déjà en place."
	exit 0
fi

mkdir -p "$(dirname "$LINK")"

if [ -f "$LINK" ] && [ ! -L "$LINK" ]; then
	backup="$LINK.backup.$(date +%Y%m%d%H%M%S)"
	mv "$LINK" "$backup"
	echo "[output-style] Fichier existant sauvegardé dans $backup"
fi

ln -sfn "$STYLE" "$LINK"
echo "[output-style] Lien créé, $LINK -> $STYLE"
