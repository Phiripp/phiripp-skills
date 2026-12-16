#!/bin/sh
# Enlaza cada skill de este repo en ~/.claude/skills/. Se puede correr más de una vez.
set -eu
REPO=$(cd "$(dirname "$0")" && pwd)
DEST="$HOME/.claude/skills"
mkdir -p "$DEST"
for skill in "$REPO"/*/; do
  [ -f "$skill/SKILL.md" ] || continue
  name=$(basename "$skill")
  target="$DEST/$name"
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$REPO/$name" ]; then echo "$name: ya enlazada"
  elif [ -e "$target" ] || [ -L "$target" ]; then echo "$name: ya existe en $DEST y no apunta a este repo; no la toqué"
  else ln -s "$REPO/$name" "$target" && echo "$name: enlazada"
  fi
done
